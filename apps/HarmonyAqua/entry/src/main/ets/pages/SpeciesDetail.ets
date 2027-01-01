import router from "@ohos.router";
import { SpeciesItem, SpeciesRepo } from '../data/Species';
import { Options } from '../data/Options';
import { NumUtil } from '../util/NumUtil';
import { SectionCard } from '../components/SectionCard';
import { EmptyView } from '../components/EmptyView';

interface KeyValue {
  label: string;
  value: string;
}

@Entry
@Component
export struct SpeciesDetail {
  @State speciesId: string = "";
  @State item: SpeciesItem | null = null;
  @State loaded: boolean = false;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    if (params !== null && params !== undefined) {
      const raw = params["id"];
      if (raw !== undefined && raw !== null) {
        this.speciesId = raw.toString();
      }
    }
    if (this.speciesId !== "") {
      this.item = SpeciesRepo.byId(this.speciesId);
    }
    this.loaded = true;
  }

  private headerColor(): string {
    if (this.item === null) {
      return "#17A2B8";
    }
    if (this.item.waterType === "海水") {
      return "#0B6E8A";
    }
    if (this.item.waterType === "汽水") {
      return "#2E9E6B";
    }
    return "#17A2B8";
  }

  private nameText(): string {
    return this.item !== null ? this.item.name : "";
  }

  private latinText(): string {
    return this.item !== null ? this.item.latin : "";
  }

  private groupText(): string {
    return this.item !== null ? this.item.group : "";
  }

  private waterTypeText(): string {
    return this.item !== null ? this.item.waterType : "";
  }

  private avatarText(): string {
    const n = this.nameText();
    return n.length > 2 ? n.substring(0, 2) : n;
  }

  private basicItems(): KeyValue[] {
    const items: KeyValue[] = [];
    const s = this.item;
    if (s === null) {
      return items;
    }
    items.push({ label: "水质类型", value: s.waterType });
    items.push({ label: "成体体长", value: NumUtil.fmt(s.adultCm, 1) + " cm" });
    items.push({ label: "建议最小缸容", value: s.minTankL + " L" });
    items.push({
      label: "温度区间",
      value: NumUtil.fmt(s.tempMin, 1) + "–" + NumUtil.fmt(s.tempMax, 1) + " ℃"
    });
    items.push({
      label: "pH 区间",
      value: NumUtil.fmt(s.phMin, 1) + "–" + NumUtil.fmt(s.phMax, 1)
    });
    items.push({
      label: "GH 区间",
      value: NumUtil.fmt(s.ghMin, 1) + "–" + NumUtil.fmt(s.ghMax, 1) + " dGH"
    });
    items.push({ label: "攻击性", value: Options.temperText(s.temper) });
    items.push({ label: "饲养难度", value: Options.difficultyText(s.difficulty) });
    return items;
  }

  private tempRangeText(): string {
    if (this.item === null) {
      return "";
    }
    return NumUtil.fmt(this.item.tempMin, 1) + "–" + NumUtil.fmt(this.item.tempMax, 1) + " ℃";
  }

  private phRangeText(): string {
    if (this.item === null) {
      return "";
    }
    return NumUtil.fmt(this.item.phMin, 1) + "–" + NumUtil.fmt(this.item.phMax, 1);
  }

  private ghRangeText(): string {
    if (this.item === null) {
      return "";
    }
    return NumUtil.fmt(this.item.ghMin, 1) + "–" + NumUtil.fmt(this.item.ghMax, 1) + " dGH";
  }

  private tipText(): string {
    return this.item !== null ? this.item.tip : "";
  }

  private descText(): string {
    return this.item !== null ? this.item.desc : "";
  }

  @Builder
  navBar() {
    Row() {
      Text("← 返回")
        .fontSize(14)
        .fontColor("#0B6E8A")
        .width(64)
        .padding({ top: 6, bottom: 6 })
        .onClick(() => {
          router.back();
        })
      Text("物种详情")
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor("#12222B")
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Text("")
        .width(64)
    }
    .width("100%")
    .alignItems(VerticalAlign.Center)
    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    .backgroundColor("#FFFFFF")
  }

  build() {
    Column() {
      this.navBar()

      Scroll() {
        Column() {
          if (this.loaded && this.item === null) {
            EmptyView({ icon: "🐟", text: "未找到该物种", hint: "可能已从图鉴中移除" })
          } else if (this.item !== null) {
            Column() {
              Row() {
                Text(this.avatarText())
                  .width(52)
                  .height(52)
                  .borderRadius(26)
                  .backgroundColor("#33FFFFFF")
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor("#FFFFFF")
                  .textAlign(TextAlign.Center)
                Column() {
                  Text(this.nameText())
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor("#FFFFFF")
                    .width("100%")
                  Text(this.latinText())
                    .fontSize(12)
                    .fontStyle(FontStyle.Italic)
                    .fontColor("#E6FFFFFF")
                    .width("100%")
                    .margin({ top: 2 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 12 })
              }
              .width("100%")
              .alignItems(VerticalAlign.Center)

              Text(this.groupText() + " · " + this.waterTypeText())
                .fontSize(11)
                .fontColor("#FFFFFF")
                .backgroundColor("#33FFFFFF")
                .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                .borderRadius(10)
                .margin({ top: 12 })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
            .backgroundColor(this.headerColor())
            .borderRadius(12)
            .padding(16)
            .margin({ bottom: 12 })

            SectionCard({ title: "基本参数" }) {
              Column() {
                ForEach(this.basicItems(), (kv: KeyValue, idx: number) => {
                  Row() {
                    Text(kv.label)
                      .fontSize(13)
                      .fontColor("#7A8A99")
                      .width(100)
                    Text(kv.value)
                      .fontSize(13)
                      .fontColor("#12222B")
                      .layoutWeight(1)
                  }
                  .width("100%")
                  .alignItems(VerticalAlign.Center)
                  .padding({ top: 5, bottom: 5 })
                }, (kv: KeyValue, idx: number) => idx + "_" + kv.label + "_" + kv.value)
              }
              .width("100%")
            }
            .margin({ bottom: 12 })

            SectionCard({ title: "混养提示" }) {
              Column() {
                Text(this.tipText())
                  .fontSize(13)
                  .fontColor("#12222B")
                  .width("100%")
                  .lineHeight(20)
              }
              .width("100%")
            }
            .margin({ bottom: 12 })

            SectionCard({ title: "简介" }) {
              Column() {
                Text(this.descText())
                  .fontSize(13)
                  .fontColor("#12222B")
                  .width("100%")
                  .lineHeight(20)
              }
              .width("100%")
            }
            .margin({ bottom: 12 })

            SectionCard({ title: "推荐参数" }) {
              Column() {
                Row() {
                  Text("温度")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(60)
                  Text(this.tempRangeText())
                    .fontSize(13)
                    .fontColor("#12222B")
                    .layoutWeight(1)
                }
                .width("100%")
                .alignItems(VerticalAlign.Center)
                .padding({ top: 5, bottom: 5 })

                Row() {
                  Text("pH")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(60)
                  Text(this.phRangeText())
                    .fontSize(13)
                    .fontColor("#12222B")
                    .layoutWeight(1)
                }
                .width("100%")
                .alignItems(VerticalAlign.Center)
                .padding({ top: 5, bottom: 5 })

                Row() {
                  Text("GH")
                    .fontSize(13)
                    .fontColor("#7A8A99")
                    .width(60)
                  Text(this.ghRangeText())
                    .fontSize(13)
                    .fontColor("#12222B")
                    .layoutWeight(1)
                }
                .width("100%")
                .alignItems(VerticalAlign.Center)
                .padding({ top: 5, bottom: 5 })
              }
              .width("100%")
            }
            .margin({ bottom: 12 })

            Button("加入混养检查")
              .width("100%")
              .height(44)
              .fontSize(15)
              .fontColor("#FFFFFF")
              .backgroundColor("#0B6E8A")
              .borderRadius(12)
              .onClick(() => {
                router.pushUrl({ url: "pages/CompatPage", params: { preselect: this.speciesId } });
              })
          }
        }
        .width("100%")
        .padding({ left: 14, right: 14, top: 14, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
      }
      .width("100%")
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F2F7F9")
  }
}
