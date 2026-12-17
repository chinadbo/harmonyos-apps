@Component
export struct ProgressBar {
  @Prop progress: number = 0;
  @Prop barColor: string = '#3B6FB6';
  @Prop height: number = 8;

  private safeProgress(): number {
    if (this.progress < 0) {
      return 0;
    }
    if (this.progress > 100) {
      return 100;
    }
    return this.progress;
  }

  build() {
    Row() {
      Row()
        .width(this.safeProgress() + '%')
        .height(this.height)
        .backgroundColor(this.barColor)
        .borderRadius(this.height / 2)
    }
    .width('100%')
    .height(this.height)
    .backgroundColor('#ECEFF3')
    .borderRadius(this.height / 2)
  }
}
