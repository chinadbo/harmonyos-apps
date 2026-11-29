import { Theme } from '../common/Theme';

/** Horizontal distribution bar + legend, e.g. blood pressure level breakdown. */
@Component
export struct SegmentBar {
  @Prop labels: string[] = [];
  @Prop counts: number[] = [];
  @Prop colors: string[] = [];
  @Prop title: string = '';

  private totalCount(): number {
    let sum: number = 0;
    for (let i = 0; i < this.counts.length; i++) {
      sum += this.counts[i];
    }
    return sum;
  }

  build() {
    Column({ space: 12 }) {
      if (this.title.length > 0) {
        Text(this.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(Theme.textPrimary)
      }
      if (this.totalCount() === 0) {
        Text('暂无分布数据')
          .fontSize(12)
          .fontColor(Theme.textMuted)
      } else {
        Row() {
          ForEach(this.labels, (label: string, index: number) => {
            if (index < this.counts.length && this.counts[index] > 0) {
              Row()
                .height(12)
                .backgroundColor(this.colors[index])
                .layoutWeight(this.counts[index])
            }
          }, (label: string, index: number) => `seg-${index}-${label}`)
        }
        .width('100%')
        .height(12)
        .borderRadius(6)
        .clip(true)
        .backgroundColor('#EEF0F4')

        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.labels, (label: string, index: number) => {
            Row({ space: 6 }) {
              Circle({ width: 9, height: 9 })
                .fill(this.colors[index])
              Text(label)
                .fontSize(12)
                .fontColor(Theme.textSecondary)
              Text(index < this.counts.length ? `${this.counts[index]}` : '0')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(Theme.textPrimary)
            }
            .margin({ right: 16, bottom: 6 })
          }, (label: string, index: number) => `legend-${index}-${label}`)
        }
        .width('100%')
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
