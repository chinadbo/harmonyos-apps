import { PriceUtil } from "../util/PriceUtil";
import { RULES, RuleDoc } from "../data/Rules";
import { SectionCard } from "../components/SectionCard";

@Component
export struct CalcView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link @Watch("onTickChange") refreshTick: number;
  @State cpuTdp: number = 0;
  @State gpuTdp: number = 0;
  @State otherCount: number = 0;
  @State totalTdp: number = 0;
  @State psu: number = 0;

  aboutToAppear(): void {
    this.recalc();
  }

  onActiveChange(propName: string): void {
    this.recalc();
  }

  onTickChange(propName: string): void {
    this.recalc();
  }

  private numOf(v: string): number {
    const n = Number(v);
    return isNaN(n) ? 0 : n;
  }

  recalc(): void {
    this.totalTdp = Math.round((this.cpuTdp + this.gpuTdp + this.otherCount * 8) * 10) / 10;
    this.psu = PriceUtil.recommendPsu(this.totalTdp);
  }

  build() {
    Column() {
      Row() {
        Text("电源计算器")
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
      }
      .width("100%")
      .margin({ bottom: 12 })

      Scroll() {
        Column() {
          SectionCard({ title: "输入" }) {
            Column() {
              Text("CPU 功耗 (W)")
                .fontSize(12)
                .fontColor("#7A8A99")
              TextInput({ placeholder: "如 65" })
                .type(InputType.Number)
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4, bottom: 10 })
                .onChange((v: string) => {
                  this.cpuTdp = this.numOf(v);
                  this.recalc();
                })

              Text("显卡功耗 (W)")
                .fontSize(12)
                .fontColor("#7A8A99")
              TextInput({ placeholder: "如 200" })
                .type(InputType.Number)
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4, bottom: 10 })
                .onChange((v: string) => {
                  this.gpuTdp = this.numOf(v);
                  this.recalc();
                })

              Text("其他部件数（每个按 8W 估算）")
                .fontSize(12)
                .fontColor("#7A8A99")
              TextInput({ placeholder: "如 5" })
                .type(InputType.Number)
                .width("100%")
                .height(40)
                .backgroundColor("#F4F7FA")
                .borderRadius(10)
                .margin({ top: 4 })
                .onChange((v: string) => {
                  this.otherCount = Math.round(this.numOf(v));
                  this.recalc();
                })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }

          SectionCard({ title: "结果" }) {
            Column() {
              Text("整机估算功耗 " + this.totalTdp + " W")
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor("#0E5C8A")
              Text("推荐电源 " + this.psu + " W")
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor("#2E9E6B")
                .margin({ top: 8 })
              Text("建议：整机功耗 × 1.5 向上取 50 的整数倍，最低 300W")
                .fontSize(11)
                .fontColor("#7A8A99")
                .margin({ top: 8 })
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }

          SectionCard({ title: "兼容性规则" }) {
            Column() {
              ForEach(RULES, (r: RuleDoc) => {
                Column() {
                  Row() {
                    Text("●")
                      .fontSize(10)
                      .fontColor("#17A2B8")
                    Text(r.title)
                      .fontSize(14)
                      .fontWeight(FontWeight.Bold)
                      .fontColor("#16232E")
                      .margin({ left: 6 })
                  }
                  .width("100%")
                  .alignItems(VerticalAlign.Center)
                  Text(r.detail)
                    .fontSize(12)
                    .fontColor("#7A8A99")
                    .margin({ top: 2 })
                }
                .width("100%")
                .alignItems(HorizontalAlign.Start)
                .margin({ bottom: 10 })
              }, (r: RuleDoc) => r.title + r.detail)
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }

          Text("规则在配置单详情页自动逐条体检")
            .fontSize(11)
            .fontColor("#7A8A99")
        }
        .width("100%")
        .padding({ left: 16, right: 16, top: 4, bottom: 24 })
        .alignItems(HorizontalAlign.Center)
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
    .padding({ left: 16, right: 16, top: 16 })
    .alignItems(HorizontalAlign.Start)
  }
}
