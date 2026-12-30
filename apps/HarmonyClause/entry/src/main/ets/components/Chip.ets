@Component
export struct Chip {
  @Prop text: string = "";
  @Prop selected: boolean = false;
  @Prop tone: string = "#0E5C8A";
  @Prop onTap: (t: string) => void = () => {};

  build() {
    Text(this.text)
      .fontSize(12)
      .fontColor(this.selected ? "#FFFFFF" : "#7A8A99")
      .backgroundColor(this.selected ? this.tone : "#F4F7FA")
      .borderRadius(14)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .onClick(() => {
        this.onTap(this.text);
      })
  }
}
