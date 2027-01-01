import router from "@ohos.router";
import { SpeciesItem, SpeciesRepo } from '../data/Species';
import { Options } from '../data/Options';
import { Chip } from '../components/Chip';
import { SpeciesCard } from '../components/SpeciesCard';
import { EmptyView } from '../components/EmptyView';

@Component
export struct SpeciesView {
  @Prop active: number = 0;
  @Prop @Watch("onRefresh") refreshTick: number = 0;
  @State keyword: string = "";
  @State group: string = "";
  @State list: SpeciesItem[] = [];

  aboutToAppear(): void {
    if (this.active === 2) {
      this.load();
    }
  }

  onRefresh(propName: string): void {
    if (this.active === 2) {
      this.load();
    }
  }

  load(): void {
    const base = SpeciesRepo.byGroup(this.group);
    const kw = this.keyword.trim().toLowerCase();
    if (kw === "") {
      this.list = base;
      return;
    }
    const filtered: SpeciesItem[] = [];
    for (let i = 0; i < base.length; i++) {
      const s = base[i];
      if (s.name.toLowerCase().includes(kw) || s.latin.toLowerCase().includes(kw)) {
        filtered.push(s);
      }
    }
    this.list = filtered;
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          Text("鱼类图鉴")
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor("#12222B")
            .width("100%")
          Text("共 " + SpeciesRepo.count() + " 条内置物种")
            .fontSize(12)
            .fontColor("#7A8A99")
            .width("100%")
            .margin({ top: 4 })

          Search({ value: this.keyword, placeholder: "搜索名称 / 学名 / 分组" })
            .width("100%")
            .height(40)
            .margin({ top: 10, bottom: 10 })
            .onChange((v: string) => {
              this.keyword = v;
              this.load();
            })

          Scroll() {
            Row() {
              Chip({
                label: "全部",
                selected: this.group === "",
                onTap: () => {
                  if (this.group !== "") {
                    this.group = "";
                    this.load();
                  }
                }
              })
              ForEach(Options.SPECIES_GROUPS, (g: string) => {
                Chip({
                  label: g,
                  selected: this.group === g,
                  onTap: () => {
                    if (this.group !== g) {
                      this.group = g;
                      this.load();
                    }
                  }
                })
              }, (g: string) => g)
            }
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width("100%")
          .margin({ bottom: 12 })

          Row() {
            Column() {
              Text("混养兼容检查")
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor("#12222B")
              Text("勾选多个物种，看能不能同缸")
                .fontSize(12)
                .fontColor("#7A8A99")
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            Text("→")
              .fontSize(18)
              .fontColor("#17A2B8")
          }
          .width("100%")
          .alignItems(VerticalAlign.Center)
          .backgroundColor("#FFFFFF")
          .borderRadius(12)
          .border({ width: 1, color: "#E3EDF1" })
          .padding(14)
          .margin({ bottom: 12 })
          .onClick(() => {
            router.pushUrl({ url: "pages/CompatPage" });
          })

          if (this.list.length === 0) {
            EmptyView({
              icon: "🔍",
              text: "没有找到匹配的物种",
              hint: "换个关键词或切换分组试试"
            })
          } else {
            Column() {
              ForEach(this.list, (s: SpeciesItem) => {
                SpeciesCard({
                  item: s,
                  onTap: () => {
                    router.pushUrl({ url: "pages/SpeciesDetail", params: { id: s.id } });
                  }
                })
              }, (s: SpeciesItem) => s.id)
            }
            .width("100%")
          }
        }
        .width("100%")
        .padding(14)
        .alignItems(HorizontalAlign.Start)
      }
      .width("100%")
      .height("100%")
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width("100%")
    .height("100%")
  }
}
