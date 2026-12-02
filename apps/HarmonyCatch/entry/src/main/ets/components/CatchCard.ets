import { CatchRecord } from '../model/CatchRecord';
import { FormatUtils } from '../utils/FormatUtils';

@Component
export struct CatchCard {
  @Prop record: CatchRecord = new CatchRecord();
  @Prop spotName: string = '';
  @Prop unit: string = '公制';
  @Prop showActions: boolean = true;
  onEdit: () => void = () => {
  };
  onDelete: () => void = () => {
  };

  build() {
    Column({ space: 10 }) {
      Row() {
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(this.record.species !== '' ? this.record.species : '未知鱼种')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1E3A43')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            if (this.record.method !== '') {
              Text(this.record.method)
                .fontSize(10)
                .fontColor(Color.White)
                .backgroundColor(FormatUtils.methodColor(this.record.method))
                .borderRadius(7)
                .padding({ left: 7, right: 7, top: 2, bottom: 2 })
            }
          }

          Text(this.locationText())
            .fontSize(11)
            .fontColor('#8AA0A6')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Column({ space: 2 }) {
          Text(FormatUtils.fmtWeight(this.record.totalWeightG(), this.unit))
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#D98342')
          Text('合计')
            .fontSize(9)
            .fontColor('#A9BABF')
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')

      Row({ space: 8 }) {
        this.meta(`体长 ${FormatUtils.fmtLength(this.record.lengthCm)}`)
        this.meta(`单尾 ${FormatUtils.fmtWeight(this.record.weightG, this.unit)}`)
        this.meta(`${this.record.count} 尾`)
        if (this.record.weather !== '') {
          this.meta(this.record.weather)
        }
        Blank()
      }
      .width('100%')

      if (this.record.note !== '') {
        Text(this.record.note)
          .fontSize(11)
          .fontColor('#6C848B')
          .backgroundColor('#F2F7F8')
          .borderRadius(8)
          .padding(8)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }

      if (this.showActions) {
        Row({ space: 10 }) {
          Blank()
          Button('编辑')
            .fontSize(12)
            .height(30)
            .fontColor('#2F7E86')
            .backgroundColor('#E8F1F2')
            .onClick(() => {
              this.onEdit();
            })
          Button('删除')
            .fontSize(12)
            .height(30)
            .fontColor('#C25A48')
            .backgroundColor('#FAECE8')
            .onClick(() => {
              this.onDelete();
            })
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(14)
    .borderRadius(16)
    .backgroundColor(Color.White)
    .border({ width: 1, color: '#E1ECEF' })
  }

  @Builder
  meta(text: string) {
    Text(text)
      .fontSize(10)
      .fontColor('#6C848B')
      .backgroundColor('#EDF4F5')
      .borderRadius(7)
      .padding({ left: 7, right: 7, top: 2, bottom: 2 })
  }

  private locationText(): string {
    const spot = this.spotName !== '' ? this.spotName : '未知钓点';
    const date = FormatUtils.fullDate(this.record.date);
    const week = FormatUtils.weekday(this.record.date);
    if (week !== '' && date !== '') {
      return `${spot} · ${date} ${week}`;
    }
    return `${spot} · ${date !== '' ? date : '未记录日期'}`;
  }
}
