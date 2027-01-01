import router from "@ohos.router";
import { Tank } from '../model/Tank';
import { TankBrief, AquaService } from '../service/AquaService';
import { TankDao } from '../db/TankDao';
import { TankCard } from '../components/TankCard';
import { EmptyView } from '../components/EmptyView';

@Component
export struct TankView {
  @Prop active: number = 0;
  @Prop @Watch("onRefresh") refreshTick: number = 0;
  @State briefs: TankBrief[] = [];
  @State loaded: boolean = false;
  @State todoCount: number = 0;

  aboutToAppear(): void {
    if (this.active === 0) {
      this.load();
    }
  }

  onRefresh(propName: string): void {
    if (this.active === 0) {
      this.load();
    }
  }

  async load(): Promise<void> {
    const tanks: Tank[] = await TankDao.list();
    this.briefs = await AquaService.buildBriefs(tanks);
    let todo = 0;
    for (let i = 0; i < this.briefs.length; i++) {
      todo += this.briefs[i].todoCount;
    }
    this.todoCount = todo;
    this.loaded = true;
  }

  private todoLines(): string[] {
    const lines: string[] = [];
    for (let i = 0; i < this.briefs.length; i++) {
      const b = this.briefs[i];
      if (b.todoCount > 0 && b.todoText !== "" && lines.length < 4) {
        lines.push(b.tank.name + "：" + b.todoText);
      }
    }
    return lines;
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          Row() {
            Text("我的鱼缸")
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor("#12222B")
              .layoutWeight(1)
            Text("+ 新建")
              .fontSize(14)
              .fontColor("#17A2B8")
              .padding({ left: 8, right: 4, top: 4, bottom: 4 })
              .onClick(() => {
                router.pushUrl({ url: "pages/TankEdit" });
              })
          }
          .width("100%")
          .alignItems(VerticalAlign.Center)
          .margin({ bottom: 12 })

          if (this.todoCount > 0) {
            Column() {
              Text("待办 " + this.todoCount + " 项")
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor("#D98C1F")
                .width("100%")
              ForEach(this.todoLines(), (line: string, idx: number) => {
                Text("· " + line)
                  .fontSize(12)
                  .fontColor("#12222B")
                  .width("100%")
                  .margin({ top: idx === 0 ? 6 : 4 })
              }, (line: string, idx: number) => idx + "_" + line)
              Text("点击鱼缸查看详情")
                .fontSize(11)
                .fontColor("#A0AEB8")
                .width("100%")
                .margin({ top: 8 })
            }
            .width("100%")
            .backgroundColor("#FFF7E6")
            .borderRadius(12)
            .padding(14)
            .alignItems(HorizontalAlign.Start)
            .margin({ bottom: 12 })
          }

          if (this.loaded && this.briefs.length === 0) {
            EmptyView({
              icon: "🐠",
              text: "还没有鱼缸",
              hint: "点右上角新建，先把缸的容量和类型记下来"
            })
          } else {
            ForEach(this.briefs, (item: TankBrief) => {
              TankCard({
                brief: item,
                onTap: () => {
                  router.pushUrl({ url: "pages/TankDetail", params: { id: item.tank.id } });
                }
              })
            }, (item: TankBrief) => item.tank.id + "_" + item.tank.name + "_" + item.tank.type + "_" +
            item.lastScore + "_" + item.todoCount)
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
