/**
 * TeleprompterView —— 提词器核心视图
 *
 * 句子列表 + 当前句高亮 + 程序化滚动。
 * 滚动定位不依赖 measure API：每个句子行按“字号 × 估算行数”给定固定高度，
 * 目标句 yOffset = 顶部内边距 + 前面所有行高度之和 - 视口高度 × 0.32，
 * 再交给 Scroller.scrollTo({ xOffset, yOffset, animation }) 平滑滚动。
 */
const TOP_PAD: number = 16;
const ROW_PAD_V: number = 10;
const ROW_PAD_H: number = 12;
const COL_PAD_H: number = 12;
const LINE_HEIGHT_RATIO: number = 1.55;
const FOCUS_TOP_RATIO: number = 0.32;

@Component
export struct TeleprompterView {
  @Prop @Watch('onContentChanged') sentences: string[] = [];
  @Prop @Watch('onIndexChanged') currentIndex: number = 0;
  @Prop @Watch('onStyleChanged') fontSize: number = 30;

  @State viewWidth: number = 360;
  @State viewHeight: number = 600;

  private scroller: Scroller = new Scroller();
  private lastSentenceCount: number = -1;

  onTapSentence: (index: number) => void = () => {};

  build() {
    Stack() {
      if (this.sentences.length === 0) {
        Column() {
          Text('暂无提词内容')
            .fontSize(15)
            .fontColor($r('app.color.text_tertiary'))
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll(this.scroller) {
          Column() {
            ForEach(this.sentences, (sentence: string, index: number) => {
              Column() {
                Text(sentence)
                  .fontSize(this.effectiveFontSize())
                  .lineHeight(this.lineHeightPx())
                  .fontColor(index === this.currentIndex
                    ? $r('app.color.accent')
                    : $r('app.color.teleprompter_sentence'))
                  .fontWeight(index === this.currentIndex ? FontWeight.Medium : FontWeight.Normal)
                  .textAlign(TextAlign.Start)
                  .width('100%')
              }
              .width('100%')
              .height(this.rowHeight(sentence))
              .padding({
                left: ROW_PAD_H,
                right: ROW_PAD_H,
                top: ROW_PAD_V,
                bottom: ROW_PAD_V
              })
              .justifyContent(FlexAlign.Center)
              .backgroundColor(index === this.currentIndex
                ? $r('app.color.accent_dim')
                : Color.Transparent)
              .borderRadius(12)
              .onClick(() => {
                this.onTapSentence(index);
              })
            }, (sentence: string, index: number) => `${index}_${sentence}`)

            Row() {
            }
            .width('100%')
            .height(this.viewHeight * 0.5)
          }
          .width('100%')
          .padding({
            left: COL_PAD_H,
            right: COL_PAD_H,
            top: TOP_PAD,
            bottom: 16
          })
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.None)
        .onAreaChange((oldValue: Area, newValue: Area) => {
          const width: number = newValue.width as number;
          const height: number = newValue.height as number;
          if (Number.isFinite(width) && Number.isFinite(height) && width > 0 && height > 0) {
            const sizeChanged: boolean =
              Math.abs(width - this.viewWidth) > 1 || Math.abs(height - this.viewHeight) > 1;
            this.viewWidth = width;
            this.viewHeight = height;
            if (sizeChanged) {
              this.scrollToCurrent(false);
            }
          }
        })
      }
    }
    .width('100%')
    .height('100%')
  }

  // ------------------------- 滚动定位 -------------------------

  private onIndexChanged(): void {
    this.scrollToCurrent(true);
  }

  private onContentChanged(): void {
    // 父组件因计时器等状态刷新时也会重传数组，仅在句子数量变化时重置滚动
    if (this.sentences.length !== this.lastSentenceCount) {
      this.lastSentenceCount = this.sentences.length;
      this.scrollToCurrent(false);
    }
  }

  private onStyleChanged(): void {
    this.scrollToCurrent(false);
  }

  private scrollToCurrent(animated: boolean): void {
    if (this.sentences.length === 0 || this.viewHeight <= 0) {
      return;
    }
    const index: number = Math.min(Math.max(0, this.currentIndex), this.sentences.length - 1);
    let offsetY: number = TOP_PAD;
    for (let i = 0; i < index; i++) {
      offsetY += this.rowHeight(this.sentences[i]);
    }
    offsetY = Math.max(0, offsetY - this.viewHeight * FOCUS_TOP_RATIO);
    if (animated) {
      this.scroller.scrollTo({
        xOffset: 0,
        yOffset: offsetY,
        animation: { duration: 320, curve: Curve.EaseInOut }
      });
    } else {
      this.scroller.scrollTo({ xOffset: 0, yOffset: offsetY });
    }
  }

  // ------------------------- 高度估算 -------------------------

  /** 每行可容纳的正文字符数（保守向下取整，保证估算行数 ≥ 实际行数） */
  private charsPerLine(): number {
    const usableWidth: number = Math.max(120, this.viewWidth - COL_PAD_H * 2 - ROW_PAD_H * 2);
    return Math.max(4, Math.floor((usableWidth / this.effectiveFontSize()) * 0.95));
  }

  private effectiveFontSize(): number {
    return this.fontSize > 0 ? this.fontSize : 30;
  }

  private lineHeightPx(): number {
    return this.effectiveFontSize() * LINE_HEIGHT_RATIO;
  }

  private rowHeight(sentence: string): number {
    const length: number = sentence.length > 0 ? sentence.length : 1;
    const lines: number = Math.max(1, Math.ceil(length / this.charsPerLine()));
    return lines * this.lineHeightPx() + ROW_PAD_V * 2;
  }
}
