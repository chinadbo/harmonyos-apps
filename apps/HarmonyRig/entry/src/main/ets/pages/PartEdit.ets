import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Part } from "../model/Part";
import { PartDao } from "../db/PartDao";
import { RigService } from "../service/RigService";
import { DateUtil } from "../util/DateUtil";
import { PART_CATEGORIES, SOCKETS, MEM_GENS, FORM_FACTORS } from "../data/Options";
import { SectionCard } from "../components/SectionCard";

@Entry
@Component
struct PartEdit {
  @State p: Part = new Part();
  @State isEdit: boolean = false;
  @State rigId: number = 0;

  async aboutToAppear(): Promise<void> {
    try {
      const raw: Object = router.getParams();
      if (raw !== undefined && raw !== null) {
        const params: Record<string, Object> = raw as Record<string, Object>;
        const rigId: number = Number(params["rigId"]);
        this.rigId = isNaN(rigId) ? 0 : rigId;
        const id: number = Number(params["id"]);
        if (!isNaN(id) && id > 0) {
          const found: Part | null = await PartDao.queryById(id);
          if (found !== null) {
            this.p = found;
            this.isEdit = true;
          }
        } else {
          this.p.rigId = this.rigId;
        }
      }
      if (this.p.qty < 1) {
        this.p.qty = 1;
      }
    } catch (e) {
      console.error("PartEdit aboutToAppear failed: " + JSON.stringify(e));
    }
  }

  private numOf(v: string): number {
    const n: number = Number(v);
    return isNaN(n) ? 0 : n;
  }

  private async save(): Promise<void> {
    if (this.p.name.trim().length === 0) {
      promptAction.showToast({ message: "请填写部件名称" });
      return;
    }
    try {
      this.p.rigId = this.rigId;
      if (this.p.createdAt <= 0) {
        this.p.createdAt = DateUtil.nowTs();
      }
      await RigService.savePart(this.p);
      AppStorage.setOrCreate("rig_refresh", DateUtil.nowTs());
      router.back();
    } catch (e) {
      console.error("PartEdit save failed: " + JSON.stringify(e));
    }
  }

  async doRemove(): Promise<void> {
    try {
      await PartDao.remove(this.p.id);
      AppStorage.setOrCreate("rig_refresh", DateUtil.nowTs());
      router.back();
    } catch (e) {
      console.error("PartEdit doRemove failed: " + JSON.stringify(e));
    }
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
        Text(this.isEdit ? "编辑部件" : "添加部件")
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
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      Scroll() {
        Column() {
          SectionCard({ title: "部件信息" }) {
            Column() {
              Text("品类")
                .fontSize(12)
                .fontColor("#7A8A99")
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(PART_CATEGORIES, (item: string) => {
                  Text(item)
                    .fontSize(12)
                    .fontColor(this.p.category === item ? "#FFFFFF" : "#7A8A99")
                    .backgroundColor(this.p.category === item ? "#0E5C8A" : "#F4F7FA")
                    .borderRadius(14)
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .margin({ right: 8, top: 6 })
                    .onClick(() => {
                      this.p.category = item;
                    })
                }, (item: string) => item)
              }
              .width("100%")
              .margin({ bottom: 6 })

              Text("名称")
                .fontSize(12)
                .fontColor("#7A8A99")
                .margin({ top: 4 })
              TextInput({ text: this.p.name, placeholder: "如 Ryzen 5 7500F" })
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4, bottom: 10 })
                .onChange((v: string) => {
                  this.p.name = v;
                })

              Text("品牌")
                .fontSize(12)
                .fontColor("#7A8A99")
              TextInput({ text: this.p.brand, placeholder: "如 AMD" })
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4, bottom: 10 })
                .onChange((v: string) => {
                  this.p.brand = v;
                })

              Text("单价")
                .fontSize(12)
                .fontColor("#7A8A99")
              TextInput({ text: this.p.price > 0 ? this.p.price.toString() : "", placeholder: "元" })
                .type(InputType.Number)
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4, bottom: 10 })
                .onChange((v: string) => {
                  this.p.price = this.numOf(v);
                })

              Text("数量")
                .fontSize(12)
                .fontColor("#7A8A99")
              TextInput({ text: this.p.qty.toString(), placeholder: "1" })
                .type(InputType.Number)
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4 })
                .onChange((v: string) => {
                  this.p.qty = Math.max(1, Math.round(this.numOf(v)));
                })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }

          SectionCard({ title: "功耗与规格" }) {
            Column() {
              Text("TDP(W)")
                .fontSize(12)
                .fontColor("#7A8A99")
              TextInput({ text: this.p.tdp > 0 ? this.p.tdp.toString() : "", placeholder: "如 65" })
                .type(InputType.Number)
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4, bottom: 10 })
                .onChange((v: string) => {
                  this.p.tdp = this.numOf(v);
                })

              if (this.p.category === "CPU" || this.p.category === "主板") {
                Text("插槽")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(SOCKETS, (item: string) => {
                    Text(item)
                      .fontSize(12)
                      .fontColor(this.p.socket === item ? "#FFFFFF" : "#7A8A99")
                      .backgroundColor(this.p.socket === item ? "#0E5C8A" : "#F4F7FA")
                      .borderRadius(14)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .margin({ right: 8, top: 6 })
                      .onClick(() => {
                        this.p.socket = item;
                      })
                  }, (item: string) => item)
                }
                .width("100%")
                .margin({ bottom: 6 })
              }

              if (this.p.category === "主板" || this.p.category === "内存") {
                Text("内存代际")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(MEM_GENS, (item: string) => {
                    Text(item)
                      .fontSize(12)
                      .fontColor(this.p.memGen === item ? "#FFFFFF" : "#7A8A99")
                      .backgroundColor(this.p.memGen === item ? "#0E5C8A" : "#F4F7FA")
                      .borderRadius(14)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .margin({ right: 8, top: 6 })
                      .onClick(() => {
                        this.p.memGen = item;
                      })
                  }, (item: string) => item)
                }
                .width("100%")
                .margin({ bottom: 6 })
              }

              if (this.p.category === "主板" || this.p.category === "机箱") {
                Text(this.p.category === "机箱" ? "支持最大板型" : "板型")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(FORM_FACTORS, (item: string) => {
                    Text(item)
                      .fontSize(12)
                      .fontColor(this.p.formFactor === item ? "#FFFFFF" : "#7A8A99")
                      .backgroundColor(this.p.formFactor === item ? "#0E5C8A" : "#F4F7FA")
                      .borderRadius(14)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .margin({ right: 8, top: 6 })
                      .onClick(() => {
                        this.p.formFactor = item;
                      })
                  }, (item: string) => item)
                }
                .width("100%")
                .margin({ bottom: 6 })
              }

              if (this.p.category === "电源") {
                Text("额定功率 (W)")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                TextInput({ text: this.p.watt > 0 ? this.p.watt.toString() : "", placeholder: "如 650" })
                  .type(InputType.Number)
                  .width("100%")
                  .height(40)
                  .backgroundColor("#F4F7FA")
                  .borderRadius(10)
                  .margin({ top: 4 })
                  .onChange((v: string) => {
                    this.p.watt = this.numOf(v);
                  })
              }
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }

          SectionCard({ title: "备注" }) {
            Column() {
              TextArea({ text: this.p.notes, placeholder: "渠道 / 待定项" })
                .width("100%")
                .height(88)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .onChange((v: string) => {
                  this.p.notes = v;
                })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }

          if (this.isEdit) {
            Button("删除部件")
              .width("100%")
              .backgroundColor("#E5484D")
              .fontColor("#FFFFFF")
              .margin({ top: 4, bottom: 24 })
              .onClick(() => {
                AlertDialog.show({
                  title: "删除部件",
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
                      this.doRemove();
                    }
                  }
                });
              })
          }
        }
        .width("100%")
        .padding(16)
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
  }
}
