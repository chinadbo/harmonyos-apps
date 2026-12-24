import { PROJECT_STATUS, Project } from "../model/Project";
import { ProjectDao } from "../db/ProjectDao";
import { YarnDao, MaterialStat } from "../db/YarnDao";
import { CounterDao } from "../db/CounterDao";
import { monthKey, lastNMonths } from "../util/DateUtil";
import { SectionCard } from "../components/SectionCard";
import { StatRing } from "../components/StatRing";
import { StatBar } from "../components/StatBar";

const STEP_OPTIONS: number[] = [1, 2, 5, 10];
const STATUS_COLORS: string[] = ["#7A828C", "#2E9E6B", "#7A4E2D", "#D98C1F"];

function fmtStatNum(v: number): string {
  return (Math.round(v * 10) / 10).toString();
}

@Component
export struct StatsView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link refreshTick: number;
  @State projectCount: number = 0;
  @State doneCount: number = 0;
  @State totalG: number = 0;
  @State totalRows: number = 0;
  @State statusLabels: string[] = [];
  @State statusValues: number[] = [];
  @State monthLabels: string[] = [];
  @State monthValues: number[] = [];
  @State materialLabels: string[] = [];
  @State materialValues: number[] = [];
  @StorageLink("knit_step") step: number = 1;
  @StorageLink("knit_vibrate") vibrate: boolean = true;

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    this.projectCount = await ProjectDao.countAll();
    this.doneCount = await ProjectDao.countByStatus("已完成");
    this.totalG = await YarnDao.totalWeight();
    this.totalRows = await CounterDao.totalRowsAll();

    const all: Project[] = await ProjectDao.queryAll();

    const stLabels: string[] = [];
    const stValues: number[] = [];
    for (let i = 0; i < PROJECT_STATUS.length; i++) {
      let count: number = 0;
      for (let j = 0; j < all.length; j++) {
        if (all[j].status === PROJECT_STATUS[i]) {
          count++;
        }
      }
      stLabels.push(PROJECT_STATUS[i]);
      stValues.push(count);
    }
    this.statusLabels = stLabels;
    this.statusValues = stValues;

    const months: string[] = lastNMonths(6);
    const mValues: number[] = [];
    for (let i = 0; i < months.length; i++) {
      let count: number = 0;
      for (let j = 0; j < all.length; j++) {
        if (monthKey(all[j].createdAt) === months[i]) {
          count++;
        }
      }
      mValues.push(count);
    }
    this.monthLabels = months;
    this.monthValues = mValues;

    const stats: MaterialStat[] = await YarnDao.materialStats();
    const matLabels: string[] = [];
    const matValues: number[] = [];
    for (let i = 0; i < stats.length; i++) {
      matLabels.push(stats[i].material);
      matValues.push(stats[i].count);
    }
    this.materialLabels = matLabels;
    this.materialValues = matValues;
  }

  build() {
    Column() {
      Text("统计")
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1B1F24')
        .width('100%')
        .margin({ bottom: 12 })

      Scroll() {
        Column() {
          Row() {
            Column() {
              Text(this.projectCount.toString())
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1B1F24')
              Text("总项目")
                .fontSize(11)
                .fontColor('#7A828C')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)

            Column() {
              Text(this.doneCount.toString())
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2E9E6B')
              Text("已完成")
                .fontSize(11)
                .fontColor('#7A828C')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)

            Column() {
              Text(fmtStatNum(this.totalG) + "g")
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#7A4E2D')
              Text("线材克重")
                .fontSize(11)
                .fontColor('#7A828C')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .padding(14)
          .margin({ bottom: 12 })

          SectionCard({ title: "状态分布" }) {
            StatRing({
              items: this.statusLabels,
              values: this.statusValues,
              colors: STATUS_COLORS
            })
          }

          SectionCard({ title: "近 6 月新增项目" }) {
            StatBar({
              labels: this.monthLabels,
              values: this.monthValues
            })
          }

          SectionCard({ title: "线材材质分布" }) {
            StatRing({
              items: this.materialLabels,
              values: this.materialValues
            })
          }

          Text("累计计数 " + this.totalRows + " 行")
            .fontSize(14)
            .fontColor('#1B1F24')
            .width('100%')
            .margin({ bottom: 12 })

          SectionCard({ title: "设置" }) {
            Column() {
              Text("默认步长")
                .fontSize(13)
                .fontColor('#7A828C')
                .width('100%')
              Row() {
                ForEach(STEP_OPTIONS, (item: number) => {
                  Text(item.toString())
                    .fontSize(13)
                    .fontColor(this.step === item ? '#FFFFFF' : '#7A828C')
                    .backgroundColor(this.step === item ? '#7A4E2D' : '#F7F4EF')
                    .borderRadius(14)
                    .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                    .margin({ right: 8 })
                    .onClick(() => {
                      this.step = item;
                    })
                }, (item: number) => item.toString())
              }
              .width('100%')
              .margin({ top: 8 })

              Row() {
                Text("触感反馈")
                  .fontSize(14)
                  .fontColor('#1B1F24')
                  .layoutWeight(1)
                Toggle({ type: ToggleType.Switch, isOn: this.vibrate })
                  .onChange((isOn: boolean) => {
                    this.vibrate = isOn;
                  })
              }
              .width('100%')
              .margin({ top: 12 })
            }
            .width('100%')
          }

          Text("数据仅存本机")
            .fontSize(11)
            .fontColor('#7A828C')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 4, bottom: 16 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F4EF')
    .padding({ left: 16, right: 16, top: 12 })
  }
}
