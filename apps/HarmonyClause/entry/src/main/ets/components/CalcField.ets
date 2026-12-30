@Component
export struct CalcField {
  @Prop label: string = "";
  @Prop value: string = "";
  @Prop unit: string = "";
  @Prop hint: string = "";
  @Prop numeric: boolean = true;
  @Prop onChange: (v: string) => void = () => {};

  build() {
    Column() {
      Row() {
        Text(this.label)
          .fontSize(13)
          .fontColor("#4A5A6A")
          .layoutWeight(1)
        Text(this.unit)
          .fontSize(12)
          .fontColor("#A5B1BD")
      }
      .width("100%")
      TextInput({ text: this.value, placeholder: this.hint })
        .type(this.numeric ? InputType.Number : InputType.Normal)
        .fontSize(15)
        .height(44)
        .backgroundColor("#F7FAFC")
        .borderRadius(8)
        .margin({ top: 6 })
        .onChange((v: string) => {
          this.onChange(v);
        })
    }
    .width("100%")
    .margin({ bottom: 12 })
  }
}
