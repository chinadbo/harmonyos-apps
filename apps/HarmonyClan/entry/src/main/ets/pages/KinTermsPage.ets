import router from '@ohos.router';
import { KIN_TERMS, KinTerm } from '../data/KinTerms';
import { SectionCard } from '../components/SectionCard';
import { EmptyView } from '../components/EmptyView';

const CATEGORIES: string[] = ['直系长辈', '直系晚辈', '旁系', '姻亲'];

@Entry
@Component
struct KinTermsPage {
  @State kw: string = '';

  private filtered(category: string): KinTerm[] {
    const k: string = this.kw.trim().toLowerCase();
    const list: KinTerm[] = [];
    for (let i = 0; i < KIN_TERMS.length; i++) {
      const t: KinTerm = KIN_TERMS[i];
      if (t.category !== category) {
        continue;
      }
      if (k !== '' && !t.term.toLowerCase().includes(k) && !t.desc.toLowerCase().includes(k)) {
        continue;
      }
      list.push(t);
    }
    return list;
  }

  private total(): number {
    let n: number = 0;
    for (let i = 0; i < CATEGORIES.length; i++) {
      n += this.filtered(CATEGORIES[i]).length;
    }
    return n;
  }

  build() {
    Column() {
      Row() {
        Text('‹ 返回')
          .fontSize(15)
          .fontColor('#8B5A2B')
          .padding({ top: 6, bottom: 6, right: 10 })
          .onClick(() => {
            router.back();
          })
        Text('称谓速查表')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text('')
          .width(56)
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 10, bottom: 8 })
      .alignItems(VerticalAlign.Center)

      TextInput({ placeholder: '搜索称谓 / 说明', text: this.kw })
        .width('100%')
        .height(40)
        .fontSize(14)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)
        .margin({ bottom: 8 })
        .padding({ left: 12, right: 12 })
        .onChange((value: string) => {
          this.kw = value;
        })

      Scroll() {
        Column({ space: 12 }) {
          if (this.total() === 0) {
            EmptyView({ icon: '🔍', text: '没有找到称谓', hint: '换个关键词试试' })
          } else {
            ForEach(CATEGORIES, (cat: string) => {
              if (this.filtered(cat).length > 0) {
                SectionCard({ title: `${cat} · ${this.filtered(cat).length}` }) {
                  Column() {
                    ForEach(this.filtered(cat), (item: KinTerm) => {
                      Column({ space: 2 }) {
                        Text(item.term)
                          .fontSize(15)
                          .fontWeight(FontWeight.Bold)
                          .fontColor('#8B5A2B')
                        Text(item.desc)
                          .fontSize(13)
                          .fontColor('#7A828C')
                      }
                      .width('100%')
                      .alignItems(HorizontalAlign.Start)
                      .padding({ top: 8, bottom: 8 })
                    }, (item: KinTerm) => item.term)
                  }
                  .width('100%')
                }
              }
            }, (cat: string) => cat)
          }
        }
        .width('100%')
        .padding({ left: 12, right: 12, bottom: 20 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F1EA')
  }
}
