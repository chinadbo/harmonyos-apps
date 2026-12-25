import router from "@ohos.router";
import { Dive } from '../model/Dive';
import { DiveDao } from '../db/DiveDao';
import { DiveCalc } from '../util/DiveCalc';
import { DateUtil } from '../util/DateUtil';
import { SectionCard } from '../components/SectionCard';
import { EmptyView } from '../components/EmptyView';
import { ProfileChart } from '../components/ProfileChart';

@Entry
@Component
struct DiveDetail {
  @State d: Dive | null = null;
  @State loaded: boolean = false;
  @State gasUsed: number = 0;
  @State sacVal: number = 0;
  @State effLabel: string = "";
  @State ndlText: string = "";
  @State stopText: string = "";
  @State suitText: string = "";

  async aboutToAppear(): Promise<void> {
    let id: number = 0;
    const params = router.getParams() as Record<string, Object>;
    if (params !== undefined && params !== null && params.id !== undefined && params.id !== null) {
      id = Number(params.id);
    }
    if (id > 0) {
      try {
        const found: Dive | null = await DiveDao.queryById(id);
        this.d = found;
        if (this.d !== null) {
          const dive: Dive = this.d;
          this.gasUsed = DiveCalc.gasUsedL(dive.startBar, dive.endBar, dive.tankSizeL);
          this.sacVal = DiveCalc.sac(dive.startBar, dive.endBar, dive.tankSizeL,
            dive.maxDepth, dive.durationMin);
          this.effLabel = DiveCalc.gasEfficiency(this.sacVal);
          this.ndlText = DiveCalc.ndlStatus(dive.maxDepth, dive.durationMin);
          this.stopText = DiveCalc.safetyStop(dive.maxDepth);
          this.suitText = DiveCalc.suitFor(dive.waterTemp);
        }
      } catch (e) {
        console.error('DiveDetail.load failed', e);
      }
    }
    this.loaded = true;
  }

  private starsText(): string {
    if (this.d === null || this.d.rating <= 0) {
      return "未评分";
    }
    let s: string = "";
    for (let i = 0; i < 5; i++) {
      s += i < this.d.rating ? "★" : "☆";
    }
    return s;
  }

  @Builder
  kv(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor("#7A8A99")
        .margin({ right: 12 })
      Text(value)
        .fontSize(13)
        .fontColor("#16232E")
        .layoutWeight(1)
        .textAlign(TextAlign.End)
    }
    .width("100%")
    .padding({ top: 5, bottom: 5 })
    .alignItems(VerticalAlign.Top)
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
        Text("潜水详情")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .margin({ left: 12 })
        Blank()
        if (this.d !== null) {
          Text("编辑")
            .fontSize(15)
            .fontColor("#0E5C8A")
            .onClick(() => {
              router.pushUrl({ url: "pages/DiveEdit", params: { id: this.d!.id } });
            })
        }
      }
      .width("100%")
      .height(52)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)
      .backgroundColor("#FFFFFF")

      if (this.d === null) {
        Column() {
          EmptyView({ icon: "🤿", text: "记录不存在", hint: "" })
        }
        .width("100%")
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            SectionCard({ title: "剖面" }) {
              ProfileChart({
                maxDepth: this.d!.maxDepth,
                durationMin: this.d!.durationMin,
                safetyStop: this.d!.maxDepth >= 12
              })
            }

            SectionCard({ title: "本潜" }) {
              Column() {
                this.kv("日期", this.d!.diveDate)
                this.kv("潜点", this.d!.siteName !== "" ? this.d!.siteName : "未关联")
                this.kv("入水方式", this.d!.entryType)
                this.kv("潜水类型", this.d!.diveType)
                this.kv("最大深度", this.d!.maxDepth + " m")
                this.kv("平均深度", this.d!.avgDepth + " m")
                this.kv("时长", this.d!.durationMin + " 分钟")
                this.kv("水温", this.d!.waterTemp + " ℃")
                this.kv("能见度", this.d!.visibility + " m")
              }
              .width("100%")
            }

            SectionCard({ title: "气体" }) {
              Column() {
                this.kv("起始压力", this.d!.startBar + " bar")
                this.kv("结束压力", this.d!.endBar + " bar")
                this.kv("瓶容积", this.d!.tankSizeL + " L")
                this.kv("气体类型", this.d!.gasType)
                this.kv("用气量", this.gasUsed + " L")
                this.kv("SAC", this.sacVal + " L/min · " + this.effLabel)
              }
              .width("100%")
            }

            SectionCard({ title: "安全" }) {
              Text(this.ndlText + " · " + this.stopText + " · 建议 " + this.suitText)
                .fontSize(13)
                .fontColor("#16232E")
                .width("100%")
            }

            SectionCard({ title: "装备与人员" }) {
              Column() {
                this.kv("湿衣", this.d!.suitMm + " mm")
                this.kv("配重", this.d!.weightKg + " kg")
                this.kv("潜伴", this.d!.buddy !== "" ? this.d!.buddy : "—")
                this.kv("评分", this.starsText())
              }
              .width("100%")
            }

            if (this.d!.notes !== "") {
              SectionCard({ title: "备注" }) {
                Text(this.d!.notes)
                  .fontSize(13)
                  .fontColor("#16232E")
                  .width("100%")
              }
            }

            Button("删除本次记录")
              .fontSize(15)
              .fontColor("#E5484D")
              .backgroundColor("#FFFFFF")
              .borderRadius(12)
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
                      DiveDao.remove(this.d!.id);
                      AppStorage.setOrCreate("dive_refresh", DateUtil.nowTs());
                      router.back();
                    }
                  }
                });
              })
          }
          .width("100%")
          .padding(16)
        }
        .layoutWeight(1)
        .width("100%")
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
  }
}
