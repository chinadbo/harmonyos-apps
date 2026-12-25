import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Gear } from '../model/Gear';
import { GEAR_CATEGORIES } from '../data/Options';
import { GearDao } from '../db/GearDao';
import { DateUtil } from '../util/DateUtil';
import { DiveCalc } from '../util/DiveCalc';
import { SectionCard } from '../components/SectionCard';

@Entry
@Component
struct GearEdit {
  @State g: Gear = new Gear();
  @State isEdit: boolean = false;
  @State daysLeft: number = 9999;

  async aboutToAppear(): Promise<void> {
    let id: number = 0;
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params !== null && params.id !== undefined && params.id !== null) {
      id = Number(params.id);
    }
    if (id > 0) {
      try {
        const found: Gear | null = await GearDao.queryById(id);
        if (found !== null) {
          this.g = found;
          this.isEdit = true;
        }
      } catch (e) {
        console.error('GearEdit.load failed', e);
      }
    }
    this.recalc();
  }

  private numOf(v: string): number {
    const n = Number(v);
    return isNaN(n) ? 0 : n;
  }

  private numText(v: number): string {
    return v > 0 ? '' + v : '';
  }

  private recalc(): void {
    this.daysLeft = DiveCalc.serviceDaysLeft(this.g.lastService, this.g.serviceInterval);
  }

  private statusColor(): string {
    const label: string = DiveCalc.serviceLabel(this.daysLeft);
    if (label === "正常") {
      return "#2E9E6B";
    }
    if (label === "即将到期") {
      return "#D98C1F";
    }
    return "#E5484D";
  }

  async save(): Promise<void> {
    if (this.g.name.trim() === "") {
      promptAction.showToast({ message: "请填写装备名称" });
      return;
    }
    try {
      if (this.isEdit) {
        await GearDao.update(this.g);
      } else {
        await GearDao.insert(this.g);
      }
    } catch (e) {
      console.error('GearEdit.save failed', e);
    }
    AppStorage.setOrCreate("dive_refresh", DateUtil.nowTs());
    promptAction.showToast({ message: "已保存" });
    router.back();
  }

  private async doDelete(): Promise<void> {
    try {
      await GearDao.remove(this.g.id);
    } catch (e) {
      console.error('GearEdit.delete failed', e);
    }
    AppStorage.setOrCreate("dive_refresh", DateUtil.nowTs());
    router.back();
  }

  build() {
    Column() {
      Row() {
        Text("←")
          .fontSize(22)
          .fontColor("#16232E")
          .onClick(() => {
            router.back();
          })
        Text(this.isEdit ? "编辑装备" : "新增装备")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .margin({ left: 12 })
        Blank()
        Text("保存")
          .fontSize(15)
          .fontColor("#0E5C8A")
          .onClick(() => {
            this.save();
          })
      }
      .width("100%")
      .height(52)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)
      .backgroundColor("#FFFFFF")

      Scroll() {
        Column() {
          SectionCard({ title: "装备信息" }) {
            Column() {
              Row() {
                Text("名称")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(80)
                TextInput({ text: this.g.name, placeholder: "装备名称（必填）" })
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.g.name = v;
                  })
              }
              .width("100%")
              .margin({ bottom: 10 })
              .alignItems(VerticalAlign.Center)

              Text("分类")
                .fontSize(12)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(GEAR_CATEGORIES, (item: string) => {
                  Text(item)
                    .fontSize(12)
                    .fontColor(this.g.category === item ? "#FFFFFF" : "#7A8A99")
                    .backgroundColor(this.g.category === item ? "#0E5C8A" : "#F4F7FA")
                    .borderRadius(14)
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .margin({ right: 8, bottom: 8 })
                    .onClick(() => {
                      this.g.category = item;
                    })
                }, (item: string) => item)
              }
              .width("100%")

              Row() {
                Text("品牌")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(80)
                TextInput({ text: this.g.brand, placeholder: "如 Scubapro" })
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.g.brand = v;
                  })
              }
              .width("100%")
              .margin({ bottom: 10 })
              .alignItems(VerticalAlign.Center)

              Row() {
                Text("购入日期")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(80)
                TextInput({ text: this.g.purchaseDate, placeholder: "YYYY-MM-DD" })
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.g.purchaseDate = v;
                  })
              }
              .width("100%")
              .alignItems(VerticalAlign.Center)
            }
            .width("100%")
          }

          SectionCard({ title: "保养" }) {
            Column() {
              Row() {
                Text("保养周期 (月)")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(100)
                TextInput({ text: this.numText(this.g.serviceInterval), placeholder: "0 表示无需保养" })
                  .type(InputType.Number)
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.g.serviceInterval = this.numOf(v);
                    this.recalc();
                  })
              }
              .width("100%")
              .margin({ bottom: 10 })
              .alignItems(VerticalAlign.Center)

              Row() {
                Text("上次保养")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(100)
                TextInput({ text: this.g.lastService, placeholder: "YYYY-MM-DD" })
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.g.lastService = v;
                    this.recalc();
                  })
              }
              .width("100%")
              .margin({ bottom: 10 })
              .alignItems(VerticalAlign.Center)

              Text("当前状态：" + DiveCalc.serviceLabel(this.daysLeft))
                .fontSize(13)
                .fontColor(this.statusColor())
                .width("100%")
                .margin({ bottom: 10 })

              Text("备注")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextArea({ text: this.g.note, placeholder: "购买渠道、保修信息等" })
                .fontSize(14)
                .fontColor("#16232E")
                .placeholderColor("#7A8A99")
                .backgroundColor("#F4F7FA")
                .borderRadius(8)
                .height(76)
                .width("100%")
                .onChange((v: string) => {
                  this.g.note = v;
                })
            }
            .width("100%")
          }

          if (this.isEdit) {
            Button("删除")
              .fontSize(15)
              .fontColor("#FFFFFF")
              .backgroundColor("#E5484D")
              .width("100%")
              .height(44)
              .margin({ top: 2, bottom: 12 })
              .onClick(() => {
                AlertDialog.show({
                  title: "删除装备",
                  message: "删除后不可恢复",
                  primaryButton: {
                    value: "取消",
                    action: () => {
                    }
                  },
                  secondaryButton: {
                    value: "删除",
                    fontColor: "#E5484D",
                    action: () => {
                      this.doDelete();
                    }
                  }
                });
              })
          }
        }
        .width("100%")
        .padding(16)
      }
      .layoutWeight(1)
      .width("100%")
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
  }
}
