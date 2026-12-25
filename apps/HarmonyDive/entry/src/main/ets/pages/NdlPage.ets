import router from "@ohos.router";
import { NDL_TABLE, NdlRow } from '../data/NdlTable';
import { DiveCalc } from '../util/DiveCalc';
import { SectionCard } from '../components/SectionCard';

@Entry
@Component
struct NdlPage {
  @State depthInput: string = "";
  @State timeInput: string = "";
  @State result: string = "";
  @State depth: number = 18;
  @State minutes: number = 45;

  private recalc(): void {
    this.result = DiveCalc.ndlStatus(this.depth, this.minutes);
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
        Text("免减压极限")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .margin({ left: 12 })
      }
      .width("100%")
      .height(52)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)
      .backgroundColor("#FFFFFF")

      Scroll() {
        Column() {
          SectionCard({ title: "快速判定" }) {
            Column() {
              Row() {
                Text("深度 (m)")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(100)
                TextInput({ text: this.depthInput, placeholder: "18" })
                  .type(InputType.Number)
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.depthInput = v;
                    const n: number = Number(v);
                    this.depth = v.trim() === "" || isNaN(n) ? 0 : n;
                    this.recalc();
                  })
              }
              .width("100%")
              .margin({ bottom: 10 })
              .alignItems(VerticalAlign.Center)

              Row() {
                Text("计划时长 (分钟)")
                  .fontSize(13)
                  .fontColor("#7A8A99")
                  .width(100)
                TextInput({ text: this.timeInput, placeholder: "45" })
                  .type(InputType.Number)
                  .fontSize(14)
                  .fontColor("#16232E")
                  .placeholderColor("#7A8A99")
                  .backgroundColor("#F4F7FA")
                  .borderRadius(8)
                  .height(38)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    this.timeInput = v;
                    const n: number = Number(v);
                    this.minutes = v.trim() === "" || isNaN(n) ? 0 : n;
                    this.recalc();
                  })
              }
              .width("100%")
              .margin({ bottom: 12 })
              .alignItems(VerticalAlign.Center)

              Text("NDL：" + DiveCalc.ndlFor(this.depth) + " 分钟")
                .fontSize(14)
                .fontColor("#16232E")
                .width("100%")
                .margin({ bottom: 6 })
              Text("判定：" + DiveCalc.ndlStatus(this.depth, this.minutes))
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor("#0E5C8A")
                .width("100%")
                .margin({ bottom: 6 })
              Text(DiveCalc.safetyStop(this.depth))
                .fontSize(13)
                .fontColor("#17A2B8")
                .width("100%")
            }
            .width("100%")
          }

          SectionCard({ title: "NDL 参考表" }) {
            Column() {
              Row() {
                Text("深度")
                  .fontSize(12)
                  .fontColor("#7A8A99")
                Blank()
                Text("免减压极限")
                  .fontSize(12)
                  .fontColor("#7A8A99")
              }
              .width("100%")
              .padding({ top: 4, bottom: 8 })
              .border({ width: { bottom: 1 }, color: "#E6EDF3" })

              ForEach(NDL_TABLE, (row: NdlRow) => {
                Row() {
                  Text(row.depth + " m")
                    .fontSize(13)
                    .fontColor("#16232E")
                  Blank()
                  Text(row.minutes + " 分钟")
                    .fontSize(13)
                    .fontWeight(FontWeight.Bold)
                    .fontColor("#16232E")
                }
                .width("100%")
                .padding({ top: 8, bottom: 8 })
                .border({ width: { bottom: 1 }, color: "#E6EDF3" })
              }, (row: NdlRow) => row.depth.toString())
            }
            .width("100%")
          }

          Text("⚠️ 参考值仅用于估算，实际以潜水电脑与培训为准")
            .fontSize(11)
            .fontColor("#D98C1F")
            .width("100%")
            .margin({ top: 2, bottom: 12 })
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
