import router from "@ohos.router";
import { StitchTerm } from "../model/StitchTerm";
import { STITCH_TERMS } from "../data/StitchTerms";
import { SectionCard } from "../components/SectionCard";
import { EmptyView } from "../components/EmptyView";

@Entry
@Component
struct StitchTermsPage {
  @State kw: string = "";
  @State terms: StitchTerm[] = STITCH_TERMS;
  @State cats: string[] = [];

  aboutToAppear(): void {
    const seen: string[] = [];
    for (let i = 0; i < STITCH_TERMS.length; i++) {
      const cat: string = STITCH_TERMS[i].category;
      if (seen.indexOf(cat) < 0) {
        seen.push(cat);
      }
    }
    this.cats = seen;
  }

  filteredByCat(cat: string): StitchTerm[] {
    const key: string = this.kw.trim().toLowerCase();
    const out: StitchTerm[] = [];
    for (let i = 0; i < this.terms.length; i++) {
      const t: StitchTerm = this.terms[i];
      if (t.category !== cat) {
        continue;
      }
      if (key !== "" &&
        t.code.toLowerCase().indexOf(key) < 0 &&
        t.name.toLowerCase().indexOf(key) < 0 &&
        t.desc.toLowerCase().indexOf(key) < 0) {
        continue;
      }
      out.push(t);
    }
    return out;
  }

  totalMatched(): number {
    let total: number = 0;
    for (let i = 0; i < this.cats.length; i++) {
      total += this.filteredByCat(this.cats[i]).length;
    }
    return total;
  }

  build() {
    Column() {
      Row() {
        Text("←")
          .fontSize(22)
          .fontColor('#1B1F24')
          .padding({ right: 12, top: 4, bottom: 4 })
          .onClick(() => {
            router.back();
          })
        Text("针法库")
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
      }
      .width('100%')
      .height(48)

      TextInput({ placeholder: "搜索针法 / 缩写 / 说明", text: this.kw })
        .fontSize(14)
        .placeholderColor('#7A828C')
        .backgroundColor('#FFFFFF')
        .borderRadius(10)
        .height(40)
        .width('100%')
        .padding({ left: 12, right: 12 })
        .margin({ bottom: 12 })
        .onChange((v: string) => {
          this.kw = v;
        })

      if (this.totalMatched() === 0) {
        EmptyView({ icon: "🔍", text: "没有匹配的针法", hint: "换个关键词试试" })
      } else {
        Scroll() {
          Column() {
            ForEach(this.cats, (cat: string) => {
              if (this.filteredByCat(cat).length > 0) {
                SectionCard({ title: cat }) {
                  Column() {
                    ForEach(this.filteredByCat(cat), (t: StitchTerm) => {
                      Row() {
                        Text(t.code)
                          .fontSize(14)
                          .fontWeight(FontWeight.Bold)
                          .fontColor('#7A4E2D')
                          .width(64)
                        Column() {
                          Text(t.name)
                            .fontSize(14)
                            .fontColor('#1B1F24')
                            .width('100%')
                          Text(t.desc)
                            .fontSize(12)
                            .fontColor('#7A828C')
                            .width('100%')
                            .margin({ top: 2 })
                        }
                        .layoutWeight(1)
                        .alignItems(HorizontalAlign.Start)
                      }
                      .width('100%')
                      .alignItems(VerticalAlign.Top)
                      .padding({ top: 8, bottom: 8 })
                    }, (t: StitchTerm) => t.code)
                  }
                  .width('100%')
                }
              }
            }, (cat: string) => cat)
          }
          .width('100%')
          .padding({ bottom: 16 })
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F4EF')
    .padding({ left: 16, right: 16, top: 8 })
  }
}
