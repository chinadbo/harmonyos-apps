/**
 * KnowledgeCard —— 可展开的光照知识卡片
 */

import { UiColors } from '../model/UiTheme'

@Component
export struct KnowledgeCard {
  @Prop title: string = ''
  @Prop tag: string = ''
  @Prop accent: string = UiColors.GOLD
  @Prop paragraphs: string[] = []
  @Prop theme: string = 'dark'
  @Prop defaultExpanded: boolean = false
  @State expanded: boolean = false

  aboutToAppear(): void {
    this.expanded = this.defaultExpanded
  }

  build() {
    Column() {
      Row({ space: 10 }) {
        Column()
          .width(4)
          .height(38)
          .borderRadius(2)
          .backgroundColor(this.accent)

        Column({ space: 4 }) {
          Text(this.title)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(UiColors.text(this.theme))
          Text(this.tag)
            .fontSize(11)
            .fontColor(UiColors.faintText(this.theme))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.expanded ? '收起' : '展开')
          .fontSize(12)
          .fontColor(this.accent)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(10)
          .backgroundColor(UiColors.eventSoft(this.accent === UiColors.BLUE ? 'blue' : 'golden',
            this.theme))
      }
      .width('100%')
      .onClick(() => {
        this.expanded = !this.expanded
      })

      if (this.expanded) {
        Column({ space: 10 }) {
          ForEach(this.paragraphs, (paragraph: string, index: number) => {
            Row({ space: 8 }) {
              Column()
                .width(5)
                .height(5)
                .borderRadius(3)
                .backgroundColor(this.accent)
                .margin({ top: 7 })
              Text(paragraph)
                .fontSize(13)
                .lineHeight(21)
                .fontColor(UiColors.subText(this.theme))
                .layoutWeight(1)
            }
            .alignItems(VerticalAlign.Top)
            .width('100%')
          }, (paragraph: string, index: number) => `${index}`)
        }
        .width('100%')
        .margin({ top: 12 })
      } else {
        Text(this.paragraphs.length > 0 ? this.paragraphs[0] : '')
          .fontSize(13)
          .lineHeight(21)
          .fontColor(UiColors.subText(this.theme))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 10 })
      }
    }
    .width('100%')
    .padding(14)
    .borderRadius(14)
    .backgroundColor(UiColors.card(this.theme))
    .border({ width: 1, color: UiColors.border(this.theme) })
  }
}
