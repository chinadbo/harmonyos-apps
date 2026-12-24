import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Project, PROJECT_TYPES, PROJECT_STATUS } from "../model/Project";
import { Yarn } from "../model/Yarn";
import { ProjectDao } from "../db/ProjectDao";
import { YarnDao } from "../db/YarnDao";
import { nowTs } from "../util/DateUtil";

@Entry
@Component
struct ProjectEdit {
  @State p: Project = new Project();
  @State isEdit: boolean = false;
  @State yarns: Yarn[] = [];
  @State showYarn: boolean = false;

  async aboutToAppear(): Promise<void> {
    this.yarns = await YarnDao.queryAll();
    const params: Record<string, Object> | undefined = router.getParams() as Record<string, Object>;
    if (params) {
      const raw: Object | undefined = params["id"];
      if (raw) {
        const id: number = raw as number;
        const found: Project | null = await ProjectDao.queryById(id);
        if (found !== null) {
          this.p = found;
          this.isEdit = true;
        }
      }
    }
  }

  @Builder
  fieldLabel(text: string) {
    Text(text)
      .fontSize(13)
      .fontColor('#7A828C')
      .width('100%')
      .margin({ top: 12, bottom: 6 })
  }

  yarnName(): string {
    if (this.p.yarnId <= 0) {
      return "未关联";
    }
    for (let i = 0; i < this.yarns.length; i++) {
      if (this.yarns[i].id === this.p.yarnId) {
        return this.yarns[i].brand + " " + this.yarns[i].colorName;
      }
    }
    return "未关联";
  }

  async save(): Promise<void> {
    if (this.p.name.trim() === "") {
      promptAction.showToast({ message: "请输入项目名称" });
      return;
    }
    if (this.isEdit) {
      await ProjectDao.update(this.p);
    } else {
      await ProjectDao.insert(this.p);
    }
    AppStorage.setOrCreate("knit_refresh", nowTs());
    promptAction.showToast({ message: "已保存" });
    router.back();
  }

  confirmDelete(): void {
    AlertDialog.show({
      title: "删除项目",
      message: "确定删除「" + this.p.name + "」及其计数历史？",
      primaryButton: {
        value: "取消",
        action: () => {
        }
      },
      secondaryButton: {
        value: "删除",
        fontColor: "#C0392B",
        action: () => {
          this.doDelete();
        }
      }
    });
  }

  async doDelete(): Promise<void> {
    await ProjectDao.remove(this.p.id);
    AppStorage.setOrCreate("knit_refresh", nowTs());
    promptAction.showToast({ message: "已删除" });
    router.back();
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Text("←")
            .fontSize(22)
            .fontColor('#1B1F24')
            .padding({ right: 12, top: 4, bottom: 4 })
            .onClick(() => {
              router.back();
            })
          Text(this.isEdit ? "编辑项目" : "新增项目")
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
        }
        .width('100%')
        .height(48)

        Scroll() {
          Column() {
            this.fieldLabel("项目名称 *")
            TextInput({ text: this.p.name, placeholder: "如：云朵开衫" })
              .fontSize(14)
              .placeholderColor('#7A828C')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .height(42)
              .width('100%')
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => {
                this.p.name = v;
              })

            this.fieldLabel("类型")
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(PROJECT_TYPES, (item: string) => {
                Text(item)
                  .fontSize(13)
                  .fontColor(this.p.craftType === item ? '#FFFFFF' : '#7A828C')
                  .backgroundColor(this.p.craftType === item ? '#7A4E2D' : '#FFFFFF')
                  .borderRadius(14)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .margin({ right: 8, bottom: 8 })
                  .onClick(() => {
                    this.p.craftType = item;
                  })
              }, (item: string) => item)
            }
            .width('100%')

            this.fieldLabel("状态")
            Row() {
              ForEach(PROJECT_STATUS, (item: string) => {
                Text(item)
                  .fontSize(13)
                  .fontColor(this.p.status === item ? '#FFFFFF' : '#7A828C')
                  .backgroundColor(this.p.status === item ? '#7A4E2D' : '#FFFFFF')
                  .borderRadius(14)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .margin({ right: 8 })
                  .onClick(() => {
                    this.p.status = item;
                  })
              }, (item: string) => item)
            }
            .width('100%')

            this.fieldLabel("针号")
            TextInput({ text: this.p.needleSize, placeholder: "如 4.0mm / 钩针 5/0" })
              .fontSize(14)
              .placeholderColor('#7A828C')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .height(42)
              .width('100%')
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => {
                this.p.needleSize = v;
              })

            this.fieldLabel("gauge 针数（每 10cm）")
            TextInput({
              text: this.p.gaugeStitches > 0 ? this.p.gaugeStitches.toString() : "",
              placeholder: "10cm 针数"
            })
              .type(InputType.Number)
              .fontSize(14)
              .placeholderColor('#7A828C')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .height(42)
              .width('100%')
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => {
                this.p.gaugeStitches = Number(v);
              })

            this.fieldLabel("gauge 行数（每 10cm）")
            TextInput({
              text: this.p.gaugeRows > 0 ? this.p.gaugeRows.toString() : "",
              placeholder: "10cm 行数"
            })
              .type(InputType.Number)
              .fontSize(14)
              .placeholderColor('#7A828C')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .height(42)
              .width('100%')
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => {
                this.p.gaugeRows = Number(v);
              })

            this.fieldLabel("起针数")
            TextInput({
              text: this.p.castOn > 0 ? this.p.castOn.toString() : "",
              placeholder: "起针数"
            })
              .type(InputType.Number)
              .fontSize(14)
              .placeholderColor('#7A828C')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .height(42)
              .width('100%')
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => {
                this.p.castOn = Math.floor(Number(v) || 0);
              })

            this.fieldLabel("目标行数（0 = 未设）")
            TextInput({
              text: this.p.targetRows > 0 ? this.p.targetRows.toString() : "",
              placeholder: "目标行数"
            })
              .type(InputType.Number)
              .fontSize(14)
              .placeholderColor('#7A828C')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .height(42)
              .width('100%')
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => {
                this.p.targetRows = Math.floor(Number(v) || 0);
              })

            this.fieldLabel("花样段长（0 = 不分段）")
            TextInput({
              text: this.p.sectionGoal > 0 ? this.p.sectionGoal.toString() : "",
              placeholder: "每段行数"
            })
              .type(InputType.Number)
              .fontSize(14)
              .placeholderColor('#7A828C')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .height(42)
              .width('100%')
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => {
                this.p.sectionGoal = Math.floor(Number(v) || 0);
              })

            this.fieldLabel("关联线材")
            Row() {
              Text(this.yarnName())
                .fontSize(14)
                .fontColor(this.p.yarnId > 0 ? '#1B1F24' : '#7A828C')
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text("选择")
                .fontSize(13)
                .fontColor('#7A4E2D')
                .padding({ left: 12 })
                .onClick(() => {
                  this.showYarn = true;
                })
            }
            .width('100%')
            .height(42)
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .padding({ left: 12, right: 12 })
            .alignItems(VerticalAlign.Center)

            this.fieldLabel("主题色")
            Row() {
              Row()
                .width(28)
                .height(28)
                .borderRadius(6)
                .backgroundColor(this.p.colorTheme)
                .margin({ right: 10 })
              TextInput({ text: this.p.colorTheme, placeholder: "#7A4E2D" })
                .fontSize(14)
                .placeholderColor('#7A828C')
                .backgroundColor('#FFFFFF')
                .borderRadius(10)
                .height(42)
                .layoutWeight(1)
                .padding({ left: 12, right: 12 })
                .onChange((v: string) => {
                  this.p.colorTheme = v;
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            this.fieldLabel("备注")
            TextArea({ text: this.p.notes, placeholder: "记录编织要点、修改记录…" })
              .fontSize(14)
              .placeholderColor('#7A828C')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .height(90)
              .width('100%')
              .padding({ left: 12, right: 12, top: 10 })
              .onChange((v: string) => {
                this.p.notes = v;
              })
          }
          .width('100%')
          .padding({ bottom: 16 })
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)

        if (this.isEdit) {
          Button("删除")
            .fontSize(14)
            .fontColor('#C0392B')
            .backgroundColor('#FFFFFF')
            .height(42)
            .width('100%')
            .margin({ top: 8 })
            .onClick(() => {
              this.confirmDelete();
            })
        }

        Row() {
          Button("取消")
            .fontSize(15)
            .fontColor('#7A4E2D')
            .backgroundColor('#FFFFFF')
            .height(44)
            .layoutWeight(1)
            .margin({ right: 12 })
            .onClick(() => {
              router.back();
            })
          Button("保存")
            .fontSize(15)
            .fontColor('#FFFFFF')
            .backgroundColor('#7A4E2D')
            .height(44)
            .layoutWeight(1)
            .onClick(() => {
              this.save();
            })
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .width('100%')
      .height('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 12 })

      if (this.showYarn) {
        Column() {
          Blank()
            .width('100%')
            .layoutWeight(1)
            .onClick(() => {
              this.showYarn = false;
            })
          Column() {
            Text("选择线材")
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .width('100%')
              .margin({ bottom: 8 })
            if (this.yarns.length === 0) {
              Text("还没有线材，请先到线材页添加")
                .fontSize(13)
                .fontColor('#7A828C')
                .width('100%')
                .padding({ top: 16, bottom: 16 })
            } else {
              Scroll() {
                Column() {
                  ForEach(this.yarns, (item: Yarn) => {
                    Row() {
                      Row()
                        .width(20)
                        .height(20)
                        .borderRadius(4)
                        .backgroundColor(item.swatchColor)
                        .margin({ right: 10 })
                      Text(item.brand + " " + item.colorName)
                        .fontSize(14)
                        .fontColor(this.p.yarnId === item.id ? '#7A4E2D' : '#1B1F24')
                        .layoutWeight(1)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      if (this.p.yarnId === item.id) {
                        Text("✓")
                          .fontSize(14)
                          .fontColor('#7A4E2D')
                      }
                    }
                    .width('100%')
                    .padding({ top: 12, bottom: 12 })
                    .onClick(() => {
                      this.p.yarnId = item.id;
                      this.showYarn = false;
                    })
                  }, (item: Yarn) => item.id.toString())
                }
                .width('100%')
              }
              .width('100%')
              .constraintSize({ maxHeight: 360 })
              .scrollBar(BarState.Off)
            }
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius({ topLeft: 16, topRight: 16 })
          .padding(16)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.4)')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F4EF')
  }
}
