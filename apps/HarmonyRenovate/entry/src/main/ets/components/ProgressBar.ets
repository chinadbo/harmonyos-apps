@Component
export struct ProgressBar {
  @Prop progress: number = 0
  @Prop barColor: string = '#2E7D6F'
  @Prop height: number = 8

  private clamp(p: number): number {
    if (p < 0) {
      return 0
    }
    if (p > 100) {
      return 100
    }
    return p
  }

  build() {
    Row() {
      Row()
        .width(this.clamp(this.progress).toString() + '%')
        .height(this.height)
        .backgroundColor(this.barColor)
        .borderRadius(this.height / 2)
    }
    .width('100%')
    .height(this.height)
    .backgroundColor('#E6EAE8')
    .borderRadius(this.height / 2)
  }
}
