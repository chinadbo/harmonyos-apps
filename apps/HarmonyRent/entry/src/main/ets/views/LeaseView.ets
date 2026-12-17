import promptAction from '@ohos.promptAction';
import { Lease } from '../model/Lease';
import { Room } from '../model/Room';
import { Bill } from '../model/Bill';
import { PayCycle, PAY_CYCLE_LABELS } from '../model/Enums';
import { LeaseDao } from '../db/LeaseDao';
import { RoomDao } from '../db/RoomDao';
import { BillDao } from '../db/BillDao';
import { MeterDao } from '../db/MeterDao';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';
import { formatMoney, parseNum } from '../util/MoneyUtil';
import { addMonths, daysBetween, todayStr } from '../util/DateUtil';

function pad2(n: number): string {
  return n < 10 ? '0' + n : '' + n;
}

@Component
export struct LeaseView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State leases: Lease[] = [];
  @State rooms: Room[] = [];
  @State expandedId: number = -1;
  @State showAdd: boolean = false;

  @State tenant: string = '';
  @State phone: string = '';
  @State startDate: string = '';
  @State endDate: string = '';
  @State rent: string = '';
  @State deposit: string = '';
  @State payDay: string = '1';
  @State roomId: number = 0;
  @State cycle: number = PayCycle.MONTH;

  @State showSettle: boolean = false;
  @State settleLeaseId: number = 0;
  @State settleRoomId: number = 0;
  @State settleDeposit: number = 0;
  @State settleUnpaid: number = 0;
  @State settleUtility: number = 0;
  @State settleDeduct: string = '';

  onRefresh(): void {
    this.load();
  }

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.leases = await LeaseDao.queryAll();
      this.rooms = await RoomDao.queryAll();
    } catch (e) {
      promptAction.showToast({ message: '租约加载失败' });
    }
  }

  private roomName(roomId: number): string {
    for (let i = 0; i < this.rooms.length; i++) {
      if (this.rooms[i].id === roomId) {
        return this.rooms[i].name;
      }
    }
    return '未知房间';
  }

  private isExpiring(lease: Lease): boolean {
    if (lease.active !== 1) {
      return false;
    }
    return daysBetween(todayStr(), lease.endDate) <= 30;
  }

  private statusText(lease: Lease): string {
    if (lease.active === 0) {
      return '已退租';
    }
    return this.isExpiring(lease) ? '即将到期' : '生效中';
  }

  private openAdd(): void {
    this.tenant = '';
    this.phone = '';
    this.startDate = todayStr();
    this.endDate = addMonths(todayStr(), 12);
    this.rent = '';
    this.deposit = '';
    this.payDay = '' + Number(todayStr().substring(8, 10));
    this.roomId = 0;
    this.cycle = PayCycle.MONTH;
    this.showAdd = true;
  }

  private selectRoom(r: Room): void {
    this.roomId = r.id;
    if (this.rent.trim().length === 0) {
      this.rent = '' + r.rent;
    }
  }

  private dueDateOf(y: number, m: number, payDay: number): string {
    const lastDay = new Date(y, m, 0).getDate();
    let d = payDay;
    if (d < 1) {
      d = 1;
    }
    if (d > lastDay) {
      d = lastDay;
    }
    return y + '-' + pad2(m) + '-' + pad2(d);
  }

  private async generateBills(lease: Lease): Promise<number> {
    if (lease.startDate.length === 0 || lease.endDate.length === 0) {
      return 0;
    }
    let step = 1;
    if (lease.cycle === PayCycle.QUARTER) {
      step = 3;
    } else if (lease.cycle === PayCycle.YEAR) {
      step = 12;
    }
    let cursor = lease.startDate;
    let created = 0;
    let guard = 0;
    while (cursor <= lease.endDate && guard < 400) {
      guard++;
      const parts = cursor.split('-');
      const y = Number(parts[0]);
      const m = Number(parts[1]);
      let period = '';
      let amount = lease.rent;
      if (lease.cycle === PayCycle.MONTH) {
        period = y + '-' + pad2(m);
        amount = lease.rent;
      } else if (lease.cycle === PayCycle.QUARTER) {
        const q = Math.floor((m - 1) / 3) + 1;
        period = y + '-Q' + q;
        amount = lease.rent * 3;
      } else {
        period = '' + y;
        amount = lease.rent * 12;
      }
      const exists = await BillDao.queryExists(lease.id, period);
      if (!exists) {
        const due = this.dueDateOf(y, m, lease.payDay);
        const bill = new Bill(0, lease.id, period, due, amount, 0, '', '');
        await BillDao.insertBill(bill);
        created++;
      }
      cursor = addMonths(cursor, step);
    }
    return created;
  }

  private async saveLease(): Promise<void> {
    try {
      if (this.roomId <= 0) {
        promptAction.showToast({ message: '请先选择房间' });
        return;
      }
      if (this.tenant.trim().length === 0) {
        promptAction.showToast({ message: '请输入租客姓名' });
        return;
      }
      if (this.startDate.length === 0 || this.endDate.length === 0) {
        promptAction.showToast({ message: '请填写起止日期' });
        return;
      }
      if (this.endDate < this.startDate) {
        promptAction.showToast({ message: '到期日不能早于起租日' });
        return;
      }
      const rentVal = parseNum(this.rent, 0);
      if (rentVal <= 0) {
        promptAction.showToast({ message: '请输入有效月租' });
        return;
      }
      const dayVal = Math.round(parseNum(this.payDay, 1));
      const lease = new Lease(0, this.roomId, this.tenant.trim(), this.phone.trim(),
        this.startDate, this.endDate, rentVal, parseNum(this.deposit, 0),
        this.cycle, dayVal, 1, '');
      const id = await LeaseDao.insertLease(lease);
      lease.id = id;
      await this.generateBills(lease);
      await RoomDao.updateStatus(this.roomId, 1);
      this.showAdd = false;
      promptAction.showToast({ message: '租约已创建' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '保存租约失败' });
    }
  }

  private requestDelete(lease: Lease): void {
    AlertDialog.show({
      title: '删除租约',
      message: '确定删除「' + lease.tenant + '」的租约吗？相关账单不会自动删除。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.doDelete(lease.id);
        }
      }
    });
  }

  private async doDelete(id: number): Promise<void> {
    try {
      await LeaseDao.deleteLease(id);
      if (this.expandedId === id) {
        this.expandedId = -1;
      }
      promptAction.showToast({ message: '租约已删除' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '删除租约失败' });
    }
  }

  private async onGenerateBills(lease: Lease): Promise<void> {
    try {
      const n = await this.generateBills(lease);
      if (n > 0) {
        promptAction.showToast({ message: '已生成 ' + n + ' 条账单' });
      } else {
        promptAction.showToast({ message: '账单已是最新' });
      }
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '生成账单失败' });
    }
  }

  private async onRenew(lease: Lease): Promise<void> {
    try {
      lease.endDate = addMonths(lease.endDate, 12);
      await LeaseDao.updateLease(lease);
      promptAction.showToast({ message: '已续租一年' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '续租失败' });
    }
  }

  private async openSettle(lease: Lease): Promise<void> {
    try {
      const bills = await BillDao.queryByLease(lease.id);
      let unpaid = 0;
      for (let i = 0; i < bills.length; i++) {
        if (bills[i].paid === 0) {
          unpaid += bills[i].amount;
        }
      }
      const meters = await MeterDao.queryByRoom(lease.roomId);
      let utility = 0;
      for (let i = 0; i < meters.length; i++) {
        utility += meters[i].cost;
      }
      this.settleLeaseId = lease.id;
      this.settleRoomId = lease.roomId;
      this.settleDeposit = lease.deposit;
      this.settleUnpaid = unpaid;
      this.settleUtility = utility;
      this.settleDeduct = '';
      this.showSettle = true;
    } catch (e) {
      promptAction.showToast({ message: '结算数据加载失败' });
    }
  }

  private refundAmount(): number {
    return this.settleDeposit - this.settleUnpaid - this.settleUtility - parseNum(this.settleDeduct, 0);
  }

  private async confirmSettle(): Promise<void> {
    try {
      await LeaseDao.updateActive(this.settleLeaseId, 0);
      await RoomDao.updateStatus(this.settleRoomId, 0);
      this.showSettle = false;
      promptAction.showToast({ message: '退租完成，应退 ' + formatMoney(this.refundAmount()) });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '退租结算失败' });
    }
  }

  private toggleExpand(lease: Lease): void {
    if (this.expandedId === lease.id) {
      this.expandedId = -1;
    } else {
      this.expandedId = lease.id;
    }
  }

  @Builder
  leaseCard(lease: Lease) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(this.roomName(lease.roomId))
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
            TagChip({
              text: this.statusText(lease),
              bgColor: lease.active === 0 ? '#EEF2F7' : (this.isExpiring(lease) ? '#FEF3E0' : '#E7F5EE'),
              fgColor: lease.active === 0 ? '#7A828C' : (this.isExpiring(lease) ? '#F5A623' : '#2E9E6B')
            })
          }
          Text(lease.tenant + (lease.phone.length > 0 ? ' · ' + lease.phone : ''))
            .fontSize(13)
            .fontColor('#7A828C')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text(this.expandedId === lease.id ? '▾' : '▸')
          .fontSize(14)
          .fontColor('#7A828C')
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.toggleExpand(lease);
      })

      Row({ space: 8 }) {
        Text(lease.startDate + ' 至 ' + lease.endDate)
          .fontSize(12)
          .fontColor('#7A828C')
          .layoutWeight(1)
        TagChip({ text: PAY_CYCLE_LABELS[lease.cycle], bgColor: '#EEF2F7', fgColor: '#3B6FB6' })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row({ space: 12 }) {
        Text('月租 ' + formatMoney(lease.rent))
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#3B6FB6')
        Text('押金 ' + formatMoney(lease.deposit))
          .fontSize(13)
          .fontColor('#7A828C')
      }
      .width('100%')

      if (this.expandedId === lease.id) {
        Row()
          .width('100%')
          .height(1)
          .backgroundColor('#E8EBF0')
        Row({ space: 8 }) {
          Text('生成账单')
            .fontSize(12)
            .fontColor('#3B6FB6')
            .padding({ top: 5, bottom: 5, left: 10, right: 10 })
            .backgroundColor('#EEF2F7')
            .borderRadius(12)
            .onClick(() => {
              this.onGenerateBills(lease);
            })
          Text('续租一年')
            .fontSize(12)
            .fontColor('#2E9E6B')
            .padding({ top: 5, bottom: 5, left: 10, right: 10 })
            .backgroundColor('#E7F5EE')
            .borderRadius(12)
            .onClick(() => {
              this.onRenew(lease);
            })
          if (lease.active === 1) {
            Text('退租结算')
              .fontSize(12)
              .fontColor('#F5A623')
              .padding({ top: 5, bottom: 5, left: 10, right: 10 })
              .backgroundColor('#FEF3E0')
              .borderRadius(12)
              .onClick(() => {
                this.openSettle(lease);
              })
          }
          Blank()
          Text('删除')
            .fontSize(12)
            .fontColor('#E5484D')
            .padding({ top: 5, bottom: 5, left: 8, right: 8 })
            .onClick(() => {
              this.requestDelete(lease);
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  @Builder
  roomCapsules() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.rooms, (r: Room) => {
          Column({ space: 2 }) {
            Text(r.name)
              .fontSize(13)
              .fontColor(this.roomId === r.id ? '#FFFFFF' : '#1B1F24')
            Text(formatMoney(r.rent) + '/月')
              .fontSize(11)
              .fontColor(this.roomId === r.id ? '#E8F0FB' : '#7A828C')
          }
          .padding({ top: 6, bottom: 6, left: 12, right: 12 })
          .backgroundColor(this.roomId === r.id ? '#3B6FB6' : '#EEF2F7')
          .borderRadius(14)
          .onClick(() => {
            this.selectRoom(r);
          })
        }, (r: Room) => 'lr_' + r.id)
      }
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
  }

  @Builder
  addOverlay() {
    Column() {
      Scroll() {
        Column({ space: 12 }) {
          Text('新增租约')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
          Text('选择房间')
            .fontSize(12)
            .fontColor('#7A828C')
            .width('100%')
          if (this.rooms.length === 0) {
            Text('暂无可选房间，请先到「房源」添加')
              .fontSize(12)
              .fontColor('#9AA3AD')
              .width('100%')
          } else {
            this.roomCapsules()
          }
          TextInput({ placeholder: '租客姓名', text: this.tenant })
            .onChange((v: string) => {
              this.tenant = v;
            })
          TextInput({ placeholder: '联系电话', text: this.phone })
            .type(InputType.PhoneNumber)
            .onChange((v: string) => {
              this.phone = v;
            })
          Row({ space: 8 }) {
            TextInput({ placeholder: '起租日 YYYY-MM-DD', text: this.startDate })
              .layoutWeight(1)
              .onChange((v: string) => {
                this.startDate = v;
              })
            TextInput({ placeholder: '到期日 YYYY-MM-DD', text: this.endDate })
              .layoutWeight(1)
              .onChange((v: string) => {
                this.endDate = v;
              })
          }
          .width('100%')
          Row({ space: 8 }) {
            TextInput({ placeholder: '月租（元）', text: this.rent })
              .layoutWeight(1)
              .type(InputType.Number)
              .onChange((v: string) => {
                this.rent = v;
              })
            TextInput({ placeholder: '押金（元）', text: this.deposit })
              .layoutWeight(1)
              .type(InputType.Number)
              .onChange((v: string) => {
                this.deposit = v;
              })
          }
          .width('100%')
          Row({ space: 8 }) {
            Text('收租日')
              .fontSize(13)
              .fontColor('#1B1F24')
            TextInput({ placeholder: '1-31', text: this.payDay })
              .width(80)
              .type(InputType.Number)
              .onChange((v: string) => {
                this.payDay = v;
              })
            Blank()
            Text('付款周期')
              .fontSize(13)
              .fontColor('#1B1F24')
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          Row({ space: 8 }) {
            ForEach(PAY_CYCLE_LABELS, (label: string, index: number) => {
              Text(label)
                .fontSize(13)
                .fontColor(this.cycle === index ? '#FFFFFF' : '#3B6FB6')
                .backgroundColor(this.cycle === index ? '#3B6FB6' : '#EEF2F7')
                .padding({ top: 6, bottom: 6, left: 14, right: 14 })
                .borderRadius(14)
                .onClick(() => {
                  this.cycle = index;
                })
            }, (label: string, index: number) => 'lcyc_' + index)
          }
          .width('100%')
          Row({ space: 10 }) {
            Button('取消')
              .layoutWeight(1)
              .backgroundColor('#E8EBF0')
              .fontColor('#1B1F24')
              .onClick(() => {
                this.showAdd = false;
              })
            Button('保存')
              .layoutWeight(1)
              .backgroundColor('#3B6FB6')
              .fontColor('#FFFFFF')
              .onClick(() => {
                this.saveLease();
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
      .constraintSize({ maxHeight: '80%' })
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  settleRow(label: string, value: string, valueColor: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor('#7A828C')
        .layoutWeight(1)
      Text(value)
        .fontSize(13)
        .fontColor(valueColor)
    }
    .width('100%')
  }

  @Builder
  settleOverlay() {
    Column() {
      Column({ space: 10 }) {
        Text('退租结算')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')
        this.settleRow('押金', formatMoney(this.settleDeposit), '#2E9E6B')
        this.settleRow('未收账单', '- ' + formatMoney(this.settleUnpaid), '#E5484D')
        this.settleRow('未付水电', '- ' + formatMoney(this.settleUtility), '#E5484D')
        Row({ space: 8 }) {
          Text('手动扣款')
            .fontSize(13)
            .fontColor('#7A828C')
            .layoutWeight(1)
          TextInput({ placeholder: '0', text: this.settleDeduct })
            .width(110)
            .type(InputType.Number)
            .onChange((v: string) => {
              this.settleDeduct = v;
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        Row()
          .width('100%')
          .height(1)
          .backgroundColor('#E8EBF0')
        Row() {
          Text('应退金额')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .layoutWeight(1)
          Text(formatMoney(this.refundAmount()))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.refundAmount() >= 0 ? '#2E9E6B' : '#E5484D')
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        Row({ space: 10 }) {
          Button('取消')
            .layoutWeight(1)
            .backgroundColor('#E8EBF0')
            .fontColor('#1B1F24')
            .onClick(() => {
              this.showSettle = false;
            })
          Button('确认退租')
            .layoutWeight(1)
            .backgroundColor('#E5484D')
            .fontColor('#FFFFFF')
            .onClick(() => {
              this.confirmSettle();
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
          Row() {
            Text('租约')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .layoutWeight(1)
            Button('+ 新增租约')
              .fontSize(13)
              .height(32)
              .backgroundColor('#3B6FB6')
              .fontColor('#FFFFFF')
              .onClick(() => {
                this.openAdd();
              })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          if (this.leases.length === 0) {
            Column() {
              EmptyState({ icon: '📄', text: '还没有租约', hint: '点击右上角「新增租约」签约' })
            }
            .width('100%')
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
          } else {
            ForEach(this.leases, (lease: Lease) => {
              this.leaseCard(lease)
            }, (lease: Lease) => 'lease_' + lease.id)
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

      if (this.showAdd) {
        this.addOverlay()
      }

      if (this.showSettle) {
        this.settleOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }
}
