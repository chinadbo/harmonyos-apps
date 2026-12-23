import { Person } from '../model/Person';

@Component
export struct PersonRow {
  @Prop person: Person = new Person();
  @Prop sub: string = '';

  build() {
    Row({ space: 10 }) {
      Circle({ width: 10, height: 10 })
        .fill(this.person.gender === 2 ? '#E08BA8' : '#3B6FB6')

      Column({ space: 2 }) {
        Text(this.person.name)
          .fontSize(15)
          .fontColor('#1B1F24')
        if (this.sub !== '') {
          Text(this.sub)
            .fontSize(12)
            .fontColor('#7A828C')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(`${this.person.generation} 世代`)
        .fontSize(12)
        .fontColor('#7A828C')
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .alignItems(VerticalAlign.Center)
  }
}
