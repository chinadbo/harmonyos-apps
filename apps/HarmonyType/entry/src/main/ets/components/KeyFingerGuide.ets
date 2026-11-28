import { fingerColor } from './VirtualKeyboard';

export interface FingerInfo {
  finger: number;
  name: string;
  hint: string;
}

export const FINGERS: FingerInfo[] = [
  { finger: 1, name: '左小指', hint: '` 1 q a z' },
  { finger: 2, name: '左无名', hint: '2 w s x' },
  { finger: 3, name: '左中指', hint: '3 e d c' },
  { finger: 4, name: '左食指', hint: '4 5 r t f g v b' },
  { finger: 5, name: '右食指', hint: '6 7 y u h j n m' },
  { finger: 6, name: '右中指', hint: '8 i k ,' },
  { finger: 7, name: '右无名', hint: '9 o l .' },
  { finger: 8, name: '右小指', hint: '0 - = p [ ] \\ ; \' /' }
];

@Component
export struct KeyFingerGuide {
  @Prop activeFinger: number = 0;

  build() {
    Column() {
      Row() {
        Text('手指分区指引')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#475569')
        Blank()
        Text('彩色条对应负责手指')
          .fontSize(11)
          .fontColor('#94A3B8')
      }
      .width('100%')
      .margin({ bottom: 8 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(FINGERS, (info: FingerInfo) => {
          Row() {
            Row()
              .width(8)
              .height(8)
              .borderRadius(4)
              .backgroundColor(fingerColor(info.finger))
              .margin({ right: 5 })
            Text(info.name)
              .fontSize(11)
              .fontColor('#334155')
            Text(info.hint)
              .fontSize(10)
              .fontColor('#94A3B8')
              .margin({ left: 4 })
          }
          .padding({ left: 7, right: 7, top: 5, bottom: 5 })
          .margin({ right: 6, bottom: 6 })
          .borderRadius(8)
          .backgroundColor(this.activeFinger === info.finger ? '#EEF2FF' : '#F8FAFC')
          .border({
            width: 1,
            color: this.activeFinger === info.finger ? '#6366F1' : '#E2E8F0'
          })
        }, (info: FingerInfo) => `finger-${info.finger}`)
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
  }
}
