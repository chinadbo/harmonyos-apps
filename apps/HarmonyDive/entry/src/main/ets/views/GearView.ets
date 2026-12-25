import router from "@ohos.router";
import { Gear } from '../model/Gear';
import { GEAR_CATEGORIES } from '../data/Options';
import { GearDao } from '../db/GearDao';
import { DiveCalc } from '../util/DiveCalc';
import { GearRow } from '../components/GearRow';
import { EmptyView } from '../components/EmptyView';

@Component
export struct GearView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link @Watch("onRefreshTickChange") refreshTick: number;
  @State gears: Gear[] = [];
  @State days: number[] = [];
  @State filter: string = "全部";
  private filters: string[] = ["全部"].concat(GEAR_CATEGORIES);

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    if (this.active === 3) {
      this.load();
    }
  }

  onRefreshTickChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      const all: Gear[] = await GearDao.queryAll();
      const filtered: Gear[] = [];
      for (let i = 0; i < all.length; i++) {
        const g: Gear = all[i];
        if (this.filter === "全部" || g.category === this.filter) {
          filtered.push(g);
        }
      }
      const dayArr: number[] = [];
      for (let i = 0; i < filtered.length; i++) {
        const d: number = DiveCalc.serviceDaysLeft(filtered[i].lastService, filtered[i].serviceInterval);
        dayArr.push(d);
      }
      this.gears = filtered;
      this.days = dayArr;
    } catch (e) {
      console.error('GearView.load failed', e);
    }
  }

  private daysAt(index: number): number {
    if (index < 0 || index >= this.days.length) {
      return 9999;
    }
    return this.days[index];
  }

  private gearKey(gear: Gear, index: number): string {
    return gear.id.toString() + '_' + JSON.stringify(gear) + '_' + this.daysAt(index);
  }

  build() {
    Column() {
      Row() {
        Text("装备")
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
            router.pushUrl({ url: "pages/GearEdit" });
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
          if (this.gears.length === 0) {
            EmptyView({ icon: "🎒", text: "还没有装备", hint: "记录装备保养周期，到期有提醒" })
          } else {
            ForEach(this.gears, (item: Gear, index: number) => {
              Column() {
                GearRow({ gear: item, daysLeft: this.daysAt(index) })
              }
              .width("100%")
              .onClick(() => {
                router.pushUrl({ url: "pages/GearEdit", params: { id: item.id } });
              })
            }, (item: Gear, index: number) => this.gearKey(item, index))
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
