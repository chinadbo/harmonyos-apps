import router from "@ohos.router";
import { RigService, RigSummary } from "../service/RigService";
import { RIG_FILTERS } from "../data/Options";
import { RigCard } from "../components/RigCard";
import { EmptyView } from "../components/EmptyView";

@Component
export struct RigsView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link @Watch("onTickChange") refreshTick: number;
  @State items: RigSummary[] = [];
  @State kw: string = "";
  @State filter: string = "全部";

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    this.load();
  }

  onTickChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      const all: RigSummary[] = await RigService.summaries();
      const out: RigSummary[] = [];
      for (let i: number = 0; i < all.length; i++) {
        const item: RigSummary = all[i];
        if (this.filter !== "全部" && item.rig.status !== this.filter) {
          continue;
        }
        if (this.kw.length > 0 && item.rig.name.indexOf(this.kw) < 0 && item.rig.notes.indexOf(this.kw) < 0) {
          continue;
        }
        out.push(item);
      }
      this.items = out;
    } catch (e) {
      console.error("RigsView load failed: " + JSON.stringify(e));
    }
  }

  build() {
    Column() {
      Row() {
        Text("装机配置单")
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
        Blank()
        Button("模板")
          .fontSize(12)
          .backgroundColor("#17A2B8")
          .height(30)
          .onClick(() => {
            router.pushUrl({ url: "pages/PresetPage" });
          })
        Button("+")
          .fontSize(18)
          .backgroundColor("#0E5C8A")
          .width(30)
          .height(30)
          .padding(0)
          .margin({ left: 8 })
          .onClick(() => {
            router.pushUrl({ url: "pages/RigEdit" });
          })
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)
      .margin({ bottom: 12 })

      Row() {
        ForEach(RIG_FILTERS, (item: string) => {
          Text(item)
            .fontSize(12)
            .fontColor(this.filter === item ? "#FFFFFF" : "#7A8A99")
            .backgroundColor(this.filter === item ? "#0E5C8A" : "#FFFFFF")
            .borderRadius(14)
            .padding({ top: 6, bottom: 6, left: 12, right: 12 })
            .margin({ right: 8 })
            .onClick(() => {
              this.filter = item;
              this.load();
            })
        }, (item: string) => item)
      }
      .width("100%")
      .margin({ bottom: 12 })

      TextInput({ placeholder: "搜索配置单名称 / 备注" })
        .width("100%")
        .height(40)
        .backgroundColor("#FFFFFF")
        .borderRadius(12)
        .margin({ bottom: 12 })
        .onChange((v: string) => {
          this.kw = v;
          this.load();
        })

      Scroll() {
        Column() {
          if (this.items.length === 0) {
            EmptyView({ icon: "🖥️", text: "还没有配置单", hint: "点右上角 + 新建，或用模板快速开始" })
          } else {
            ForEach(this.items, (item: RigSummary) => {
              Column() {
                RigCard({
                  rig: item.rig,
                  partCount: item.partCount,
                  totalPrice: item.totalPrice,
                  score: item.score
                })
              }
              .width("100%")
              .onClick(() => {
                router.pushUrl({ url: "pages/RigDetail", params: { id: item.rig.id } });
              })
            },
              (item: RigSummary) => item.rig.id.toString() + "_" + item.rig.status + "_" + item.partCount +
                "_" + item.totalPrice + "_" + item.score)
          }
        }
        .width("100%")
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
    .padding(16)
    .alignItems(HorizontalAlign.Start)
  }
}
