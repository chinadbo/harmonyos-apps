import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Dive } from '../model/Dive';
import { Site } from '../model/Site';
import { ENTRY_TYPES, DIVE_TYPES, GAS_TYPES } from '../data/Options';
import { DiveDao } from '../db/DiveDao';
import { SiteDao } from '../db/SiteDao';
import { DiveService } from '../service/DiveService';
import { DateUtil } from '../util/DateUtil';
import { DiveCalc } from '../util/DiveCalc';
import { SectionCard } from '../components/SectionCard';

@Entry
@Component
struct DiveEdit {
  @State d: Dive = new Dive();
  @State isEdit: boolean = false;
  @State sites: Site[] = [];
  @State showSite: boolean = false;
  @State siteNameForShow: string = "";
  @State ndlText: string = "";
  @State stopText: string = "";
  @State sacText: string = "";
  private stars: number[] = [1, 2, 3, 4, 5];

  async aboutToAppear(): Promise<void> {
    try {
      this.sites = await SiteDao.queryAll();
    } catch (e) {
      console.error('DiveEdit.loadSites failed', e);
    }
    let id: number = 0;
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params !== null && params.id !== undefined && params.id !== null) {
      id = Number(params.id);
    }
    if (id > 0) {
      try {
        const found: Dive | null = await DiveDao.queryById(id);
        if (found !== null) {
          this.d = found;
          this.siteNameForShow = found.siteName;
          this.isEdit = true;
        }
      } catch (e) {
        console.error('DiveEdit.loadDive failed', e);
      }
    } else {
      this.d.diveDate = DateUtil.todayStr();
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

  recalc(): void {
    this.ndlText = DiveCalc.ndlStatus(this.d.maxDepth, this.d.durationMin);
    this.stopText = DiveCalc.safetyStop(this.d.maxDepth);
    const s: number = DiveCalc.sac(this.d.startBar, this.d.endBar, this.d.tankSizeL,
      this.d.maxDepth, this.d.durationMin);
    this.sacText = s > 0 ? ("SAC " + s + " L/min · " + DiveCalc.gasEfficiency(s)) : "";
  }

  async save(): Promise<void> {
    if (this.d.diveDate === "" || this.d.maxDepth <= 0) {
      promptAction.showToast({ message: "请填写日期与最大深度" });
      return;
    }
    try {
      await DiveService.save(this.d);
    } catch (e) {
      console.error('DiveEdit.save failed', e);
    }
    AppStorage.setOrCreate("dive_refresh", DateUtil.nowTs());
    router.back();
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Text("←")
            .fontSize(22)
            .fontColor("#16232E")
            .onClick(() => {
              router.back();
            })
          Text(this.isEdit ? "编辑潜水" : "新增潜水")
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
            SectionCard({ title: "基础信息" }) {
              Column() {
                Row() {
                  Text("日期")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(80)
                  TextInput({ text: this.d.diveDate, placeholder: "YYYY-MM-DD" })
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.diveDate = v;
                    })
                }
                .width("100%")
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("潜点")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                  Blank()
                  Text(this.d.siteName !== "" ? this.d.siteName : "选择潜点")
                    .fontSize(13)
                    .fontColor("#0E5C8A")
                    .onClick(() => {
                      this.showSite = true;
                    })
                }
                .width("100%")
                .padding({ top: 12, bottom: 4 })
                .alignItems(VerticalAlign.Center)

                Text("入水方式")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                  .width("100%")
                  .margin({ top: 8, bottom: 6 })
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(ENTRY_TYPES, (item: string) => {
                    Text(item)
                      .fontSize(12)
                      .fontColor(this.d.entryType === item ? "#FFFFFF" : "#7A8A99")
                      .backgroundColor(this.d.entryType === item ? "#0E5C8A" : "#F4F7FA")
                      .borderRadius(14)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .margin({ right: 8, bottom: 8 })
                      .onClick(() => {
                        this.d.entryType = item;
                      })
                  }, (item: string) => item)
                }
                .width("100%")

                Text("潜水类型")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                  .width("100%")
                  .margin({ top: 4, bottom: 6 })
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(DIVE_TYPES, (item: string) => {
                    Text(item)
                      .fontSize(12)
                      .fontColor(this.d.diveType === item ? "#FFFFFF" : "#7A8A99")
                      .backgroundColor(this.d.diveType === item ? "#0E5C8A" : "#F4F7FA")
                      .borderRadius(14)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .margin({ right: 8, bottom: 8 })
                      .onClick(() => {
                        this.d.diveType = item;
                      })
                  }, (item: string) => item)
                }
                .width("100%")
              }
              .width("100%")
            }

            SectionCard({ title: "深度与时间" }) {
              Column() {
                Row() {
                  Text("最大深度 (m)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.maxDepth), placeholder: "0" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.maxDepth = this.numOf(v);
                      this.recalc();
                    })
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("平均深度 (m)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.avgDepth), placeholder: "0" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.avgDepth = this.numOf(v);
                    })
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("时长 (分钟)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.durationMin), placeholder: "0" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.durationMin = this.numOf(v);
                      this.recalc();
                    })
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("水温 (℃)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.waterTemp), placeholder: "0" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.waterTemp = this.numOf(v);
                    })
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("能见度 (m)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.visibility), placeholder: "0" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.visibility = this.numOf(v);
                    })
                }
                .width("100%")
                .alignItems(VerticalAlign.Center)
              }
              .width("100%")
            }

            SectionCard({ title: "气体" }) {
              Column() {
                Row() {
                  Text("起始压力 (bar)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.startBar), placeholder: "200" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.startBar = this.numOf(v);
                      this.recalc();
                    })
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("结束压力 (bar)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.endBar), placeholder: "50" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.endBar = this.numOf(v);
                      this.recalc();
                    })
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("瓶容积 (L)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.tankSizeL), placeholder: "12" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.tankSizeL = this.numOf(v);
                      this.recalc();
                    })
                }
                .width("100%")
                .margin({ bottom: 12 })
                .alignItems(VerticalAlign.Center)

                Text("气体类型")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                  .width("100%")
                  .margin({ bottom: 6 })
                Flex({ wrap: FlexWrap.Wrap }) {
                  ForEach(GAS_TYPES, (item: string) => {
                    Text(item)
                      .fontSize(12)
                      .fontColor(this.d.gasType === item ? "#FFFFFF" : "#7A8A99")
                      .backgroundColor(this.d.gasType === item ? "#17A2B8" : "#F4F7FA")
                      .borderRadius(14)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .margin({ right: 8, bottom: 8 })
                      .onClick(() => {
                        this.d.gasType = item;
                        if (item === "高氧 EAN32") {
                          this.d.o2Percent = 32;
                        } else if (item === "高氧 EAN36") {
                          this.d.o2Percent = 36;
                        } else {
                          this.d.o2Percent = 21;
                        }
                      })
                  }, (item: string) => item)
                }
                .width("100%")

                if (this.d.gasType !== "空气") {
                  Row() {
                    Text("氧气比例 (%)")
                      .fontSize(13)
                      .fontColor("#7A8A99")
                      .width(100)
                    TextInput({ text: this.numText(this.d.o2Percent), placeholder: "21" })
                      .type(InputType.Number)
                      .fontSize(14)
                      .fontColor("#16232E")
                      .placeholderColor("#7A8A99")
                      .backgroundColor("#F4F7FA")
                      .borderRadius(8)
                      .height(38)
                      .layoutWeight(1)
                      .onChange((v: string) => {
                        this.d.o2Percent = this.numOf(v);
                      })
                  }
                  .width("100%")
                  .margin({ top: 2 })
                  .alignItems(VerticalAlign.Center)
                }
              }
              .width("100%")
            }

            SectionCard({ title: "装备与人员" }) {
              Column() {
                Row() {
                  Text("湿衣 (mm)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.suitMm), placeholder: "0" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.suitMm = this.numOf(v);
                    })
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("配重 (kg)")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.numText(this.d.weightKg), placeholder: "0" })
                    .type(InputType.Number)
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.weightKg = this.numOf(v);
                    })
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("潜伴")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  TextInput({ text: this.d.buddy, placeholder: "潜伴姓名" })
                    .fontSize(14)
                    .fontColor("#16232E")
                    .placeholderColor("#7A8A99")
                    .backgroundColor("#F4F7FA")
                    .borderRadius(8)
                    .height(38)
                    .layoutWeight(1)
                    .onChange((v: string) => {
                      this.d.buddy = v;
                    })
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Row() {
                  Text("评分")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(100)
                  Row() {
                    ForEach(this.stars, (n: number) => {
                      Text(n <= this.d.rating ? "★" : "☆")
                        .fontSize(24)
                        .fontColor(n <= this.d.rating ? "#D98C1F" : "#C8D3DC")
                        .margin({ right: 6 })
                        .onClick(() => {
                          this.d.rating = n;
                        })
                    }, (n: number) => n.toString())
                  }
                  .layoutWeight(1)
                  .alignItems(VerticalAlign.Center)
                }
                .width("100%")
                .margin({ bottom: 10 })
                .alignItems(VerticalAlign.Center)

                Text("备注")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width("100%")
                  .margin({ bottom: 6 })
                TextArea({ text: this.d.notes, placeholder: "本次潜水的心得、看到的海洋生物等" })
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(90)
                  .width("100%")
                  .onChange((v: string) => {
                    this.d.notes = v;
                  })
              }
              .width("100%")
            }

            Column() {
              Text(this.ndlText + " · " + this.stopText)
                .fontSize(13)
                .fontColor("#0E5C8A")
              if (this.sacText !== "") {
                Text(this.sacText)
                  .fontSize(13)
                  .fontColor("#17A2B8")
                  .margin({ top: 4 })
              }
            }
            .width("100%")
            .padding(14)
            .backgroundColor("#FFFFFF")
            .borderRadius(12)
            .alignItems(HorizontalAlign.Start)
            .margin({ bottom: 12 })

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
                    title: "删除记录",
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
                        DiveDao.remove(this.d.id);
                        AppStorage.setOrCreate("dive_refresh", DateUtil.nowTs());
                        router.back();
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

      if (this.showSite) {
        Stack({ alignContent: Alignment.Bottom }) {
          Column()
            .width("100%")
            .height("100%")
            .backgroundColor("rgba(0, 0, 0, 0.45)")
            .onClick(() => {
              this.showSite = false;
            })
          Column() {
            Text("选择潜点")
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor("#16232E")
              .width("100%")
              .margin({ bottom: 10 })
            Scroll() {
              Column() {
                if (this.sites.length === 0) {
                  Text("暂无潜点，请先到潜点库添加")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .margin({ top: 20 })
                } else {
                  ForEach(this.sites, (site: Site) => {
                    Text(site.name + " · " + site.region)
                      .fontSize(14)
                      .fontColor(site.id === this.d.siteId ? "#0E5C8A" : "#16232E")
                      .width("100%")
                      .padding({ top: 12, bottom: 12 })
                      .border({ width: { bottom: 1 }, color: "#E6EDF3" })
                      .onClick(() => {
                        this.d.siteId = site.id;
                        this.d.siteName = site.name;
                        this.siteNameForShow = site.name;
                        this.showSite = false;
                      })
                  }, (site: Site) => site.id.toString())
                }
              }
              .width("100%")
            }
            .layoutWeight(1)
            .width("100%")
            .scrollBar(BarState.Off)
            .align(Alignment.Top)

            Text("取消")
              .fontSize(15)
              .fontColor("#7A8A99")
              .width("100%")
              .textAlign(TextAlign.Center)
              .padding({ top: 12, bottom: 4 })
              .onClick(() => {
                this.showSite = false;
              })
          }
          .width("100%")
          .height("58%")
          .backgroundColor("#FFFFFF")
          .borderRadius({ topLeft: 16, topRight: 16 })
          .padding(16)
        }
        .width("100%")
        .height("100%")
      }
    }
    .width("100%")
    .height("100%")
  }
}
