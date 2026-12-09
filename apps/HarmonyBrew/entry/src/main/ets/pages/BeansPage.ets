import router from '@ohos.router';
import { Database } from '../model/Database';
import { Bean } from '../model/Bean';
import { BeanCard } from '../components/BeanCard';

@Component
export struct BeansPage {
  private db: Database = Database.getInstance();
  @State beans: Bean[] = [];
  @State keyword: string = '';
  @State loading: boolean = false;
  @StorageProp('brewRefreshTick') @Watch('onRefresh') refreshTick: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private async load(): Promise<void> {
    this.loading = true;
    try {
      this.beans = await this.db.getAllBeans();
    } catch (err) {
      this.beans = [];
    }
    this.loading = false;
  }

  private filtered(): Bean[] {
    if (this.keyword.trim().length === 0) {
      return this.beans;
    }
    const kw: string = this.keyword.trim();
    return this.beans.filter((item: Bean) => {
      return item.name.indexOf(kw) >= 0 || item.origin.indexOf(kw) >= 0;
    });
  }

  private openBean(beanId: number): void {
    router.pushUrl({ url: 'pages/BeanDetailPage', params: { beanId: beanId } });
  }

  build() {
    Column() {
      Column({ space: 14 }) {
        Row() {
          Column({ space: 4 }) {
            Text('豆子库')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text('管理咖啡豆档案 · 产地 · 烘焙 · 养豆期')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button('+ 新豆')
            .fontSize(14)
            .fontColor($r('app.color.brand_primary'))
            .backgroundColor($r('app.color.accent'))
            .height(38)
            .borderRadius(19)
            .onClick(() => {
              this.openBean(0);
            })
        }
        .width('100%')

        TextInput({ text: this.keyword, placeholder: '搜索豆子名称或产地' })
          .height(40)
          .fontSize(14)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(20)
          .onChange((value: string) => {
            this.keyword = value;
          })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 12 })

      if (this.beans.length === 0 && !this.loading) {
        Column({ space: 12 }) {
          Text('还没有咖啡豆')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text('点击右上角「+ 新豆」，建立你的第一支豆子档案。')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .padding(24)
      } else if (this.filtered().length === 0) {
        Column() {
          Text('没有匹配的豆子')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 12 }) {
            ForEach(this.filtered(), (bean: Bean) => {
              BeanCard({
                bean: bean,
                onOpen: () => {
                  this.openBean(bean.id);
                }
              })
            }, (bean: Bean) => 'bean_' + bean.id + '_' + bean.name)
          }
          .width('100%')
          .padding({ left: 18, right: 18, bottom: 24 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
