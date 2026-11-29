import { Theme } from '../common/Theme';

/** A labelled numeric input row with a unit suffix. */
@Component
export struct RecordInput {
  @Prop label: string = '';
  @Prop unit: string = '';
  @Prop placeholder: string = '0';
  @Prop decimal: boolean = false;
  @Link value: string;

  build() {
    Row({ space: 10 }) {
      Text(this.label)
        .fontSize(15)
        .fontColor(Theme.textPrimary)
        .width(72)
      TextInput({ text: this.value, placeholder: this.placeholder })
        .type(this.decimal ? InputType.NUMBER_DECIMAL : InputType.Number)
        .layoutWeight(1)
        .height(46)
        .fontSize(18)
        .textAlign(TextAlign.Center)
        .backgroundColor('#F3F4F6')
        .borderRadius(10)
        .onChange((value: string) => {
          this.value = value;
        })
      Text(this.unit)
        .fontSize(13)
        .fontColor(Theme.textSecondary)
        .width(56)
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
  }
}
