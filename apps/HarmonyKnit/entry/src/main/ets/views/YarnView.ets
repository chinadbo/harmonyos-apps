import router from "@ohos.router";
import { Yarn, YARN_MATERIALS } from "../model/Yarn";
import { YarnDao } from "../db/YarnDao";
import { YarnSwatch } from "../components/YarnSwatch";
import { EmptyView } from "../components/EmptyView";

const MATERIAL_FILTERS: string[] = ["全部"].concat(YARN_MATERIALS);

function fmtYarnTotal(v: number): string {
  return (Math.round(v * 10) / 10).toString();
}

@Component
export struct YarnView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link refreshTick: number;
  @State yarns: Yarn[] = [];
  @State kw: string = "";
  @State filter: string = "全部";
  @State totalG: number = 0;
  @State totalM: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    const all: Yarn[] = await YarnDao.queryAll();
    const key: string = this.kw.trim();
    const result: Yarn[] = [];
    for (let i = 0; i < all.length; i++) {
      const y: Yarn = all[i];
      if (this.filter !== "全部" && y.material !== this.filter) {
        continue;
      }
      if (key !== "" && y.brand.indexOf(key) < 0 &&
        y.colorName.indexOf(key) < 0 && y.colorCode.indexOf(key) < 0) {
        continue;
      }
      result.push(y);
    }
    this.yarns = result;
    this.totalG = await YarnDao.totalWeight();
    this.totalM = await YarnDao.totalLength();
  }

  build() {
    Column() {
      Row() {
        Text("线材")
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
        Blank()
        Button("+")
          .fontSize(20)
          .fontColor('#FFFFFF')
          .backgroundColor('#7A4E2D')
          .width(36)
          .height(36)
          .borderRadius(18)
          .padding(0)
          .onClick(() => {
            router.pushUrl({ url: "pages/YarnEdit" });
          })
      }
      .width('100%')
      .height(40)

      Scroll() {
        Row() {
          ForEach(MATERIAL_FILTERS, (item: string) => {
            Text(item)
              .fontSize(13)
              .fontColor(this.filter === item ? '#FFFFFF' : '#7A828C')
              .backgroundColor(this.filter === item ? '#7A4E2D' : '#FFFFFF')
              .borderRadius(14)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .margin({ right: 8 })
              .onClick(() => {
                this.filter = item;
                this.load();
              })
          }, (item: string) => item)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .margin({ top: 12 })

      TextInput({ placeholder: "搜索品牌 / 色号 / 色名", text: this.kw })
        .fontSize(14)
        .placeholderColor('#7A828C')
        .backgroundColor('#FFFFFF')
        .borderRadius(10)
        .height(40)
        .width('100%')
        .padding({ left: 12, right: 12 })
        .margin({ top: 12 })
        .onChange((value: string) => {
          this.kw = value;
          this.load();
        })

      Row() {
        Column() {
          Text(fmtYarnTotal(this.totalG) + "g")
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
          Text("总克重")
            .fontSize(11)
            .fontColor('#7A828C')
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Column() {
          Text(fmtYarnTotal(this.totalM) + "m")
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
          Text("总米数")
            .fontSize(11)
            .fontColor('#7A828C')
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .padding(12)
      .margin({ top: 12 })

      Scroll() {
        Column() {
          if (this.yarns.length === 0) {
            EmptyView({ icon: "🧶", text: "还没有线材", hint: "记录你买的每一团线" })
          } else {
            ForEach(this.yarns, (item: Yarn) => {
              Column() {
                YarnSwatch({ yarn: item })
              }
              .width('100%')
              .onClick(() => {
                router.pushUrl({ url: "pages/YarnEdit", params: { id: item.id } });
              })
            }, (item: Yarn) => item.id.toString())
          }
        }
        .width('100%')
        .padding({ top: 12, bottom: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F4EF')
    .padding({ left: 16, right: 16, top: 12 })
  }
}
