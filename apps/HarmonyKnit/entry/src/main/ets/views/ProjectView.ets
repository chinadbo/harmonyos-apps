import router from "@ohos.router";
import { Project } from "../model/Project";
import { ProjectDao } from "../db/ProjectDao";
import { ProjectCard } from "../components/ProjectCard";
import { EmptyView } from "../components/EmptyView";

const STATUS_FILTERS: string[] = ["全部", "进行中", "计划", "已完成", "搁置"];

@Component
export struct ProjectView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link refreshTick: number;
  @State projects: Project[] = [];
  @State kw: string = "";
  @State filter: string = "全部";

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    const all: Project[] = await ProjectDao.queryAll();
    const result: Project[] = [];
    const key: string = this.kw.trim();
    for (let i = 0; i < all.length; i++) {
      const p: Project = all[i];
      if (this.filter !== "全部" && p.status !== this.filter) {
        continue;
      }
      if (key !== "" && p.name.indexOf(key) < 0) {
        continue;
      }
      result.push(p);
    }
    this.projects = result;
  }

  build() {
    Column() {
      Row() {
        Text("项目")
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
            router.pushUrl({ url: "pages/ProjectEdit" });
          })
      }
      .width('100%')
      .height(40)

      Row() {
        ForEach(STATUS_FILTERS, (item: string) => {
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
      .width('100%')
      .margin({ top: 12 })

      TextInput({ placeholder: "搜索项目名称", text: this.kw })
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

      Scroll() {
        Column() {
          if (this.projects.length === 0) {
            EmptyView({ icon: "🧶", text: "还没有项目", hint: "点右上角新增第一个编织项目" })
          } else {
            ForEach(this.projects, (item: Project) => {
              Column() {
                ProjectCard({ project: item })
              }
              .width('100%')
              .onClick(() => {
                router.pushUrl({ url: "pages/ProjectDetail", params: { id: item.id } });
              })
            }, (item: Project) => item.id.toString())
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
