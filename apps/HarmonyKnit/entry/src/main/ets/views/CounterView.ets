import vibrator from "@ohos.vibrator";
import { BusinessError } from "@ohos.base";
import { Project } from "../model/Project";
import { ProjectDao } from "../db/ProjectDao";
import { CounterService, SectionInfo } from "../service/CounterService";
import { GaugeService } from "../service/GaugeService";
import { ProgressRing } from "../components/ProgressRing";
import { EmptyView } from "../components/EmptyView";

const STEP_OPTIONS: number[] = [1, 2, 5, 10];

@Component
export struct CounterView {
  @Prop @Watch("onActiveChange") active: number = 0;
  @Link refreshTick: number;
  @State projects: Project[] = [];
  @State current: Project | null = null;
  @State rows: number = 0;
  @StorageLink("knit_step") step: number = 1;
  @State todayRows: number = 0;
  @State section: SectionInfo | null = null;
  @State showPicker: boolean = false;
  @StorageLink("knit_vibrate") vibrate: boolean = true;

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(propName: string): void {
    this.load();
  }

  async load(): Promise<void> {
    const all: Project[] = await ProjectDao.queryAll();
    this.projects = all;
    const prevCurrent: Project | null = this.current;
    let picked: Project | null = null;
    if (prevCurrent !== null) {
      for (let i = 0; i < all.length; i++) {
        if (all[i].id === prevCurrent.id) {
          picked = all[i];
          break;
        }
      }
    }
    if (picked === null) {
      for (let i = 0; i < all.length; i++) {
        if (all[i].status === "进行中") {
          picked = all[i];
          break;
        }
      }
    }
    if (picked === null && all.length > 0) {
      picked = all[0];
    }
    this.current = picked;
    if (picked === null) {
      this.rows = 0;
      this.todayRows = 0;
      this.section = null;
      return;
    }
    this.rows = picked.currentRows;
    this.todayRows = await CounterService.rowsToday(picked.id);
    this.section = CounterService.sectionInfo(picked, picked.currentRows);
  }

  choose(p: Project): void {
    this.current = p;
    this.showPicker = false;
    this.load();
  }

  currentName(): string {
    const cur: Project | null = this.current;
    return cur === null ? "未选择项目" : cur.name;
  }

  isCurrent(id: number): boolean {
    const cur: Project | null = this.current;
    return cur !== null && cur.id === id;
  }

  ringPercent(): number {
    const cur: Project | null = this.current;
    if (cur === null) {
      return 0;
    }
    return GaugeService.progressPercent(this.rows, cur.targetRows);
  }

  sectionText(): string {
    const cur: Project | null = this.current;
    const info: SectionInfo | null = this.section;
    if (cur === null || info === null || cur.sectionGoal <= 0) {
      return "";
    }
    return "花样 " + (info.repeatIndex + 1) + "/" + info.totalRepeats +
      " · 本段第 " + info.offset + " 行 · 还差 " + info.remainInSection + " 行";
  }

  doVibrate(): void {
    if (!this.vibrate) {
      return;
    }
    try {
      vibrator.startVibration({ type: "time", duration: 10 }, { id: 0, usage: "unknown" })
        .catch((err: BusinessError) => {
          console.error("[CounterView] vibrate failed: " + err.message);
        });
    } catch (e) {
      const err = e as BusinessError;
      console.error("[CounterView] vibrate failed: " + err.message);
    }
  }

  async apply(delta: number): Promise<void> {
    const cur: Project | null = this.current;
    if (cur === null) {
      return;
    }
    const newRows: number = await CounterService.apply(cur.id, delta);
    if (newRows < 0) {
      return;
    }
    this.rows = newRows;
    cur.currentRows = newRows;
    this.section = CounterService.sectionInfo(cur, newRows);
    this.todayRows = await CounterService.rowsToday(cur.id);
    this.doVibrate();
  }

  async undoLast(): Promise<void> {
    const cur: Project | null = this.current;
    if (cur === null) {
      return;
    }
    const prev: number = await CounterService.undo(cur.id);
    if (prev < 0) {
      return;
    }
    this.rows = prev;
    cur.currentRows = prev;
    this.section = CounterService.sectionInfo(cur, prev);
    this.todayRows = await CounterService.rowsToday(cur.id);
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Text("计数")
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
          Blank()
          Text(this.currentName())
            .fontSize(13)
            .fontColor('#7A828C')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .constraintSize({ maxWidth: 180 })
            .padding(6)
            .onClick(() => {
              this.showPicker = true;
            })
        }
        .width('100%')
        .height(40)

        if (this.current === null) {
          EmptyView({ icon: "🧵", text: "还没有进行中的项目", hint: "先到项目页新增" })
        } else {
          Scroll() {
            Column() {
              ProgressRing({
                percent: this.ringPercent(),
                valueText: this.rows.toString(),
                label: "第 " + this.rows + " 行",
                size: 200
              })

              if (this.sectionText() !== "") {
                Text(this.sectionText())
                  .fontSize(13)
                  .fontColor('#7A828C')
                  .margin({ top: 8 })
              }

              Row() {
                ForEach(STEP_OPTIONS, (item: number) => {
                  Text(item.toString())
                    .fontSize(13)
                    .fontColor(this.step === item ? '#FFFFFF' : '#7A828C')
                    .backgroundColor(this.step === item ? '#7A4E2D' : '#FFFFFF')
                    .borderRadius(14)
                    .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                    .margin({ right: 8 })
                    .onClick(() => {
                      this.step = item;
                    })
                }, (item: number) => item.toString())
              }
              .margin({ top: 16 })

              Row() {
                Button("−" + this.step)
                  .fontSize(18)
                  .fontColor('#7A4E2D')
                  .backgroundColor('#FFFFFF')
                  .height(44)
                  .layoutWeight(1)
                  .margin({ right: 12 })
                  .onClick(() => {
                    this.apply(-this.step);
                  })
                Button("+" + this.step)
                  .fontSize(18)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#7A4E2D')
                  .height(44)
                  .layoutWeight(1.6)
                  .onClick(() => {
                    this.apply(this.step);
                  })
              }
              .width('100%')
              .margin({ top: 16 })

              Button("撤销上一笔")
                .fontSize(14)
                .fontColor('#7A4E2D')
                .backgroundColor('#FFFFFF')
                .height(40)
                .width('100%')
                .margin({ top: 12 })
                .onClick(() => {
                  this.undoLast();
                })

              Text("今日累计 " + this.todayRows + " 行")
                .fontSize(13)
                .fontColor('#7A828C')
                .margin({ top: 14 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
            .padding({ top: 8, bottom: 16 })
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

      if (this.showPicker) {
        Column() {
          Blank()
            .width('100%')
            .layoutWeight(1)
            .onClick(() => {
              this.showPicker = false;
            })
          Column() {
            Text("选择项目")
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .width('100%')
              .margin({ bottom: 8 })
            Scroll() {
              Column() {
                ForEach(this.projects, (item: Project) => {
                  Row() {
                    Text(item.name)
                      .fontSize(14)
                      .fontColor(this.isCurrent(item.id) ? '#7A4E2D' : '#1B1F24')
                      .layoutWeight(1)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(item.status)
                      .fontSize(12)
                      .fontColor('#7A828C')
                      .margin({ left: 8 })
                  }
                  .width('100%')
                  .padding({ top: 12, bottom: 12 })
                  .onClick(() => {
                    this.choose(item);
                  })
                }, (item: Project) => item.id.toString())
              }
              .width('100%')
            }
            .width('100%')
            .constraintSize({ maxHeight: 360 })
            .scrollBar(BarState.Off)
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius({ topLeft: 16, topRight: 16 })
          .padding(16)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.4)')
      }
    }
    .width('100%')
    .height('100%')
  }
}
