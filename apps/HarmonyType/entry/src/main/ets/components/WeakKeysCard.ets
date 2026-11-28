import { WeakKey, displayKey } from '../model/KeyStat';

@Component
export struct WeakKeysCard {
  @Prop keys: WeakKey[] = [];
  @Prop title: string = '弱点键位 Top 10';

  private rankColor(rank: number): string {
    if (rank === 0) {
      return '#DC2626';
    }
    if (rank === 1) {
      return '#EA580C';
    }
    if (rank === 2) {
      return '#D97706';
    }
    return '#64748B';
  }

  build() {
    Column() {
      Row() {
        Text(this.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#0F172A')
        Blank()
        Text('错误率')
          .fontSize(11)
          .fontColor('#94A3B8')
      }
      .width('100%')
      .margin({ bottom: 10 })

      if (this.keys.length === 0) {
        Text('暂无错键数据，完成一次打字测试后会自动生成分析。')
          .fontSize(13)
          .fontColor('#94A3B8')
          .width('100%')
          .padding({ top: 10, bottom: 10 })
      } else {
        ForEach(this.keys, (item: WeakKey, index: number) => {
          Column() {
            Row() {
              Text(`${index + 1}`)
                .fontSize(11)
                .fontColor(this.rankColor(index))
                .width(18)
              Text(displayKey(item.key))
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#334155')
                .width(44)
              Text(`命中 ${item.hit} · 错误 ${item.err}`)
                .fontSize(11)
                .fontColor('#94A3B8')
              Blank()
              Text(`${item.errRate.toFixed(1)}%`)
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.rankColor(index))
            }
            .width('100%')

            Row() {
              Row()
                .height(6)
                .width(`${Math.min(100, Math.max(2, item.errRate))}%`)
                .borderRadius(3)
                .backgroundColor(this.rankColor(index))
            }
            .width('100%')
            .height(6)
            .borderRadius(3)
            .backgroundColor('#F1F5F9')
            .margin({ top: 5 })
          }
          .width('100%')
          .padding({ top: 6, bottom: 6 })
        }, (item: WeakKey, index: number) => `weak-${index}-${item.key}`)
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
  }
}
