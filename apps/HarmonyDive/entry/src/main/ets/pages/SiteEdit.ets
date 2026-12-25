import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Site } from '../model/Site';
import { SITE_TYPES, DIFFICULTIES } from '../data/Options';
import { SiteDao } from '../db/SiteDao';
import { DateUtil } from '../util/DateUtil';
import { SectionCard } from '../components/SectionCard';

@Entry
@Component
struct SiteEdit {
  @State s: Site = new Site();
  @State isEdit: boolean = false;

  async aboutToAppear(): Promise<void> {
    let id: number = 0;
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params !== null && params.id !== undefined && params.id !== null) {
      id = Number(params.id);
    }
    if (id > 0) {
      try {
        const found: Site | null = await SiteDao.queryById(id);
        if (found !== null) {
          this.s = found;
          this.isEdit = true;
        }
      } catch (e) {
        console.error('SiteEdit.load failed', e);
      }
    }
  }

  private numOf(v: string): number {
    const n = Number(v);
    return isNaN(n) ? 0 : n;
  }

  private numText(v: number): string {
    return v > 0 ? '' + v : '';
  }

  async save(): Promise<void> {
    if (this.s.name.trim() === "") {
      promptAction.showToast({ message: "请填写潜点名称" });
      return;
    }
    try {
      if (this.isEdit) {
        await SiteDao.update(this.s);
      } else {
        await SiteDao.insert(this.s);
      }
    } catch (e) {
      console.error('SiteEdit.save failed', e);
    }
    AppStorage.setOrCreate("dive_refresh", DateUtil.nowTs());
    promptAction.showToast({ message: "已保存" });
    router.back();
  }

  private async doDelete(): Promise<void> {
    try {
      await SiteDao.remove(this.s.id);
    } catch (e) {
      console.error('SiteEdit.delete failed', e);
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
        Text(this.isEdit ? "编辑潜点" : "新增潜点")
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
          SectionCard({ title: "基本信息" }) {
            Column() {
              Row() {
                Text("名称")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(80)
                TextInput({ text: this.s.name, placeholder: "潜点名称（必填）" })
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.s.name = v;
                  })
              }
              .width("100%")
              .margin({ bottom: 10 })
              .alignItems(VerticalAlign.Center)

              Row() {
                Text("地区")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(80)
                TextInput({ text: this.s.region, placeholder: "如 海南三亚" })
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.s.region = v;
                  })
              }
              .width("100%")
              .margin({ bottom: 10 })
              .alignItems(VerticalAlign.Center)

              Text("类型")
                .fontSize(12)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(SITE_TYPES, (item: string) => {
                  Text(item)
                    .fontSize(12)
                    .fontColor(this.s.siteType === item ? "#FFFFFF" : "#7A8A99")
                    .backgroundColor(this.s.siteType === item ? "#0E5C8A" : "#F4F7FA")
                    .borderRadius(14)
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .margin({ right: 8, bottom: 8 })
                    .onClick(() => {
                      this.s.siteType = item;
                    })
                }, (item: string) => item)
              }
              .width("100%")

              Row() {
                Text("最大深度 (m)")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(100)
                TextInput({ text: this.numText(this.s.maxDepth), placeholder: "0" })
                  .type(InputType.Number)
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.s.maxDepth = this.numOf(v);
                  })
              }
              .width("100%")
              .margin({ bottom: 10 })
              .alignItems(VerticalAlign.Center)

              Text("难度")
                .fontSize(12)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(DIFFICULTIES, (item: string) => {
                  Text(item)
                    .fontSize(12)
                    .fontColor(this.s.difficulty === item ? "#FFFFFF" : "#7A8A99")
                    .backgroundColor(this.s.difficulty === item ? "#0E5C8A" : "#F4F7FA")
                    .borderRadius(14)
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .margin({ right: 8, bottom: 8 })
                    .onClick(() => {
                      this.s.difficulty = item;
                    })
                }, (item: string) => item)
              }
              .width("100%")
            }
            .width("100%")
          }

          SectionCard({ title: "补充" }) {
            Column() {
              Row() {
                Text("最佳季节")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(80)
                TextInput({ text: this.s.bestSeason, placeholder: "如 4-10 月" })
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.s.bestSeason = v;
                  })
              }
              .width("100%")
              .margin({ bottom: 10 })
              .alignItems(VerticalAlign.Center)

              Text("风险提示")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextArea({ text: this.s.hazards, placeholder: "洋流、水深、水下地形等风险" })
                .fontSize(14)
                .fontColor("#16232E")
                .placeholderColor("#7A8A99")
                .backgroundColor("#F4F7FA")
                .borderRadius(8)
                .height(76)
                .width("100%")
                .margin({ bottom: 10 })
                .onChange((v: string) => {
                  this.s.hazards = v;
                })

              Text("交通说明")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextArea({ text: this.s.access, placeholder: "如何到达潜点" })
                .fontSize(14)
                .fontColor("#16232E")
                .placeholderColor("#7A8A99")
                .backgroundColor("#F4F7FA")
                .borderRadius(8)
                .height(76)
                .width("100%")
                .margin({ bottom: 10 })
                .onChange((v: string) => {
                  this.s.access = v;
                })

              Text("备注")
                .fontSize(13)
                .fontColor("#7A8A99")
                .width("100%")
                .margin({ bottom: 6 })
              TextArea({ text: this.s.notes, placeholder: "其他补充信息" })
                .fontSize(14)
                .fontColor("#16232E")
                .placeholderColor("#7A8A99")
                .backgroundColor("#F4F7FA")
                .borderRadius(8)
                .height(76)
                .width("100%")
                .onChange((v: string) => {
                  this.s.notes = v;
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
                  title: "删除潜点",
                  message: "删除后不可恢复，相关潜水将解除关联",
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
