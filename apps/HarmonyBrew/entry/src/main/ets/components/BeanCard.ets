import { Bean, parseTags, EMPTY_BEAN } from '../model/Bean';
import { daysSince } from '../utils/Format';

@Component
export struct BeanCard {
  @Prop bean: Bean = EMPTY_BEAN;
  onOpen: () => void = () => {};

  private roastDaysText(): string {
    const d: number = daysSince(this.bean.roastDate);
    if (d < 0) {
      return '养豆期未知';
    }
    if (d <= 3) {
      return '排气期 · 第' + d + '天';
    }
    if (d <= 14) {
      return '适饮期 · 第' + d + '天';
    }
    return '后段 · 第' + d + '天';
  }

  private openText(): string {
    if (!this.bean.openDate) {
      return '未开封';
    }
    const d: number = daysSince(this.bean.openDate);
    return d >= 0 ? '开封 ' + d + ' 天' : '开封于 ' + this.bean.openDate;
  }

  build() {
    Column({ space: 10 }) {
      Row() {
        Column({ space: 4 }) {
          Text(this.bean.name.length > 0 ? this.bean.name : '未命名咖啡豆')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text((this.bean.origin.length > 0 ? this.bean.origin : '产地未知') +
            ' · ' + this.bean.process + ' · ' + this.bean.roastLevel)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.bean.stock + 'g')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.brand_primary'))
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor($r('app.color.accent_soft'))
          .borderRadius(10)
      }
      .width('100%')

      if (parseTags(this.bean.flavorTags).length > 0) {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(parseTags(this.bean.flavorTags), (tag: string) => {
            Text(tag)
              .fontSize(11)
              .fontColor($r('app.color.brand_deep'))
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .margin({ right: 6, bottom: 4 })
              .backgroundColor('#FFF3E9DE')
              .borderRadius(8)
          }, (tag: string) => tag)
        }
        .width('100%')
      }

      Row() {
        Text(this.roastDaysText())
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))
          .layoutWeight(1)
        Text(this.openText())
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(16)
    .border({ width: 1, color: '#FFF0E6DA' })
    .onClick(() => {
      this.onOpen();
    })
  }
}
