import promptAction from '@ohos.promptAction';
import { Meter } from '../model/Meter';
import { Repair } from '../model/Repair';
import { Room } from '../model/Room';
import { MeterKind, RepairStatus, METER_KIND_LABELS } from '../model/Enums';
import { MeterDao } from '../db/MeterDao';
import { RepairDao } from '../db/RepairDao';
import { RoomDao } from '../db/RoomDao';
import { Settings } from '../service/Settings';
import { TrendLine, PointData } from '../components/TrendLine';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';
import { formatMoney, parseNum } from '../util/MoneyUtil';
import { todayStr } from '../util/DateUtil';

const REPAIR_FILTER_LABELS: string[] = ['全部', '待处理', '处理中', '已完成'];

@Component
export struct MeterView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State meters: Meter[] = [];
  @State kind: number = MeterKind.ELEC;
  @State trendPoints: PointData[] = [];
  @State chartKeys: number[] = [1];
  @State rooms: Room[] = [];
  @State repairs: Repair[] = [];
  @State repairFilter: number = -1;

  @State showAddMeter: boolean = false;
  @State mRoomId: number = 0;
  @State mKind: number = MeterKind.ELEC;
  @State mPeriod: string = '';
  @State mPrev: number = 0;
  @State mCurr: string = '';
  @State mPrice: string = '';
  @State mHasPrev: boolean = false;

  @State showAddRepair: boolean = false;
  @State rRoomId: number = 0;
  @State rTitle: string = '';
  @State rDate: string = '';

  @State showFinish: boolean = false;
  @State finishId: number = 0;
  @State finishCost: string = '';
  @State finishDate: string = '';

  onRefresh(): void {
    this.load();
  }

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.rooms = await RoomDao.queryAll();
      this.repairs = await RepairDao.queryAll();
      await this.loadMeters();
    } catch (e) {
      promptAction.showToast({ message: '抄表数据加载失败' });
    }
  }

  private async loadMeters(): Promise<void> {
    const src = await MeterDao.queryByKind(this.kind);
    this.meters = src;
    const pts: PointData[] = [];
    const take = src.length > 6 ? 6 : src.length;
    for (let i = take - 1; i >= 0; i--) {
      const m = src[i];
      const label = m.period.length >= 7 ? m.period.substring(5) : m.period;
      const p: PointData = { label: label, value: m.usage };
      pts.push(p);
    }
    this.trendPoints = pts;
    this.chartKeys = [this.chartKeys[0] + 1];
  }

  private roomName(roomId: number): string {
    for (let i = 0; i < this.rooms.length; i++) {
      if (this.rooms[i].id === roomId) {
        return this.rooms[i].name;
      }
    }
    return '未知房间';
  }

  private unitForKind(k: number): string {
    if (k === MeterKind.WATER) {
      return '吨';
    }
    if (k === MeterKind.ELEC) {
      return '度';
    }
    return 'm³';
  }

  private lineColorForKind(k: number): string {
    if (k === MeterKind.WATER) {
      return '#3B6FB6';
    }
    if (k === MeterKind.ELEC) {
      return '#F5A623';
    }
    return '#2E9E6B';
  }

  private priceForKind(k: number): number {
    if (k === MeterKind.WATER) {
      return Settings.getPriceWater();
    }
    if (k === MeterKind.ELEC) {
      return Settings.getPriceElec();
    }
    return Settings.getPriceGas();
  }

  private async selectKind(k: number): Promise<void> {
    if (this.kind === k) {
      return;
    }
    try {
      this.kind = k;
      await this.loadMeters();
    } catch (e) {
      promptAction.showToast({ message: '切换类型失败' });
    }
  }

  private openAddMeter(): void {
    this.mRoomId = 0;
    this.mKind = this.kind;
    this.mPeriod = todayStr().substring(0, 7);
    this.mPrev = 0;
    this.mCurr = '';
    this.mPrice = '' + this.priceForKind(this.kind);
    this.mHasPrev = false;
    this.showAddMeter = true;
  }

  private async fetchPrev(): Promise<void> {
    if (this.mRoomId <= 0) {
      return;
    }
    try {
      const latest = await MeterDao.latestByRoomKind(this.mRoomId, this.mKind);
      if (latest !== null) {
        this.mPrev = latest.curr;
        this.mHasPrev = true;
      } else {
        this.mPrev = 0;
        this.mHasPrev = false;
      }
    } catch (e) {
      promptAction.showToast({ message: '上期读数获取失败' });
    }
  }

  private async selectMeterRoom(r: Room): Promise<void> {
    this.mRoomId = r.id;
    await this.fetchPrev();
  }

  private async selectMeterKind(k: number): Promise<void> {
    this.mKind = k;
    this.mPrice = '' + this.priceForKind(k);
    await this.fetchPrev();
  }

  private curUsage(): number {
    const u = parseNum(this.mCurr, 0) - this.mPrev;
    return u > 0 ? u : 0;
  }

  private curCost(): number {
    return this.curUsage() * parseNum(this.mPrice, 0);
  }

  private async saveMeter(): Promise<void> {
    try {
      if (this.mRoomId <= 0) {
        promptAction.showToast({ message: '请选择房间' });
        return;
      }
      if (this.mCurr.trim().length === 0) {
        promptAction.showToast({ message: '请输入本期读数' });
        return;
      }
      const curr = parseNum(this.mCurr, 0);
      if (curr < this.mPrev) {
        promptAction.showToast({ message: '本期读数不能小于上期' });
        return;
      }
      const period = this.mPeriod.trim().length > 0 ? this.mPeriod.trim() : todayStr().substring(0, 7);
      const price = parseNum(this.mPrice, this.priceForKind(this.mKind));
      const usage = curr - this.mPrev;
      const cost = usage * price;
      const meter = new Meter(0, this.mRoomId, this.mKind, period, this.mPrev, curr, usage, price, cost, todayStr());
      await MeterDao.insertMeter(meter);
      this.kind = this.mKind;
      this.showAddMeter = false;
      promptAction.showToast({ message: '抄表已记录' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '保存抄表失败' });
    }
  }

  private requestDeleteMeter(m: Meter): void {
    AlertDialog.show({
      title: '删除抄表',
      message: '确定删除该条抄表记录吗？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.doDeleteMeter(m.id);
        }
      }
    });
  }

  private async doDeleteMeter(id: number): Promise<void> {
    try {
      await MeterDao.deleteMeter(id);
      promptAction.showToast({ message: '抄表记录已删除' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '删除失败' });
    }
  }

  private repairsFiltered(): Repair[] {
    const out: Repair[] = [];
    for (let i = 0; i < this.repairs.length; i++) {
      if (this.repairFilter < 0 || this.repairs[i].status === this.repairFilter) {
        out.push(this.repairs[i]);
      }
    }
    return out;
  }

  private openAddRepair(): void {
    this.rRoomId = 0;
    this.rTitle = '';
    this.rDate = todayStr();
    this.showAddRepair = true;
  }

  private async saveRepair(): Promise<void> {
    try {
      if (this.rRoomId <= 0) {
        promptAction.showToast({ message: '请选择房间' });
        return;
      }
      if (this.rTitle.trim().length === 0) {
        promptAction.showToast({ message: '请输入问题描述' });
        return;
      }
      const repair = new Repair(0, this.rRoomId, this.rTitle.trim(), RepairStatus.PENDING,
        0, this.rDate, '', '');
      await RepairDao.insertRepair(repair);
      this.showAddRepair = false;
      promptAction.showToast({ message: '报修已提交' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '提交报修失败' });
    }
  }

  private async advanceRepair(r: Repair): Promise<void> {
    try {
      if (r.status === RepairStatus.PENDING) {
        await RepairDao.updateStatus(r.id, RepairStatus.DOING);
        promptAction.showToast({ message: '已开始处理' });
        await this.load();
      } else if (r.status === RepairStatus.DOING) {
        this.finishId = r.id;
        this.finishCost = '';
        this.finishDate = todayStr();
        this.showFinish = true;
      }
    } catch (e) {
      promptAction.showToast({ message: '状态更新失败' });
    }
  }

  private async confirmFinish(): Promise<void> {
    try {
      await RepairDao.finishRepair(this.finishId, parseNum(this.finishCost, 0), this.finishDate);
      this.showFinish = false;
      promptAction.showToast({ message: '工单已完成' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '完成工单失败' });
    }
  }

  private requestDeleteRepair(r: Repair): void {
    AlertDialog.show({
      title: '删除工单',
      message: '确定删除该维修工单吗？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.doDeleteRepair(r.id);
        }
      }
    });
  }

  private async doDeleteRepair(id: number): Promise<void> {
    try {
      await RepairDao.deleteRepair(id);
      promptAction.showToast({ message: '工单已删除' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '删除失败' });
    }
  }

  private repairStatusColor(r: Repair): string {
    if (r.status === RepairStatus.DONE) {
      return '#2E9E6B';
    }
    if (r.status === RepairStatus.DOING) {
      return '#F5A623';
    }
    return '#7A828C';
  }

  private repairStatusBg(r: Repair): string {
    if (r.status === RepairStatus.DONE) {
      return '#E7F5EE';
    }
    if (r.status === RepairStatus.DOING) {
      return '#FEF3E0';
    }
    return '#EEF2F7';
  }

  private repairAdvanceLabel(r: Repair): string {
    if (r.status === RepairStatus.PENDING) {
      return '开始处理';
    }
    if (r.status === RepairStatus.DOING) {
      return '完成报修';
    }
    return '';
  }

  @Builder
  meterCard(m: Meter) {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        Text(this.roomName(m.roomId))
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1B1F24')
        TagChip({
          text: METER_KIND_LABELS[m.kind],
          bgColor: m.kind === MeterKind.WATER ? '#EEF2F7' : (m.kind === MeterKind.ELEC ? '#FEF3E0' : '#E7F5EE'),
          fgColor: m.kind === MeterKind.WATER ? '#3B6FB6' : (m.kind === MeterKind.ELEC ? '#F5A623' : '#2E9E6B')
        })
        Text(m.period)
          .fontSize(12)
          .fontColor('#7A828C')
        Blank()
        Text(formatMoney(m.cost))
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#3B6FB6')
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row({ space: 8 }) {
        Text(m.prev + ' → ' + m.curr + ' ' + this.unitForKind(m.kind))
          .fontSize(12)
          .fontColor('#7A828C')
        Text('用量 ' + m.usage)
          .fontSize(12)
          .fontColor('#1B1F24')
        Blank()
        Text('单价 ' + m.price)
          .fontSize(12)
          .fontColor('#7A828C')
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row({ space: 8 }) {
        Text('抄表日 ' + m.date)
          .fontSize(12)
          .fontColor('#9AA3AD')
          .layoutWeight(1)
        Text('删除')
          .fontSize(12)
          .fontColor('#E5484D')
          .padding({ top: 2, bottom: 2, left: 6, right: 6 })
          .onClick(() => {
            this.requestDeleteMeter(m);
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  @Builder
  repairCard(r: Repair) {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        Text(this.roomName(r.roomId))
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1B1F24')
        TagChip({
          text: this.repairAdvanceLabel(r).length > 0 ? (r.status === RepairStatus.PENDING ? '待处理' : '处理中') : '已完成',
          bgColor: this.repairStatusBg(r),
          fgColor: this.repairStatusColor(r)
        })
        Blank()
        if (r.cost > 0) {
          Text(formatMoney(r.cost))
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#3B6FB6')
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Text(r.title)
        .fontSize(13)
        .fontColor('#1B1F24')
        .width('100%')

      Row({ space: 8 }) {
        Text('报修 ' + r.reportDate)
          .fontSize(12)
          .fontColor('#7A828C')
        if (r.doneDate.length > 0) {
          Text('完成 ' + r.doneDate)
            .fontSize(12)
            .fontColor('#2E9E6B')
        }
        Blank()
        if (this.repairAdvanceLabel(r).length > 0) {
          Text(this.repairAdvanceLabel(r))
            .fontSize(12)
            .fontColor('#FFFFFF')
            .padding({ top: 5, bottom: 5, left: 10, right: 10 })
            .backgroundColor('#3B6FB6')
            .borderRadius(12)
            .onClick(() => {
              this.advanceRepair(r);
            })
        }
        Text('删除')
          .fontSize(12)
          .fontColor('#E5484D')
          .padding({ top: 2, bottom: 2, left: 6, right: 6 })
          .onClick(() => {
            this.requestDeleteRepair(r);
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .border({ width: { left: 4 }, color: this.repairStatusColor(r) })
  }

  @Builder
  meterRoomCapsules() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.rooms, (r: Room) => {
          Text(r.name)
            .fontSize(13)
            .fontColor(this.mRoomId === r.id ? '#FFFFFF' : '#1B1F24')
            .padding({ top: 6, bottom: 6, left: 14, right: 14 })
            .backgroundColor(this.mRoomId === r.id ? '#3B6FB6' : '#EEF2F7')
            .borderRadius(14)
            .onClick(() => {
              this.selectMeterRoom(r);
            })
        }, (r: Room) => 'mr_' + r.id)
      }
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
  }

  @Builder
  repairRoomCapsules() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.rooms, (r: Room) => {
          Text(r.name)
            .fontSize(13)
            .fontColor(this.rRoomId === r.id ? '#FFFFFF' : '#1B1F24')
            .padding({ top: 6, bottom: 6, left: 14, right: 14 })
            .backgroundColor(this.rRoomId === r.id ? '#3B6FB6' : '#EEF2F7')
            .borderRadius(14)
            .onClick(() => {
              this.rRoomId = r.id;
            })
        }, (r: Room) => 'rr_' + r.id)
      }
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
  }

  @Builder
  meterOverlay() {
    Column() {
      Scroll() {
        Column({ space: 12 }) {
          Text('新增抄表')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
          Text('选择房间')
            .fontSize(12)
            .fontColor('#7A828C')
            .width('100%')
          if (this.rooms.length === 0) {
            Text('暂无可选房间')
              .fontSize(12)
              .fontColor('#9AA3AD')
              .width('100%')
          } else {
            this.meterRoomCapsules()
          }
          Row({ space: 8 }) {
            ForEach(METER_KIND_LABELS, (label: string, index: number) => {
              Text(label)
                .fontSize(13)
                .fontColor(this.mKind === index ? '#FFFFFF' : '#3B6FB6')
                .backgroundColor(this.mKind === index ? '#3B6FB6' : '#EEF2F7')
                .padding({ top: 6, bottom: 6, left: 14, right: 14 })
                .borderRadius(14)
                .onClick(() => {
                  this.selectMeterKind(index);
                })
            }, (label: string, index: number) => 'mk_' + index)
          }
          .width('100%')
          TextInput({ placeholder: '账期 YYYY-MM', text: this.mPeriod })
            .onChange((v: string) => {
              this.mPeriod = v;
            })
          Row({ space: 8 }) {
            Text('上期读数')
              .fontSize(13)
              .fontColor('#7A828C')
            Blank()
            Text(this.mHasPrev ? ('' + this.mPrev) : '暂无上期，按 0 计')
              .fontSize(13)
              .fontColor('#1B1F24')
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          TextInput({ placeholder: '本期读数', text: this.mCurr })
            .type(InputType.Number)
            .onChange((v: string) => {
              this.mCurr = v;
            })
          TextInput({ placeholder: '单价（元）', text: this.mPrice })
            .type(InputType.Number)
            .onChange((v: string) => {
              this.mPrice = v;
            })
          Row({ space: 8 }) {
            Text('用量 ' + this.curUsage() + ' ' + this.unitForKind(this.mKind))
              .fontSize(13)
              .fontColor('#7A828C')
              .layoutWeight(1)
            Text('费用 ' + formatMoney(this.curCost()))
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor('#3B6FB6')
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          Row({ space: 10 }) {
            Button('取消')
              .layoutWeight(1)
              .backgroundColor('#E8EBF0')
              .fontColor('#1B1F24')
              .onClick(() => {
                this.showAddMeter = false;
              })
            Button('保存')
              .layoutWeight(1)
              .backgroundColor('#3B6FB6')
              .fontColor('#FFFFFF')
              .onClick(() => {
                this.saveMeter();
              })
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .alignItems(HorizontalAlign.Start)
      }
      .width('90%')
      .constraintSize({ maxHeight: '82%' })
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  repairOverlay() {
    Column() {
      Column({ space: 12 }) {
        Text('新增报修')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')
        Text('选择房间')
          .fontSize(12)
          .fontColor('#7A828C')
          .width('100%')
        if (this.rooms.length === 0) {
          Text('暂无可选房间')
            .fontSize(12)
            .fontColor('#9AA3AD')
            .width('100%')
        } else {
          this.repairRoomCapsules()
        }
        TextInput({ placeholder: '问题描述，如 卫生间漏水', text: this.rTitle })
          .onChange((v: string) => {
            this.rTitle = v;
          })
        TextInput({ placeholder: '报修日 YYYY-MM-DD', text: this.rDate })
          .onChange((v: string) => {
            this.rDate = v;
          })
        Row({ space: 10 }) {
          Button('取消')
            .layoutWeight(1)
            .backgroundColor('#E8EBF0')
            .fontColor('#1B1F24')
            .onClick(() => {
              this.showAddRepair = false;
            })
          Button('提交')
            .layoutWeight(1)
            .backgroundColor('#3B6FB6')
            .fontColor('#FFFFFF')
            .onClick(() => {
              this.saveRepair();
            })
        }
        .width('100%')
      }
      .width('90%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  finishOverlay() {
    Column() {
      Column({ space: 12 }) {
        Text('完成工单')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')
        TextInput({ placeholder: '维修费用（元）', text: this.finishCost })
          .type(InputType.Number)
          .onChange((v: string) => {
            this.finishCost = v;
          })
        TextInput({ placeholder: '完成日 YYYY-MM-DD', text: this.finishDate })
          .onChange((v: string) => {
            this.finishDate = v;
          })
        Row({ space: 10 }) {
          Button('取消')
            .layoutWeight(1)
            .backgroundColor('#E8EBF0')
            .fontColor('#1B1F24')
            .onClick(() => {
              this.showFinish = false;
            })
          Button('确认完成')
            .layoutWeight(1)
            .backgroundColor('#2E9E6B')
            .fontColor('#FFFFFF')
            .onClick(() => {
              this.confirmFinish();
            })
        }
        .width('100%')
      }
      .width('90%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 10 }) {
          Text('抄表')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')

          Row({ space: 8 }) {
            ForEach(METER_KIND_LABELS, (label: string, index: number) => {
              Text(label)
                .fontSize(13)
                .fontColor(this.kind === index ? '#FFFFFF' : '#3B6FB6')
                .backgroundColor(this.kind === index ? '#3B6FB6' : '#EEF2F7')
                .padding({ top: 6, bottom: 6, left: 16, right: 16 })
                .borderRadius(14)
                .onClick(() => {
                  this.selectKind(index);
                })
            }, (label: string, index: number) => 'tk_' + index)
          }
          .width('100%')

          Column({ space: 8 }) {
            Text(METER_KIND_LABELS[this.kind] + '用量趋势')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .width('100%')
            ForEach(this.chartKeys, (key: number) => {
              TrendLine({
                points: this.trendPoints,
                unit: this.unitForKind(this.kind),
                lineColor: this.lineColorForKind(this.kind)
              })
            }, (key: number) => 'tl_' + key)
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)

          Row() {
            Text('抄表记录')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .layoutWeight(1)
            Text('+ 抄表')
              .fontSize(13)
              .fontColor('#FFFFFF')
              .padding({ top: 5, bottom: 5, left: 12, right: 12 })
              .backgroundColor('#3B6FB6')
              .borderRadius(12)
              .onClick(() => {
                this.openAddMeter();
              })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          if (this.meters.length === 0) {
            Column() {
              EmptyState({ icon: '🔧', text: '暂无抄表记录', hint: '点击「+ 抄表」开始记录用量' })
            }
            .width('100%')
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
          } else {
            ForEach(this.meters, (m: Meter) => {
              this.meterCard(m)
            }, (m: Meter) => 'meter_' + m.id)
          }

          Row() {
            Text('维修工单')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .layoutWeight(1)
            Text('+ 报修')
              .fontSize(13)
              .fontColor('#FFFFFF')
              .padding({ top: 5, bottom: 5, left: 12, right: 12 })
              .backgroundColor('#F5A623')
              .borderRadius(12)
              .onClick(() => {
                this.openAddRepair();
              })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .margin({ top: 6 })

          Row({ space: 8 }) {
            ForEach(REPAIR_FILTER_LABELS, (label: string, index: number) => {
              Text(label)
                .fontSize(13)
                .fontColor(this.repairFilter === index - 1 ? '#FFFFFF' : '#3B6FB6')
                .backgroundColor(this.repairFilter === index - 1 ? '#3B6FB6' : '#EEF2F7')
                .padding({ top: 5, bottom: 5, left: 12, right: 12 })
                .borderRadius(14)
                .onClick(() => {
                  this.repairFilter = index - 1;
                })
            }, (label: string, index: number) => 'rf_' + index)
          }
          .width('100%')

          if (this.repairsFiltered().length === 0) {
            Column() {
              EmptyState({ icon: '🛠️', text: '暂无维修工单' })
            }
            .width('100%')
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
          } else {
            ForEach(this.repairsFiltered(), (r: Repair) => {
              this.repairCard(r)
            }, (r: Repair) => 'repair_' + r.id)
          }
        }
        .width('100%')
        .padding(14)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F6F8')
      .align(Alignment.Top)

      if (this.showAddMeter) {
        this.meterOverlay()
      }

      if (this.showAddRepair) {
        this.repairOverlay()
      }

      if (this.showFinish) {
        this.finishOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }
}
