import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Rig } from "../model/Rig";
import { RigDao } from "../db/RigDao";
import { RigService } from "../service/RigService";
import { DateUtil } from "../util/DateUtil";
import { RIG_PURPOSES, RIG_STATUSES } from "../data/Options";
import { SectionCard } from "../components/SectionCard";

@Entry
@Component
struct RigEdit {
  @State r: Rig = new Rig();
  @State isEdit: boolean = false;

  async aboutToAppear(): Promise<void> {
    try {
      const raw: Object = router.getParams();
      if (raw === undefined || raw === null) {
        return;
      }
      const params: Record<string, Object> = raw as Record<string, Object>;
      const id: number = Number(params["id"]);
      if (isNaN(id) || id <= 0) {
        return;
      }
      const found: Rig | null = await RigDao.queryById(id);
      if (found !== null) {
        this.r = found;
        this.isEdit = true;
      }
    } catch (e) {
      console.error("RigEdit aboutToAppear failed: " + JSON.stringify(e));
    }
  }

  private numOf(v: string): number {
    const n: number = Number(v);
    return isNaN(n) ? 0 : n;
  }

  private async save(): Promise<void> {
    if (this.r.name.trim().length === 0) {
      promptAction.showToast({ message: "请填写配置单名称" });
      return;
    }
    try {
      if (this.r.createdAt <= 0) {
        this.r.createdAt = DateUtil.nowTs();
      }
      await RigService.saveRig(this.r);
      AppStorage.setOrCreate("rig_refresh", DateUtil.nowTs());
      router.back();
    } catch (e) {
      console.error("RigEdit save failed: " + JSON.stringify(e));
    }
  }

  async doRemove(): Promise<void> {
    try {
      await RigService.removeRig(this.r.id);
      AppStorage.setOrCreate("rig_refresh", DateUtil.nowTs());
      router.back();
    } catch (e) {
      console.error("RigEdit doRemove failed: " + JSON.stringify(e));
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
        Text(this.isEdit ? "编辑配置单" : "新增配置单")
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
          SectionCard({ title: "基本信息" }) {
            Column() {
              Text("名称")
                .fontSize(12)
                .fontColor("#7A8A99")
              TextInput({ text: this.r.name, placeholder: "如 入门游戏主机" })
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4, bottom: 10 })
                .onChange((v: string) => {
                  this.r.name = v;
                })

              Text("用途")
                .fontSize(12)
                .fontColor("#7A8A99")
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(RIG_PURPOSES, (item: string) => {
                  Text(item)
                    .fontSize(12)
                    .fontColor(this.r.purpose === item ? "#FFFFFF" : "#7A8A99")
                    .backgroundColor(this.r.purpose === item ? "#0E5C8A" : "#F4F7FA")
                    .borderRadius(14)
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .margin({ right: 8, top: 6 })
                    .onClick(() => {
                      this.r.purpose = item;
                    })
                }, (item: string) => item)
              }
              .width("100%")
              .margin({ bottom: 6 })

              Text("预算(元)")
                .fontSize(12)
                .fontColor("#7A8A99")
                .margin({ top: 4 })
              TextInput({ text: this.r.budget > 0 ? this.r.budget.toString() : "", placeholder: "0 表示不设预算" })
                .type(InputType.Number)
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4 })
                .onChange((v: string) => {
                  this.r.budget = this.numOf(v);
                })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }

          SectionCard({ title: "状态与备注" }) {
            Column() {
              Text("状态")
                .fontSize(12)
                .fontColor("#7A8A99")
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(RIG_STATUSES, (item: string) => {
                  Text(item)
                    .fontSize(12)
                    .fontColor(this.r.status === item ? "#FFFFFF" : "#7A8A99")
                    .backgroundColor(this.r.status === item ? "#0E5C8A" : "#F4F7FA")
                    .borderRadius(14)
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .margin({ right: 8, top: 6 })
                    .onClick(() => {
                      this.r.status = item;
                    })
                }, (item: string) => item)
              }
              .width("100%")
              .margin({ bottom: 6 })

              Text("备注")
                .fontSize(12)
                .fontColor("#7A8A99")
                .margin({ top: 4 })
              TextArea({ text: this.r.notes, placeholder: "选配思路 / 待定项" })
                .width("100%")
                .height(88)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4 })
                .onChange((v: string) => {
                  this.r.notes = v;
                })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }

          if (this.isEdit) {
            Button("删除配置单")
              .width("100%")
              .backgroundColor("#E5484D")
              .fontColor("#FFFFFF")
              .margin({ top: 4, bottom: 24 })
              .onClick(() => {
                AlertDialog.show({
                  title: "删除配置单",
                  message: "将同时删除该配置单下的全部部件",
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
