@Component
export struct MemberAvatar {
  @Prop name: string = '';
  @Prop colorHex: string = '#4DB6AC';
  @Prop size: number = 36;
  @Prop highlighted: boolean = false;

  private initial(): string {
    if (this.name.length > 0) {
      return this.name.substring(0, 1).toUpperCase();
    }
    return '?';
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Text(this.initial())
        .fontSize(this.size * 0.44)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
    }
    .width(this.size)
    .height(this.size)
    .backgroundColor(this.colorHex)
    .borderRadius(this.size / 2)
    .border({ width: this.highlighted ? 2 : 0, color: '#1F2A2E' })
  }
}
