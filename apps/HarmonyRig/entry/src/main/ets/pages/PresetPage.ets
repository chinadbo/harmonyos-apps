import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Preset, PresetPart, PRESETS } from "../data/Presets";
import { RigService } from "../service/RigService";
import { PriceUtil } from "../util/PriceUtil";
import { DateUtil } from "../util/DateUtil";

@Entry
@Component
struct PresetPage {
  @State presets: Preset[] = [];
  @State busy: boolean = false;

  aboutToAppear(): void {
    this.presets = PRESETS;
  }

  private presetTotal(ps: Preset): number {
    let sum: number = 0;
    for (let i: number = 0; i < ps.parts.length; i++) {
      const pp: PresetPart = ps.parts[i];
      sum += pp.price * pp.qty;
    }
    return Math.round(sum * 100) / 100;
  }

  private usePreset(ps: Preset): void {
    if (this.busy) {
      return;
    }
    this.busy = true;
    this.doUse(ps);
  }

  private async doUse(ps: Preset): Promise<void> {
    try {
      await RigService.createFromPreset(ps);
      AppStorage.setOrCreate("rig_refresh", DateUtil.nowTs());
      promptAction.showToast({ message: "已创建 " + ps.name });
      router.back();
    } catch (e) {
      console.error("PresetPage doUse failed: " + JSON.stringify(e));
    } finally {
      this.busy = false;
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
        Text("配置模板")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .margin({ left: 12 })
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      Scroll() {
        Column() {
          Text("选择一套模板，将新建配置单并填入全部部件，可再逐项调整")
            .fontSize(12)
            .fontColor("#7A8A99")
            .margin({ bottom: 12 })

          ForEach(this.presets, (ps: Preset) => {
            Column() {
              Row() {
                Text(ps.name)
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor("#16232E")
                  .layoutWeight(1)
                Text(ps.purpose)
                  .fontSize(11)
                  .fontColor("#FFFFFF")
                  .backgroundColor("#17A2B8")
                  .borderRadius(8)
                  .padding(4)
              }
              .width("100%")
              .alignItems(VerticalAlign.Center)

              Text("预算 " + PriceUtil.fmtYuan(ps.budget) + " · 部件 " + ps.parts.length + " 件 · 合计 " +
              PriceUtil.fmtYuan(this.presetTotal(ps)))
                .fontSize(12)
                .fontColor("#0E5C8A")
                .margin({ top: 6 })

              ForEach(ps.parts, (pp: PresetPart) => {
                Text("· " + pp.category + " " + pp.name + " " + PriceUtil.fmtYuan(pp.price))
                  .fontSize(11)
                  .fontColor("#7A8A99")
                  .margin({ top: 3 })
              }, (pp: PresetPart) => pp.category + pp.name + pp.price)

              Button("使用此模板")
                .width("100%")
                .fontSize(13)
                .height(34)
                .backgroundColor("#0E5C8A")
                .fontColor("#FFFFFF")
                .margin({ top: 10 })
                .onClick(() => {
                  this.usePreset(ps);
                })
            }
            .width("100%")
            .backgroundColor("#FFFFFF")
            .borderRadius(12)
            .padding(14)
            .margin({ bottom: 12 })
            .alignItems(HorizontalAlign.Start)
          }, (ps: Preset) => ps.name)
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
