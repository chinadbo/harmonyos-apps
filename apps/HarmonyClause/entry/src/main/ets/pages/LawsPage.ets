import router from "@ohos.router";
import { LAWS, LawItem } from "../data/Laws";
import { EmptyView } from "../components/EmptyView";

@Entry
@Component
struct LawsPage {
  @State keyword: string = "";
  @State expanded: number = -1;
  private params: Record<string, Object> = router.getParams() as Record<string, Object>;

  private filtered(): LawItem[] {
    const kw = this.keyword.trim();
    if (kw.length === 0) {
      return LAWS;
    }
    const out: LawItem[] = [];
    for (let i = 0; i < LAWS.length; i++) {
      const l = LAWS[i];
      if (l.title.indexOf(kw) >= 0 || l.content.indexOf(kw) >= 0 || l.tip.indexOf(kw) >= 0) {
        out.push(l);
      }
    }
    return out;
  }

  private keyOf(l: LawItem, idx: number): string {
    return l.code + "_" + this.keyword + "_" + (this.expanded === idx ? "1" : "0");
  }

  build() {
    Column() {
      Row() {
        Text("‹")
          .fontSize(26)
          .fontColor("#16232E")
          .width(40)
          .onClick(() => {
            router.back();
          })
        Text("法条速查")
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text(" ")
          .width(40)
      }
      .width("100%")
      .height(52)
      .padding({ left: 8, right: 8 })

      TextInput({ text: this.keyword, placeholder: "搜索关键词，如 加班 / 年假 / 代通知金" })
        .fontSize(14)
        .height(42)
        .backgroundColor("#FFFFFF")
        .borderRadius(10)
        .margin({ left: 16, right: 16, bottom: 8 })
        .onChange((v: string) => {
          this.keyword = v;
          this.expanded = -1;
        })

      Scroll() {
        Column() {
          if (this.filtered().length === 0) {
            EmptyView({ icon: "🔍", text: "没有匹配的法条", hint: "换个关键词试试" })
          } else {
            ForEach(this.filtered(), (l: LawItem, idx: number) => {
              Column() {
                Row() {
                  Text(l.code)
                    .fontSize(11)
                    .fontWeight(FontWeight.Bold)
                    .fontColor("#17A2B8")
                    .margin({ right: 8 })
                  Text(l.title)
                    .fontSize(15)
                    .fontWeight(FontWeight.Bold)
                    .fontColor("#16232E")
                    .layoutWeight(1)
                  Text(this.expanded === idx ? "收起" : "展开")
                    .fontSize(12)
                    .fontColor("#A5B1BD")
                }
                .width("100%")
                if (this.expanded === idx) {
                  Text(l.content)
                    .fontSize(13)
                    .fontColor("#4A5A6A")
                    .lineHeight(20)
                    .width("100%")
                    .margin({ top: 10 })
                  Text("提示：" + l.tip)
                    .fontSize(12)
                    .fontColor("#D98C1F")
                    .width("100%")
                    .margin({ top: 8 })
                }
              }
              .width("100%")
              .padding(14)
              .backgroundColor("#FFFFFF")
              .borderRadius(12)
              .margin({ bottom: 10 })
              .onClick(() => {
                this.expanded = this.expanded === idx ? -1 : idx;
              })
            }, (l: LawItem, idx: number) => this.keyOf(l, idx))
          }
        }
        .width("100%")
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      }
      .width("100%")
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      Text("以上内容为法律条文要点摘编，非法律意见，具体以现行法律法规及当地政策为准。")
        .fontSize(12)
        .fontColor("#A5B1BD")
        .width("100%")
        .padding(16)
        .textAlign(TextAlign.Center)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
  }
}
