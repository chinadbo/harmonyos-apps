import router from "@ohos.router";
import { Site } from '../model/Site';
import { SITE_TYPES } from '../data/Options';
import { SiteDao } from '../db/SiteDao';
import { SiteCard } from '../components/SiteCard';
import { EmptyView } from '../components/EmptyView';

@Component
export struct SitesView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link @Watch("onRefreshTickChange") refreshTick: number;
  @State sites: Site[] = [];
  @State counts: number[] = [];
  @State filter: string = "全部";
  private filters: string[] = ["全部"].concat(SITE_TYPES);

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    if (this.active === 1) {
      this.load();
    }
  }

  onRefreshTickChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      const all: Site[] = await SiteDao.queryAll();
      const filtered: Site[] = [];
      for (let i = 0; i < all.length; i++) {
        const s: Site = all[i];
        if (this.filter === "全部" || s.siteType === this.filter) {
          filtered.push(s);
        }
      }
      const countArr: number[] = [];
      for (let i = 0; i < filtered.length; i++) {
        const c: number = await SiteDao.diveCount(filtered[i].id);
        countArr.push(c);
      }
      this.sites = filtered;
      this.counts = countArr;
    } catch (e) {
      console.error('SitesView.load failed', e);
    }
  }

  private countAt(index: number): number {
    if (index < 0 || index >= this.counts.length) {
      return 0;
    }
    return this.counts[index];
  }

  private siteKey(site: Site, index: number): string {
    return site.id.toString() + '_' + JSON.stringify(site) + '_' + this.countAt(index);
  }

  build() {
    Column() {
      Row() {
        Text("潜点库")
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
        Blank()
        Button("+")
          .type(ButtonType.Circle)
          .width(36)
          .height(36)
          .fontSize(18)
          .fontColor("#FFFFFF")
          .backgroundColor("#0E5C8A")
          .padding(0)
          .onClick(() => {
            router.pushUrl({ url: "pages/SiteEdit" });
          })
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Row() {
          ForEach(this.filters, (item: string) => {
            Text(item)
              .fontSize(12)
              .fontColor(this.filter === item ? "#FFFFFF" : "#7A8A99")
              .backgroundColor(this.filter === item ? "#0E5C8A" : "#FFFFFF")
              .borderRadius(14)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .margin({ right: 8 })
              .onClick(() => {
                this.filter = item;
                this.load();
              })
          }, (item: string) => item)
        }
        .alignItems(VerticalAlign.Center)
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width("100%")
      .height(36)
      .margin({ top: 10 })

      Scroll() {
        Column() {
          if (this.sites.length === 0) {
            EmptyView({ icon: "🗺️", text: "还没有潜点", hint: "把常去的潜点建个档案" })
          } else {
            ForEach(this.sites, (item: Site, index: number) => {
              Column() {
                SiteCard({ site: item, diveCount: this.countAt(index) })
              }
              .width("100%")
              .onClick(() => {
                router.pushUrl({ url: "pages/SiteEdit", params: { id: item.id } });
              })
            }, (item: Site, index: number) => this.siteKey(item, index))
          }
        }
        .width("100%")
        .padding({ bottom: 16 })
      }
      .layoutWeight(1)
      .width("100%")
      .margin({ top: 10 })
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width("100%")
    .height("100%")
    .padding(16)
    .backgroundColor("#F4F7FA")
  }
}
