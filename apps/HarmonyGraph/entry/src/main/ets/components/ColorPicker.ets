/**
 * 曲线颜色选择器
 */

import { Presets } from '../model/Presets'
import { UiColors } from '../model/UiTheme'

@Component
export struct ColorPicker {
  @Prop selectedColor: string = '#5B9DFF'
  @StorageProp('theme') theme: string = 'dark'
  onColorPicked: (color: string) => void = () => {}

  private palette(): string[] {
    return Presets.PALETTE
  }

  build() {
    Column({ space: 8 }) {
      Text('曲线颜色')
        .fontSize(12)
        .fontColor(UiColors.subText(this.theme))
        .width('100%')
        .textAlign(TextAlign.Start)

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
        ForEach(this.palette(), (color: string) => {
          Stack() {
            Column()
              .width(26)
              .height(26)
              .borderRadius(13)
              .backgroundColor(color)
          }
          .width(38)
          .height(38)
          .borderRadius(19)
          .border({
            width: this.selectedColor === color ? 2 : 1,
            color: this.selectedColor === color ? '#FFFFFF' : UiColors.transparent()
          })
          .onClick(() => {
            this.onColorPicked(color)
          })
        }, (color: string) => color)
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
