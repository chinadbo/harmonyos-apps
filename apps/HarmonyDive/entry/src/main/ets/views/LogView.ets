import router from "@ohos.router";
import { Dive } from '../model/Dive';
import { DIVE_FILTERS } from '../data/Options';
import { DiveDao } from '../db/DiveDao';
import { DiveService } from '../service/DiveService';
import { DiveCard } from '../components/DiveCard';
import { EmptyView } from '../components/EmptyView';

@Component
export struct LogView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link @Watch("onRefreshTickChange") refreshTick: number;
  @State dives: Dive[] = [];
  @State kw: string = "";
  @State filter: string = "全部";
  @State totalCount: number = 0;
  @State totalMinutes: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    if (this.active === 0) {
      this.load();
    }
  }

  onRefreshTickChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      const list: Dive[] = await DiveService.listByFilter(this.filter, this.kw);
      const count: number = await DiveDao.countAll();
      const minutes: number = await DiveDao.totalDuration();
      this.dives = list;
      this.totalCount = count;
      this.totalMinutes = minutes;
    } catch (e) {
      console.error('LogView.load failed', e);
    }
  }

  private diveKey(dive: Dive): string {
    return dive.id.toString() + '_' + JSON.stringify(dive);
  }

  build() {
    Column() {
      Row() {
        Text("潜水日志")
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
            router.pushUrl({ url: "pages/DiveEdit" });
          })
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)

      Row() {
        Text("共 " + this.totalCount + " 潜")
          .fontSize(12)
          .fontColor("#7A8A99")
        Text(" · 总时长 " + this.totalMinutes + " 分钟")
          .fontSize(12)
          .fontColor("#7A8A99")
      }
      .width("100%")
      .margin({ top: 6 })

      Row() {
        ForEach(DIVE_FILTERS, (item: string) => {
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
      .width("100%")
      .margin({ top: 10 })

      TextInput({ placeholder: "搜索潜点 / 潜伴 / 备注" })
        .fontSize(13)
        .fontColor("#16232E")
        .placeholderColor("#7A8A99")
        .backgroundColor("#FFFFFF")
        .borderRadius(10)
        .height(40)
        .margin({ top: 10 })
        .onChange((v: string) => {
          this.kw = v;
          this.load();
        })

      Scroll() {
        Column() {
          if (this.dives.length === 0) {
            EmptyView({ icon: "🤿", text: "还没有潜水记录", hint: "点右上角 + 记录第一次下潜" })
          } else {
            ForEach(this.dives, (item: Dive) => {
              Column() {
                DiveCard({ dive: item })
              }
              .width("100%")
              .onClick(() => {
                router.pushUrl({ url: "pages/DiveDetail", params: { id: item.id } });
              })
            }, (item: Dive) => this.diveKey(item))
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
