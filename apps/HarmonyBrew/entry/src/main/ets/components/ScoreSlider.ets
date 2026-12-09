@Component
export struct ScoreSlider {
  label: string = '';
  @Link value: number;

  build() {
    Column({ space: 6 }) {
      Row() {
        Text(this.label)
          .fontSize(15)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
        Text(this.value.toFixed(0) + ' / 10')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.brand_primary'))
      }
      .width('100%')

      Slider({
        value: this.value,
        min: 0,
        max: 10,
        step: 1,
        style: SliderStyle.OutSet
      })
        .width('100%')
        .selectedColor($r('app.color.accent'))
        .trackColor($r('app.color.divider'))
        .blockColor($r('app.color.brand_primary'))
        .onChange((value: number) => {
          this.value = Math.round(value);
        })
    }
    .width('100%')
  }
}
