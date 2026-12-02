import { FishSpecies } from '../model/FishSpecies';

@Component
export struct SpeciesCard {
  @Prop species: FishSpecies = new FishSpecies();
  onLog: () => void = () => {
  };
  @State expanded: boolean = false;

  build() {
    Column({ space: 10 }) {
      Row() {
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(this.species.name)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1E3A43')
            Text(this.species.category)
              .fontSize(10)
              .fontColor(Color.White)
              .backgroundColor(this.species.category === '海水' ? '#3D8FBF' : '#4F9D72')
              .borderRadius(7)
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
          }
          Text(this.species.alias !== '' ? `别名 · ${this.species.alias}` : '—')
            .fontSize(11)
            .fontColor('#8AA0A6')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.expanded ? '收起' : '详情')
          .fontSize(11)
          .fontColor('#2F7E86')
      }
      .width('100%')

      Row({ space: 8 }) {
        this.tag(this.species.methods)
        this.tag(this.species.season)
        Blank()
      }
      .width('100%')

      if (this.expanded) {
        Column({ space: 8 }) {
          Divider()
            .color('#EDF4F5')
            .strokeWidth(1)
          this.field('栖息水域', this.species.habitat)
          this.field('适钓鱼法', this.species.methods)
          this.field('推荐饵料', this.species.baits)
          this.field('最佳季节', this.species.season)
          this.field('常见体型', this.species.size)
          this.field('习性特点', this.species.habit)

          Row() {
            Blank()
            Button('记录此鱼')
              .fontSize(12)
              .height(32)
              .fontColor(Color.White)
              .backgroundColor('#2F7E86')
              .onClick(() => {
                this.onLog();
              })
          }
          .width('100%')
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(14)
    .borderRadius(16)
    .backgroundColor(Color.White)
    .border({ width: 1, color: this.expanded ? '#CFE3E6' : '#E1ECEF' })
    .onClick(() => {
      this.expanded = !this.expanded;
    })
  }

  @Builder
  tag(text: string) {
    if (text !== '') {
      Text(text)
        .fontSize(10)
        .fontColor('#6C848B')
        .backgroundColor('#F1F6F7')
        .borderRadius(7)
        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
    }
  }

  @Builder
  field(label: string, value: string) {
    Column({ space: 2 }) {
      Text(label)
        .fontSize(10)
        .fontColor('#A9BABF')
      Text(value !== '' ? value : '—')
        .fontSize(12)
        .fontColor('#445C63')
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }
}
