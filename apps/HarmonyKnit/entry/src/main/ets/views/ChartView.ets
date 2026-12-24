import router from "@ohos.router";
import { Project } from "../model/Project";
import { ProjectDao } from "../db/ProjectDao";
import { EmptyView } from "../components/EmptyView";

@Component
export struct ChartView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link refreshTick: number;
  @State projects: Project[] = [];

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    const all: Project[] = await ProjectDao.queryAll();
    const active: Project[] = [];
    for (let i = 0; i < all.length; i++) {
      if (all[i].status === "进行中") {
        active.push(all[i]);
      }
    }
    this.projects = active.length > 0 ? active : all;
  }

  build() {
    Column() {
      Text("图解")
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1B1F24')
        .width('100%')
      Text("20×20 网格 · 符号画笔")
        .fontSize(13)
        .fontColor('#7A828C')
        .width('100%')
        .margin({ top: 4 })

      if (this.projects.length === 0) {
        EmptyView({ icon: "🗺️", text: "还没有项目", hint: "先到项目页新增项目" })
      } else {
        Scroll() {
          Column() {
            ForEach(this.projects, (item: Project) => {
              Column() {
                Row() {
                  Text(item.name)
                    .fontSize(15)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1B1F24')
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(item.craftType)
                    .fontSize(12)
                    .fontColor('#7A828C')
                    .margin({ left: 8 })
                }
                .width('100%')

                Text("点击编辑图解")
                  .fontSize(13)
                  .fontColor('#7A828C')
                  .width('100%')
                  .margin({ top: 10 })

                Row() {
                  Button("编辑图解")
                    .fontSize(13)
                    .fontColor('#FFFFFF')
                    .backgroundColor('#7A4E2D')
                    .height(34)
                    .onClick(() => {
                      router.pushUrl({ url: "pages/ChartEdit", params: { id: item.id } });
                    })
                }
                .width('100%')
                .justifyContent(FlexAlign.End)
                .margin({ top: 10 })
              }
              .width('100%')
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .padding(14)
              .margin({ bottom: 12 })
            }, (item: Project) => item.id.toString())
          }
          .width('100%')
          .padding({ top: 12, bottom: 16 })
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F4EF')
    .padding({ left: 16, right: 16, top: 12 })
  }
}
