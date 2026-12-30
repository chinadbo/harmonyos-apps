import router from "@ohos.router";

@Component
export struct ToolsView {
  @Prop active: number = 0;
  @Prop @Watch("onRefresh") refreshTick: number = 0;

  onRefresh(propName: string): void {
  }

  private open(url: string): void {
    router.pushUrl({ url: url }).catch(() => {
    });
  }

  build() {
    Column() {
      Column() {
        Text("📖")
          .fontSize(24)
        Column() {
          Text("法条速查")
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor("#16232E")
          Text("12 条常用劳动法要点")
            .fontSize(12)
            .fontColor("#7A8A99")
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })
        Text("›")
          .fontSize(20)
          .fontColor("#A5B1BD")
      }
      .width("100%")
      .padding(16)
      .backgroundColor("#FFFFFF")
      .borderRadius(12)
      .margin({ bottom: 12 })
      .onClick(() => {
        this.open("pages/LawsPage");
      })

      Column() {
        Text("🧮")
          .fontSize(24)
        Column() {
          Text("计算历史")
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor("#16232E")
          Text("最近 50 次计算记录")
            .fontSize(12)
            .fontColor("#7A8A99")
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })
        Text("›")
          .fontSize(20)
          .fontColor("#A5B1BD")
      }
      .width("100%")
      .padding(16)
      .backgroundColor("#FFFFFF")
      .borderRadius(12)
      .margin({ bottom: 12 })
      .onClick(() => {
        this.open("pages/HistoryPage");
      })

      Column() {
        Text("免责声明")
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .width("100%")
        Text("本应用提供的是通用口径计算与整理工具，结果可能因地区政策与个案差异不同，不构成法律意见。正式主张前建议咨询当地人社部门或执业律师。")
          .fontSize(12)
          .fontColor("#7A8A99")
          .lineHeight(18)
          .width("100%")
          .margin({ top: 8 })
      }
      .width("100%")
      .padding(16)
      .backgroundColor("#FFFFFF")
      .borderRadius(12)

      Column() {
        Text("版本 1.0.0 · 数据全部保存在本机")
          .fontSize(11)
          .fontColor("#A5B1BD")
      }
      .width("100%")
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
      .alignItems(HorizontalAlign.Center)
      .padding({ bottom: 12 })
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
    .padding(16)
  }
}
