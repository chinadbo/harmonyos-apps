import promptAction from '@ohos.promptAction';
import { BudgetDao } from '../db/BudgetDao';
import { BudgetItem } from '../model/BudgetItem';
import { PAY_LABELS } from '../model/Enums';
import { fmt, pct } from '../util/MoneyUtil';
import { Store } from '../service/Store';
import { NotifyService } from '../service/NotifyService';
import { BUDGET_PRESETS, BudgetPresetItem } from '../data/BudgetPreset';
import { BudgetRing, RingSegment } from '../components/BudgetRing';
import { EmptyState } from '../components/EmptyState';

const BUDGET_COLORS: string[] = [
  '#FF6B8A', '#FF9F68', '#E8B23A', '#7BC47F', '#5BB4E5',
  '#8E8FFA', '#E58FD1', '#B08968', '#9AA0A6'
];

function itemKey(b: BudgetItem): string {
  return b.id.toString() + '|' + b.category + '|' + b.name + '|' + b.planned.toString() +
    '|' + b.actual.toString() + '|' + b.paid.toString() + '|' + b.vendor + '|' + b.note;
}

function numOr(s: string, def: number): number {
  const v: number = Number(s.trim());
  if (Number.isNaN(v) || v < 0) {
    return def;
  }
  return v;
}

@Component
export struct BudgetView {
  @Prop @Watch('onTickChange') tick: number = 0;
  @StorageLink('totalBudget') @Watch('onBudgetChange') totalBudget: number = 0;

  @State loading: boolean = true;
  @State items: BudgetItem[] = [];
  @State plannedTotal: number = 0;
  @State actualTotal: number = 0;
  @State paidTotal: number = 0;
  @State segments: RingSegment[] = [];

  private dao: BudgetDao = new BudgetDao();
  private editDialog: CustomDialogController = new CustomDialogController({
    builder: BudgetEditDialog({
      draft: new BudgetItem(),
      onSave: (b: BudgetItem): void => {
        this.persistBudget(b);
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });
  private totalDialog: CustomDialogController = new CustomDialogController({
    builder: BudgetTotalDialog({
      initial: 0,
      onSave: (v: string): boolean => this.handleTotalSave(v)
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    this.refresh();
  }

  onTickChange(propName: string): void {
    this.refresh();
  }

  onBudgetChange(propName: string): void {
    this.refresh();
  }

  private async refresh(): Promise<void> {
    try {
      const list: BudgetItem[] = await this.dao.queryAll();
      const planned: number = await this.dao.sumPlanned();
      const actual: number = await this.dao.sumActual();
      const paid: number = await this.dao.sumPaidActual();
      this.items = list;
      this.plannedTotal = planned;
      this.actualTotal = actual;
      this.paidTotal = paid;
      this.segments = this.buildSegments(list, actual > 0);
    } catch (err) {
      console.error('Budget refresh failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '预算数据加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private budgetBase(): number {
    return this.totalBudget > 0 ? this.totalBudget : this.plannedTotal;
  }

  private ringTotal(): number {
    let total: number = 0;
    for (let i = 0; i < this.segments.length; i++) {
      total += this.segments[i].value;
    }
    return total;
  }

  private ringPctText(): string {
    if (this.budgetBase() <= 0) {
      return '0%';
    }
    const used: number = this.actualTotal > 0 ? this.actualTotal : this.plannedTotal;
    return pct(used, this.budgetBase()).toString() + '%';
  }

  private buildSegments(items: BudgetItem[], useActual: boolean): RingSegment[] {
    const sums: Map<string, number> = new Map<string, number>();
    const order: string[] = [];
    for (let i = 0; i < items.length; i++) {
      const it: BudgetItem = items[i];
      const value: number = useActual ? it.actual : it.planned;
      if (value <= 0) {
        continue;
      }
      const current: number | undefined = sums.get(it.category);
      if (current === undefined) {
        sums.set(it.category, value);
        order.push(it.category);
      } else {
        sums.set(it.category, current + value);
      }
    }
    const segs: RingSegment[] = [];
    const added: string[] = [];
    for (let i = 0; i < BUDGET_PRESETS.length; i++) {
      const cat: string = BUDGET_PRESETS[i].category;
      const value: number | undefined = sums.get(cat);
      if (value !== undefined && value > 0) {
        const seg: RingSegment = new RingSegment();
        seg.label = cat;
        seg.value = value;
        seg.color = BUDGET_COLORS[i % BUDGET_COLORS.length];
        segs.push(seg);
        added.push(cat);
      }
    }
    for (let i = 0; i < order.length; i++) {
      const cat: string = order[i];
      if (added.indexOf(cat) >= 0) {
        continue;
      }
      const value: number | undefined = sums.get(cat);
      if (value !== undefined && value > 0) {
        const seg: RingSegment = new RingSegment();
        seg.label = cat;
        seg.value = value;
        seg.color = BUDGET_COLORS[segs.length % BUDGET_COLORS.length];
        segs.push(seg);
      }
    }
    return segs;
  }

  private openAdd(): void {
    this.editDialog = new CustomDialogController({
      builder: BudgetEditDialog({
        draft: new BudgetItem(),
        onSave: (b: BudgetItem): void => {
          this.persistBudget(b);
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.editDialog.open();
  }

  private openEdit(b: BudgetItem): void {
    const draft: BudgetItem = new BudgetItem();
    draft.id = b.id;
    draft.category = b.category;
    draft.name = b.name;
    draft.planned = b.planned;
    draft.actual = b.actual;
    draft.paid = b.paid;
    draft.vendor = b.vendor;
    draft.note = b.note;
    this.editDialog = new CustomDialogController({
      builder: BudgetEditDialog({
        draft: draft,
        onSave: (v: BudgetItem): void => {
          this.persistBudget(v);
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.editDialog.open();
  }

  private openTotal(): void {
    this.totalDialog = new CustomDialogController({
      builder: BudgetTotalDialog({
        initial: this.totalBudget,
        onSave: (v: string): boolean => this.handleTotalSave(v)
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.totalDialog.open();
  }

  private async persistBudget(b: BudgetItem): Promise<void> {
    const isEdit: boolean = b.id > 0;
    try {
      if (isEdit) {
        await this.dao.update(b);
      } else {
        await this.dao.insert(b);
      }
      await this.refresh();
      if (b.actual > b.planned) {
        await NotifyService.publish(
          2000 + b.id,
          '预算超支提醒',
          '「' + b.name + '」实际 ' + fmt(b.actual) + '，超出计划 ' + fmt(b.actual - b.planned)
        );
      }
      if (this.totalBudget > 0 && this.actualTotal > this.totalBudget) {
        await NotifyService.publish(
          999,
          '总预算超支',
          '当前已花 ' + fmt(this.actualTotal) + '，超出总预算 ' + fmt(this.actualTotal - this.totalBudget)
        );
      }
      promptAction.showToast({ message: isEdit ? '已保存' : '已添加' });
    } catch (err) {
      console.error('save budget failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存预算项失败' });
    }
  }

  private async togglePaid(b: BudgetItem): Promise<void> {
    try {
      const next: number = b.paid === 1 ? 0 : 1;
      await this.dao.updatePaid(b.id, next);
      promptAction.showToast({ message: next === 1 ? '已标记为已付' : '已标记为未付' });
      await this.refresh();
    } catch (err) {
      console.error('toggle paid failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '更新付款状态失败' });
    }
  }

  private confirmDelete(b: BudgetItem): void {
    AlertDialog.show({
      title: '删除预算项',
      message: '确定删除「' + b.name + '」吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.removeBudget(b.id);
        }
      }
    });
  }

  private async removeBudget(id: number): Promise<void> {
    try {
      await this.dao.delete(id);
      promptAction.showToast({ message: '已删除' });
      await this.refresh();
    } catch (err) {
      console.error('delete budget failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '删除失败' });
    }
  }

  private handleTotalSave(value: string): boolean {
    const amount: number = Number(value);
    if (value.trim() === '' || Number.isNaN(amount) || amount < 0) {
      promptAction.showToast({ message: '请输入有效的总预算' });
      return false;
    }
    this.persistTotal(amount);
    return true;
  }

  private async persistTotal(amount: number): Promise<void> {
    try {
      await Store.setTotalBudget(amount);
      AppStorage.setOrCreate<number>('totalBudget', amount);
      if (amount > 0) {
        await this.applyPlan(amount);
      }
      promptAction.showToast({ message: '总预算已更新' });
      await this.refresh();
    } catch (err) {
      console.error('save total budget failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存总预算失败' });
    }
  }

  private async applyPlan(total: number): Promise<void> {
    const list: BudgetItem[] = await this.dao.queryAll();
    for (let i = 0; i < list.length; i++) {
      const item: BudgetItem = list[i];
      if (item.planned > 0) {
        continue;
      }
      for (let j = 0; j < BUDGET_PRESETS.length; j++) {
        const preset: BudgetPresetItem = BUDGET_PRESETS[j];
        if (preset.category === item.category) {
          item.planned = Math.round(total * preset.ratio / 100);
          await this.dao.update(item);
          break;
        }
      }
    }
  }

  build() {
    Column() {
      Row() {
        Column({ space: 2 }) {
          Text('预算管理')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2C2C31')
          Text(this.totalBudget > 0 ? '总预算 ' + fmt(this.totalBudget) : '尚未设置总预算')
            .fontSize(12)
            .fontColor(this.totalBudget > 0 ? '#9A9AA2' : '#FF6B8A')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Button('+ 预算项')
          .type(ButtonType.Capsule)
          .fontSize(13)
          .fontColor(Color.White)
          .backgroundColor('#FF6B8A')
          .height(36)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            this.openAdd();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      Scroll() {
        Column({ space: 12 }) {
          Column({ space: 10 }) {
            Row() {
              Column({ space: 4 }) {
                Text('总预算').fontSize(11).fontColor('#9A9AA2')
                Text(fmt(this.budgetBase()))
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2C2C31')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              Column({ space: 4 }) {
                Text('计划合计').fontSize(11).fontColor('#9A9AA2')
                Text(fmt(this.plannedTotal))
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#2C2C31')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              Column({ space: 4 }) {
                Text('实际支出').fontSize(11).fontColor('#9A9AA2')
                Text(fmt(this.actualTotal))
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#FF6B8A')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              Column({ space: 4 }) {
                Text('剩余').fontSize(11).fontColor('#9A9AA2')
                Text(fmt(this.budgetBase() - this.actualTotal))
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.actualTotal > this.budgetBase() ? '#E5484D' : '#2E9B5B')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')

            Row() {
              Text(this.budgetBase() > 0 ? '已用 ' + pct(this.actualTotal, this.budgetBase()).toString() + '%' : '未设置预算')
                .fontSize(11)
                .fontColor('#9A9AA2')
              Blank()
              Text('已付 ' + fmt(this.paidTotal))
                .fontSize(11)
                .fontColor('#9A9AA2')
              Text('  设置总预算')
                .fontSize(11)
                .fontColor('#FF6B8A')
                .onClick(() => {
                  this.openTotal();
                })
            }
            .width('100%')

            if (this.totalBudget > 0 && this.actualTotal > this.totalBudget) {
              Row({ space: 6 }) {
                Text('⚠️').fontSize(14)
                Text('已超总预算 ' + fmt(this.actualTotal - this.totalBudget))
                  .fontSize(12)
                  .fontColor('#E5484D')
              }
              .width('100%')
              .padding(8)
              .backgroundColor('#FDEDEE')
              .borderRadius(10)
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({ radius: 12, color: '#14000000', offsetY: 4 })
          .alignItems(HorizontalAlign.Start)

          Column({ space: 10 }) {
            Row() {
              Text('分类占比')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor('#2C2C31')
              Blank()
              Text(this.actualTotal > 0 ? '按实际支出' : '按计划金额')
                .fontSize(11)
                .fontColor('#9A9AA2')
            }
            .width('100%')

            Row({ space: 12 }) {
              BudgetRing({
                segments: this.segments,
                size: 150,
                centerText: this.ringPctText(),
                centerSub: this.actualTotal > 0 ? '实际占比' : '计划占比'
              })
              Column({ space: 8 }) {
                Text(this.actualTotal > 0 ? '实际支出合计' : '计划金额合计')
                  .fontSize(11)
                  .fontColor('#9A9AA2')
                Text(fmt(this.ringTotal()))
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2C2C31')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Divider().color('#F2EAEC')
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(this.segments, (seg: RingSegment) => {
                    Row({ space: 5 }) {
                      Circle({ width: 8, height: 8 }).fill(seg.color)
                      Text(seg.label).fontSize(11).fontColor('#6E6E76')
                    }
                    .margin({ right: 10, bottom: 8 })
                  }, (seg: RingSegment) => seg.label + '|' + seg.value.toString())
                }
                .width('100%')
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({ radius: 12, color: '#14000000', offsetY: 4 })
          .alignItems(HorizontalAlign.Start)

          Row() {
            Text('预算明细')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor('#2C2C31')
            Text('  ' + this.items.length.toString() + ' 项')
              .fontSize(11)
              .fontColor('#9A9AA2')
            Blank()
            Text('+ 添加')
              .fontSize(12)
              .fontColor('#FF6B8A')
              .onClick(() => {
                this.openAdd();
              })
          }
          .width('100%')
          .padding({ left: 4, right: 4 })

          if (this.loading) {
            Column({ space: 10 }) {
              LoadingProgress().width(36).height(36).color('#FF6B8A')
              Text('正在加载预算…').fontSize(12).fontColor('#9A9AA2')
            }
            .width('100%')
            .padding({ top: 50, bottom: 50 })
          } else if (this.items.length === 0) {
            EmptyState({
              icon: '💰',
              title: '预算清单还是空的',
              desc: '添加分项，开始记录每一笔婚礼支出',
              actionText: '添加预算项',
              onAction: () => {
                this.openAdd();
              }
            })
          } else {
            ForEach(this.items, (b: BudgetItem) => {
              Column({ space: 8 }) {
                Row({ space: 6 }) {
                  Text(b.category)
                    .fontSize(10)
                    .fontColor('#8A6A74')
                    .backgroundColor('#FFEFF3')
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .borderRadius(8)
                  Text(b.name)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#2C2C31')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .layoutWeight(1)
                  Text(PAY_LABELS[b.paid])
                    .fontSize(10)
                    .fontColor(b.paid === 1 ? '#2E9B5B' : '#C98A00')
                    .backgroundColor(b.paid === 1 ? '#E6F6EC' : '#FFF4D6')
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .borderRadius(8)
                    .onClick(() => {
                      this.togglePaid(b);
                    })
                }
                .width('100%')

                Row() {
                  Column({ space: 2 }) {
                    Text('计划').fontSize(10).fontColor('#9A9AA2')
                    Text(fmt(b.planned)).fontSize(13).fontColor('#2C2C31')
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  Column({ space: 2 }) {
                    Text('实际').fontSize(10).fontColor('#9A9AA2')
                    Text(fmt(b.actual))
                      .fontSize(13)
                      .fontColor(b.actual > b.planned ? '#E5484D' : '#2C2C31')
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  Column({ space: 2 }) {
                    Text(b.actual > b.planned ? '超支' : '差额').fontSize(10).fontColor('#9A9AA2')
                    Text(fmt(b.actual > b.planned ? b.actual - b.planned : b.planned - b.actual))
                      .fontSize(13)
                      .fontColor(b.actual > b.planned ? '#E5484D' : '#2E9B5B')
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  if (b.actual > b.planned) {
                    Text('超支')
                      .fontSize(10)
                      .fontColor(Color.White)
                      .backgroundColor('#E5484D')
                      .padding({ left: 7, right: 7, top: 2, bottom: 2 })
                      .borderRadius(7)
                      .margin({ top: 10 })
                  }
                }
                .width('100%')

                if (b.planned > 0) {
                  Progress({
                    value: b.actual,
                    total: b.planned,
                    type: ProgressType.Linear
                  })
                    .width('100%')
                    .height(5)
                    .color(b.actual > b.planned ? '#E5484D' : '#FFB3C6')
                    .backgroundColor('#F3E9EC')
                    .style({ strokeWidth: 5 })
                }

                Row() {
                  Text(b.vendor === '' ? '未填写供应商' : b.vendor)
                    .fontSize(11)
                    .fontColor('#A0A0A8')
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text('编辑')
                    .fontSize(12)
                    .fontColor('#FF6B8A')
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .onClick(() => {
                      this.openEdit(b);
                    })
                  Text('删除')
                    .fontSize(12)
                    .fontColor('#E5484D')
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                    .onClick(() => {
                      this.confirmDelete(b);
                    })
                }
                .width('100%')
              }
              .width('100%')
              .padding(12)
              .backgroundColor(Color.White)
              .borderRadius(14)
              .shadow({ radius: 10, color: '#10000000', offsetY: 3 })
              .alignItems(HorizontalAlign.Start)
            }, (b: BudgetItem) => itemKey(b))
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 24 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F9')
  }
}

@CustomDialog
struct BudgetEditDialog {
  controller: CustomDialogController;
  draft: BudgetItem = new BudgetItem();
  onSave: (b: BudgetItem) => void = () => {
  };
  @State category: string = '';
  @State name: string = '';
  @State planned: string = '0';
  @State actual: string = '0';
  @State paid: number = 0;
  @State vendor: string = '';
  @State note: string = '';

  aboutToAppear(): void {
    this.category = this.draft.category === '' ? '其他' : this.draft.category;
    this.name = this.draft.name;
    this.planned = this.draft.planned.toString();
    this.actual = this.draft.actual.toString();
    this.paid = this.draft.paid;
    this.vendor = this.draft.vendor;
    this.note = this.draft.note;
  }

  private submit(): void {
    if (this.name.trim() === '') {
      promptAction.showToast({ message: '请填写预算项名称' });
      return;
    }
    const b: BudgetItem = new BudgetItem();
    b.id = this.draft.id;
    b.category = this.category.trim() === '' ? '其他' : this.category.trim();
    b.name = this.name.trim();
    b.planned = numOr(this.planned, 0);
    b.actual = numOr(this.actual, 0);
    b.paid = this.paid;
    b.vendor = this.vendor.trim();
    b.note = this.note.trim();
    this.onSave(b);
    this.controller.close();
  }

  build() {
    Column({ space: 12 }) {
      Text(this.draft.id > 0 ? '编辑预算项' : '新增预算项')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C2C31')
        .width('100%')

      Scroll() {
        Column({ space: 12 }) {
          Column({ space: 6 }) {
            Text('分类').fontSize(12).fontColor('#8A8A92').width('100%')
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(BUDGET_PRESETS, (preset: BudgetPresetItem) => {
                Text(preset.category)
                  .fontSize(11)
                  .fontColor(this.category === preset.category ? Color.White : '#6E6E76')
                  .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .backgroundColor(this.category === preset.category ? '#FF6B8A' : '#F7F3F4')
                  .borderRadius(12)
                  .margin({ right: 6, bottom: 6 })
                  .onClick(() => {
                    this.category = preset.category;
                  })
              }, (preset: BudgetPresetItem) => preset.category)
            }
            .width('100%')
            TextInput({ text: this.category, placeholder: '自定义分类' })
              .height(42)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.category = v;
              })
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('名称').fontSize(12).fontColor('#8A8A92').width('100%')
            TextInput({ text: this.name, placeholder: '如 婚宴餐饮' })
              .height(42)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.name = v;
              })
          }
          .width('100%')

          Row({ space: 12 }) {
            Column({ space: 6 }) {
              Text('计划金额（元）').fontSize(12).fontColor('#8A8A92').width('100%')
              TextInput({ text: this.planned, placeholder: '0' })
                .type(InputType.Number)
                .height(42)
                .backgroundColor('#F7F3F4')
                .borderRadius(10)
                .onChange((v: string) => {
                  this.planned = v;
                })
            }
            .layoutWeight(1)

            Column({ space: 6 }) {
              Text('实际金额（元）').fontSize(12).fontColor('#8A8A92').width('100%')
              TextInput({ text: this.actual, placeholder: '0' })
                .height(42)
                .backgroundColor('#F7F3F4')
                .borderRadius(10)
                .onChange((v: string) => {
                  this.actual = v;
                })
            }
            .layoutWeight(1)
          }
          .width('100%')

          Row() {
            Text('是否已付款').fontSize(12).fontColor('#8A8A92').layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.paid === 1 })
              .selectedColor('#FF6B8A')
              .onChange((isOn: boolean) => {
                this.paid = isOn ? 1 : 0;
              })
          }
          .width('100%')
          .padding({ top: 4, bottom: 4 })

          Column({ space: 6 }) {
            Text('供应商').fontSize(12).fontColor('#8A8A92').width('100%')
            TextInput({ text: this.vendor, placeholder: '选填' })
              .height(42)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.vendor = v;
              })
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('备注').fontSize(12).fontColor('#8A8A92').width('100%')
            TextArea({ text: this.note, placeholder: '选填' })
              .height(60)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.note = v;
              })
          }
          .width('100%')
        }
        .width('100%')
      }
      .width('100%')
      .constraintSize({ maxHeight: 440 })
      .scrollBar(BarState.Off)

      Row({ space: 12 }) {
        Button('取消')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#F2EAEC')
          .fontColor('#55555C')
          .onClick(() => {
            this.controller.close();
          })
        Button('保存')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#FF6B8A')
          .fontColor(Color.White)
          .onClick(() => {
            this.submit();
          })
      }
      .width('100%')
    }
    .width('90%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(18)
  }
}

@CustomDialog
struct BudgetTotalDialog {
  controller: CustomDialogController;
  initial: number = 0;
  onSave: (value: string) => boolean = () => true;
  @State text: string = '';

  aboutToAppear(): void {
    this.text = this.initial > 0 ? this.initial.toFixed(0) : '';
  }

  build() {
    Column({ space: 14 }) {
      Text('设置总预算')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C2C31')
        .width('100%')
      Text('空白计划项会按预设比例自动填入计划金额')
        .fontSize(12)
        .fontColor('#9A9AA2')
        .width('100%')
      TextInput({ text: this.text, placeholder: '如 200000' })
        .type(InputType.Number)
        .height(44)
        .backgroundColor('#F7F3F4')
        .borderRadius(10)
        .onChange((v: string) => {
          this.text = v;
        })
      Row({ space: 12 }) {
        Button('取消')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#F2EAEC')
          .fontColor('#55555C')
          .onClick(() => {
            this.controller.close();
          })
        Button('保存')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#FF6B8A')
          .fontColor(Color.White)
          .onClick(() => {
            if (this.onSave(this.text.trim())) {
              this.controller.close();
            }
          })
      }
      .width('100%')
    }
    .width('86%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(18)
  }
}
