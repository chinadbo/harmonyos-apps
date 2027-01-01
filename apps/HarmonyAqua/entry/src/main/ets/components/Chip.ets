@Component
export struct Chip {
  @Prop label: string = "";
  @Prop selected: boolean = false;
  @Prop accent: string = "#0B6E8A";
  @Prop onTap: () => void = () => {};

  build() {
    Text(this.label)
      .fontSize(12)
      .fontColor(this.selected ? this.accent : "#7A8A99")
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .borderRadius(16)
      .backgroundColor(this.selected ? "#1A0B6E8A" : "#FFFFFF")
      .border({ width: 1, color: this.selected ? this.accent : "#E3EDF1" })
      .onClick(() => {
        this.onTap();
      })
  }
}
