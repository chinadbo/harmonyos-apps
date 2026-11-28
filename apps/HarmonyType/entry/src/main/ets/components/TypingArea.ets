@Component
export struct TypingArea {
  @Prop text: string = '';
  @Prop states: number[] = [];
  @Prop pinyin: string[] = [];
  @Prop typedIndex: number = 0;
  @Prop showPinyin: boolean = false;
  @Prop fontSize: number = 26;

  private chars(): string[] {
    return this.text.split('');
  }

  private stateOf(index: number): number {
    if (index < this.states.length) {
      return this.states[index];
    }
    return 0;
  }

  private pinyinOf(index: number): string {
    if (index < this.pinyin.length) {
      return this.pinyin[index];
    }
    return '';
  }

  private charColor(index: number): string {
    const state: number = this.stateOf(index);
    if (state === 1) {
      return '#16A34A';
    }
    if (state === 2) {
      return '#DC2626';
    }
    if (index === this.typedIndex) {
      return '#0F172A';
    }
    return '#475569';
  }

  private charBg(index: number): string {
    return this.stateOf(index) === 2 ? '#FEE2E2' : '#00000000';
  }

  build() {
    Column() {
      Flex({ wrap: FlexWrap.Wrap, alignItems: ItemAlign.End }) {
        ForEach(this.chars(), (ch: string, index: number) => {
          Column() {
            if (this.showPinyin) {
              Text(this.pinyinOf(index))
                .fontSize(11)
                .fontColor('#94A3B8')
                .maxLines(1)
            }
            Text(ch === ' ' ? '·' : ch)
              .fontSize(this.fontSize)
              .fontWeight(index === this.typedIndex ? FontWeight.Bold : FontWeight.Normal)
              .fontColor(ch === ' ' && this.stateOf(index) === 0 ? '#94A3B8' : this.charColor(index))
              .backgroundColor(this.charBg(index))
              .borderRadius(3)
              .borderWidth({ bottom: index === this.typedIndex ? 3 : 0 })
              .borderColor('#6366F1')
              .padding({ left: 1, right: 1 })
          }
          .margin({ right: ch === ' ' ? 8 : 2, bottom: 6 })
          .alignItems(HorizontalAlign.Center)
        }, (ch: string, index: number) => `ch-${index}`)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
  }
}
