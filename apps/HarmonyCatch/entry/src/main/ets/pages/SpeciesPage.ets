import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { FishSpecies } from '../model/FishSpecies';
import { SpeciesData } from '../data/SpeciesData';
import { SpeciesCard } from '../components/SpeciesCard';
import { EmptyState } from '../components/EmptyState';

interface CatchEditParams {
  id: number;
  species: string;
}

@Entry
@Component
struct SpeciesPage {
  @State keyword: string = '';
  @State category: string = '全部';
  @State list: FishSpecies[] = [];
  private categories: string[] = SpeciesData.categories();

  aboutToAppear(): void {
    this.applyFilter();
  }

  private applyFilter(): void {
    const all: FishSpecies[] = SpeciesData.all();
    const kw: string = this.keyword.trim();
    const result: FishSpecies[] = [];
    for (let i = 0; i < all.length; i++) {
      const item: FishSpecies = all[i];
      if (this.category !== '全部' && item.category !== this.category) {
        continue;
      }
      if (kw !== '') {
        const hay: string = `${item.name} ${item.alias} ${item.methods} ${item.baits}`;
        if (hay.indexOf(kw) < 0) {
          continue;
        }
      }
      result.push(item);
    }
    this.list = result;
  }

  private logSpecies(species: FishSpecies): void {
    const params: CatchEditParams = { id: 0, species: species.name };
    router.pushUrl({ url: 'pages/CatchEditPage', params: params }).catch(() => {
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        this.header()
        this.filterCard()

        if (this.list.length === 0) {
          EmptyState({
            title: '没有找到匹配的鱼种',
            subtitle: '换个关键字，或切换到其他分类看看'
          })
        } else {
          Column({ space: 10 }) {
            ForEach(this.list, (item: FishSpecies) => {
              SpeciesCard({
                species: item,
                onLog: () => {
                  this.logSpecies(item);
                }
              })
            }, (item: FishSpecies) => item.name)
          }
          .width('100%')
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 18, bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .backgroundColor('#EDF4F5')
  }

  @Builder
  header() {
    Row({ space: 10 }) {
      Row() {
        Text('‹')
          .fontSize(26)
          .fontColor('#2F7E86')
      }
      .width(34)
      .height(34)
      .borderRadius(17)
      .backgroundColor('#E8F1F2')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back();
      })

      Column({ space: 2 }) {
        Text('鱼种图鉴')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Text(`内置 ${SpeciesData.count()} 种淡水 / 海水常见鱼`)
          .fontSize(11)
          .fontColor('#8AA0A6')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
  }

  @Builder
  filterCard() {
    Column({ space: 10 }) {
      TextInput({ text: this.keyword, placeholder: '搜索鱼种 / 别名 / 饵料' })
        .height(42)
        .fontSize(13)
        .fontColor('#1E3A43')
        .placeholderColor('#A9BABF')
        .backgroundColor('#F1F6F7')
        .borderRadius(10)
        .onChange((value: string) => {
          this.keyword = value;
          this.applyFilter();
        })

      Row({ space: 8 }) {
        ForEach(this.categories, (item: string) => {
          Text(item)
            .fontSize(12)
            .fontColor(this.category === item ? Color.White : '#6C848B')
            .backgroundColor(this.category === item ? '#2F7E86' : '#F1F6F7')
            .borderRadius(13)
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .onClick(() => {
              this.category = item;
              this.applyFilter();
            })
        }, (item: string) => item)
        Blank()
        Text(`${this.list.length} 种`)
          .fontSize(11)
          .fontColor('#A9BABF')
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }
}
