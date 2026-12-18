import pasteboard from '@ohos.pasteboard';
import promptAction from '@ohos.promptAction';
import { KitItem } from '../model/KitItem';
import { DrillLog } from '../model/DrillLog';
import { CPR_TARGET_LABELS } from '../model/Enums';
import { KitDao } from '../db/KitDao';
import { DrillDao } from '../db/DrillDao';
import { daysUntil, lastNDays, shortDate, formatDuration } from '../util/DateUtil';
import { StatCard } from '../components/StatCard';
import { DrillChart } from '../components/DrillChart';

@Component
export struct KitView {
  @Link @Watch('onRefresh') refreshTick: number;
  @Link tabIndex: number;

  @State items: KitItem[] = [];
  @State drillLogs: DrillLog[] = [];
  @State last7: number[] = [];
  @State labels7: string[] = [];
  @State showAdd: boolean = false;
  @State editingId: number = 0;
  @State fName: string = '';
  @State fQty: string = '';
  @State fUnit: string = '';
  @State fExpire: string = '';
  @State fLocation: string = '';
  @State totalCount: number = 0;
  @State expiringCount: number = 0;
  @State expiredCount: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      const kitDao: KitDao = new KitDao();
      const drillDao: DrillDao = new DrillDao();
      this.items = await kitDao.queryAll();
      this.totalCount = await kitDao.countAll();
      this.expiringCount = await kitDao.countExpiring(30);
      this.expiredCount = await kitDao.countExpired();
      const logs: DrillLog[] = await drillDao.queryAll();
      this.drillLogs = logs.slice(0, 10);
      this.last7 = await drillDao.last7Counts();
      const days: string[] = lastNDays(7);
      const labels: string[] = [];
      for (let i: number = 0; i < days.length; i++) {
        labels.push(shortDate(days[i]));
      }
      this.labels7 = labels;
    } catch (err) {
      console.error('[KitView] load: ' + JSON.stringify(err));
      promptAction.showToast({ message: '加载急救箱失败' });
    }
  }

  private expireColor(item: KitItem): string {
    if (item.expireDate === '') {
      return '#7A828C';
    }
    const d: number = daysUntil(item.expireDate);
    if (d < 0) {
      return '#E5484D';
    }
    if (d <= 30) {
      return '#F5A623';
    }
    return '#7A828C';
  }

  private expireText(item: KitItem): string {
    if (item.expireDate === '') {
      return '未设置有效期';
    }
    const d: number = daysUntil(item.expireDate);
    if (d < 0) {
      return '已过期 ' + Math.abs(d) + ' 天';
    }
    if (d === 0) {
      return '今天到期';
    }
    if (d <= 30) {
      return d + ' 天后到期';
    }
    return '有效期至 ' + item.expireDate;
  }

  private openAddForm(): void {
    this.editingId = 0;
    this.fName = '';
    this.fQty = '';
    this.fUnit = '';
    this.fExpire = '';
    this.fLocation = '';
    this.showAdd = true;
  }

  private openEditForm(item: KitItem): void {
    this.editingId = item.id;
    this.fName = item.name;
    this.fQty = '' + item.quantity;
    this.fUnit = item.unit;
    this.fExpire = item.expireDate;
    this.fLocation = item.location;
    this.showAdd = true;
  }

  private closeForm(): void {
    this.showAdd = false;
    this.editingId = 0;
  }

  async saveForm(): Promise<void> {
    try {
      const name: string = this.fName.trim();
      if (name === '') {
        promptAction.showToast({ message: '请填写物品名称' });
        return;
      }
      const qty: number = parseFloat(this.fQty.trim());
      if (Number.isNaN(qty) || qty <= 0) {
        promptAction.showToast({ message: '请输入正确的数量' });
        return;
      }
      const expire: string = this.fExpire.trim();
      if (expire !== '' && !/^\d{4}-\d{2}-\d{2}$/.test(expire)) {
        promptAction.showToast({ message: '有效期格式应为 YYYY-MM-DD' });
        return;
      }
      const dao: KitDao = new KitDao();
      if (this.editingId > 0) {
        const item: KitItem = new KitItem(this.editingId, name, qty, this.fUnit.trim(), expire,
          this.fLocation.trim(), 0);
        const oldList: KitItem[] = this.items;
        for (let i: number = 0; i < oldList.length; i++) {
          if (oldList[i].id === this.editingId) {
            item.checked = oldList[i].checked;
            break;
          }
        }
        await dao.updateItem(item);
        promptAction.showToast({ message: '已更新物品' });
      } else {
        const item: KitItem = new KitItem(0, name, qty, this.fUnit.trim(), expire,
          this.fLocation.trim(), 0);
        await dao.insertItem(item);
        promptAction.showToast({ message: '已添加物品' });
      }
      this.closeForm();
      await this.load();
    } catch (err) {
      console.error('[KitView] saveForm: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存失败' });
    }
  }

  async toggleChecked(id: number, isOn: boolean): Promise<void> {
    try {
      const dao: KitDao = new KitDao();
      await dao.updateChecked(id, isOn ? 1 : 0);
      await this.load();
    } catch (err) {
      console.error('[KitView] toggleChecked: ' + JSON.stringify(err));
      promptAction.showToast({ message: '更新状态失败' });
    }
  }

  confirmDeleteItem(item: KitItem): void {
    AlertDialog.show({
      title: '删除物品',
      message: '确定删除「' + item.name + '」吗？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.deleteItem(item.id);
        }
      }
    });
  }

  async deleteItem(id: number): Promise<void> {
    try {
      const dao: KitDao = new KitDao();
      await dao.deleteItem(id);
      promptAction.showToast({ message: '已删除' });
      await this.load();
    } catch (err) {
      console.error('[KitView] deleteItem: ' + JSON.stringify(err));
      promptAction.showToast({ message: '删除失败' });
    }
  }

  async generateSupplyList(): Promise<void> {
    try {
      const lines: string[] = [];
      for (let i: number = 0; i < this.items.length; i++) {
        const it: KitItem = this.items[i];
        const overdue: boolean = it.expireDate !== '' && daysUntil(it.expireDate) < 0;
        if (it.checked === 0 || overdue) {
          lines.push('- ' + it.name + ' ' + it.quantity + it.unit);
        }
      }
      if (lines.length === 0) {
        promptAction.showToast({ message: '急救箱物品齐全，无需补货' });
        return;
      }
      const text: string = '急救箱补货清单\n' + lines.join('\n');
      const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text);
      await pasteboard.getSystemPasteboard().setData(data);
      promptAction.showToast({ message: '补货清单已复制' });
    } catch (err) {
      console.error('[KitView] generateSupplyList: ' + JSON.stringify(err));
      promptAction.showToast({ message: '复制失败' });
    }
  }

  confirmDeleteLog(log: DrillLog): void {
    AlertDialog.show({
      title: '删除演练记录',
      message: '确定删除 ' + log.date + ' ' + log.time + ' 的演练记录吗？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.deleteLog(log.id);
        }
      }
    });
  }

  async deleteLog(id: number): Promise<void> {
    try {
      const dao: DrillDao = new DrillDao();
      await dao.deleteLog(id);
      promptAction.showToast({ message: '已删除记录' });
      await this.load();
    } catch (err) {
      console.error('[KitView] deleteLog: ' + JSON.stringify(err));
      promptAction.showToast({ message: '删除失败' });
    }
  }

  private targetLabel(target: number): string {
    if (target >= 0 && target < CPR_TARGET_LABELS.length) {
      return CPR_TARGET_LABELS[target];
    }
    return '成人';
  }

  @Builder
  addForm() {
    Column({ space: 10 }) {
      Text(this.editingId > 0 ? '编辑物品' : '添加物品')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1B1F24')
        .width('100%')

      TextInput({ placeholder: '名称，如 创可贴', text: this.fName })
        .height(42)
        .fontSize(14)
        .backgroundColor('#F5F6F8')
        .borderRadius(8)
        .onChange((value: string) => {
          this.fName = value;
        })

      TextInput({ placeholder: '数量，如 10', text: this.fQty })
        .height(42)
        .fontSize(14)
        .backgroundColor('#F5F6F8')
        .borderRadius(8)
        .onChange((value: string) => {
          this.fQty = value;
        })

      TextInput({ placeholder: '单位，如 片 / 卷 / 瓶', text: this.fUnit })
        .height(42)
        .fontSize(14)
        .backgroundColor('#F5F6F8')
        .borderRadius(8)
        .onChange((value: string) => {
          this.fUnit = value;
        })

      TextInput({ placeholder: '有效期 YYYY-MM-DD（可留空）', text: this.fExpire })
        .height(42)
        .fontSize(14)
        .backgroundColor('#F5F6F8')
        .borderRadius(8)
        .onChange((value: string) => {
          this.fExpire = value;
        })

      TextInput({ placeholder: '存放位置，如 客厅抽屉', text: this.fLocation })
        .height(42)
        .fontSize(14)
        .backgroundColor('#F5F6F8')
        .borderRadius(8)
        .onChange((value: string) => {
          this.fLocation = value;
        })

      Row({ space: 10 }) {
        Button('取消')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#7A828C')
          .backgroundColor('#ECEFF3')
          .borderRadius(21)
          .onClick(() => {
            this.closeForm();
          })
        Button('保存')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#3B6FB6')
          .borderRadius(21)
          .onClick(() => {
            this.saveForm();
          })
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .width('90%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .alignItems(HorizontalAlign.Start)
    .onClick((event: ClickEvent) => {
      event.stopPropagation();
    })
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 12 }) {
          Row() {
            Text('急救箱')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .layoutWeight(1)
            Text('🧰')
              .fontSize(26)
          }
          .width('100%')
          .margin({ top: 16 })
          .alignItems(VerticalAlign.Center)

          Row({ space: 8 }) {
            StatCard({ label: '物品数', value: '' + this.totalCount, accent: '#3B6FB6' })
              .layoutWeight(1)
            StatCard({ label: '30 天内过期', value: '' + this.expiringCount, accent: '#F5A623' })
              .layoutWeight(1)
            StatCard({ label: '已过期', value: '' + this.expiredCount, accent: '#E5484D' })
              .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)

          if (this.expiredCount > 0) {
            Text('⚠️ ' + this.expiredCount + ' 件物品已过期，请及时更换')
              .fontSize(13)
              .fontColor('#B3261E')
              .backgroundColor('#FDECEC')
              .padding({ top: 9, bottom: 9, left: 12, right: 12 })
              .borderRadius(8)
              .width('100%')
          } else if (this.expiringCount > 0) {
            Text('⚠️ ' + this.expiringCount + ' 件物品将在 30 天内过期，请留意')
              .fontSize(13)
              .fontColor('#8A5A00')
              .backgroundColor('#FFF4DB')
              .padding({ top: 9, bottom: 9, left: 12, right: 12 })
              .borderRadius(8)
              .width('100%')
          }

          Button('+ 添加物品')
            .width('100%')
            .height(44)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .backgroundColor('#3B6FB6')
            .borderRadius(22)
            .onClick(() => {
              this.openAddForm();
            })

          if (this.items.length === 0) {
            Text('还没有物品，点击上方按钮添加')
              .fontSize(13)
              .fontColor('#7A828C')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 20, bottom: 20 })
          } else {
            ForEach(this.items, (item: KitItem) => {
              Column({ space: 8 }) {
                Row({ space: 10 }) {
                  Column({ space: 5 }) {
                    Text(item.name)
                      .fontSize(15)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#1B1F24')
                    Text(item.quantity + item.unit + (item.location !== '' ? ' · ' + item.location : ''))
                      .fontSize(12)
                      .fontColor('#7A828C')
                    Text(this.expireText(item))
                      .fontSize(12)
                      .fontColor(this.expireColor(item))
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)

                  Toggle({ type: ToggleType.Switch, isOn: item.checked === 1 })
                    .selectedColor('#2E9E6B')
                    .onChange((isOn: boolean) => {
                      this.toggleChecked(item.id, isOn);
                    })
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                Row({ space: 12 }) {
                  Text('编辑')
                    .fontSize(13)
                    .fontColor('#3B6FB6')
                    .padding({ top: 4, bottom: 4, left: 8, right: 8 })
                    .onClick(() => {
                      this.openEditForm(item);
                    })
                  Text('删除')
                    .fontSize(13)
                    .fontColor('#E5484D')
                    .padding({ top: 4, bottom: 4, left: 8, right: 8 })
                    .onClick(() => {
                      this.confirmDeleteItem(item);
                    })
                }
                .width('100%')
                .justifyContent(FlexAlign.End)
              }
              .width('100%')
              .padding({ top: 12, bottom: 10, left: 14, right: 14 })
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
            }, (item: KitItem) => 'kit-' + item.id)
          }

          Button('生成补货清单')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontColor('#3B6FB6')
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .onClick(() => {
              this.generateSupplyList();
            })

          Text('演练记录')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
            .margin({ top: 6 })

          Column() {
            DrillChart({ counts: this.last7, labels: this.labels7 })
          }
          .width('100%')
          .padding({ left: 8, right: 8, top: 8, bottom: 8 })
          .backgroundColor('#FFFFFF')
          .borderRadius(12)

          if (this.drillLogs.length === 0) {
            Text('暂无演练记录，去 CPR 节拍器练一练吧')
              .fontSize(13)
              .fontColor('#7A828C')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 12, bottom: 12 })
          } else {
            ForEach(this.drillLogs, (log: DrillLog) => {
              Row({ space: 8 }) {
                Column({ space: 4 }) {
                  Text(log.date + ' ' + log.time)
                    .fontSize(13)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#1B1F24')
                  Text(this.targetLabel(log.target) + ' · ' + formatDuration(log.durationSec) +
                    ' · ' + log.pressCount + ' 次 · ' + log.bpm + ' BPM')
                    .fontSize(12)
                    .fontColor('#7A828C')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Text('删除')
                  .fontSize(13)
                  .fontColor('#E5484D')
                  .padding({ top: 6, bottom: 6, left: 8, right: 8 })
                  .onClick(() => {
                    this.confirmDeleteLog(log);
                  })
              }
              .width('100%')
              .padding({ top: 12, bottom: 12, left: 14, right: 14 })
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .alignItems(VerticalAlign.Center)
            }, (log: DrillLog) => 'drill-' + log.id)
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 24 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

      if (this.showAdd) {
        Column() {
          this.addForm()
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.45)')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.closeForm();
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
