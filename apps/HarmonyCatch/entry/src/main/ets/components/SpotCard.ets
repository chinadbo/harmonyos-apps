import { FishingSpot } from '../model/FishingSpot';

@Component
export struct SpotCard {
  @Prop spot: FishingSpot = new FishingSpot();
  @Prop selected: boolean = false;
  @Prop selectable: boolean = false;
  onSelect: () => void = () => {
  };
  onEdit: () => void = () => {
  };
  onDelete: () => void = () => {
  };

  build() {
    Column({ space: 9 }) {
      Row() {
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(this.spot.name)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1E3A43')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.spot.waterType)
              .fontSize(10)
              .fontColor('#2F7E86')
              .backgroundColor('#E8F1F2')
              .borderRadius(7)
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
          }
          if (this.spot.location !== '') {
            Text(this.spot.location)
              .fontSize(11)
              .fontColor('#8AA0A6')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        this.stars()
      }
      .width('100%')

      if (!this.selectable) {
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
      } else if (this.selected) {
        Text('已选择')
          .fontSize(10)
          .fontColor('#4F9D72')
          .width('100%')
          .textAlign(TextAlign.End)
      }
    }
    .width('100%')
    .padding(14)
    .borderRadius(16)
    .backgroundColor(Color.White)
    .border({ width: 1, color: this.selected ? '#2F7E86' : '#E1ECEF' })
    .onClick(() => {
      if (this.selectable) {
        this.onSelect();
      }
    })
  }

  @Builder
  stars() {
    Row({ space: 1 }) {
      ForEach(this.starList(), (item: number) => {
        Text('★')
          .fontSize(13)
          .fontColor(item <= this.spot.rating ? '#E0A93B' : '#D7E3E6')
      }, (item: number) => item.toString())
    }
  }

  private starList(): number[] {
    const list: number[] = [];
    for (let i = 1; i <= 5; i++) {
      list.push(i);
    }
    return list;
  }
}
