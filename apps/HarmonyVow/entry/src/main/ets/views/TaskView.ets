import promptAction from '@ohos.promptAction';
import { TaskDao } from '../db/TaskDao';
import { PrepTask } from '../model/PrepTask';
import { STAGE_LABELS } from '../model/Enums';
import { EmptyState } from '../components/EmptyState';

const STAGES: number[] = [0, 1, 2, 3, 4];

function taskKey(t: PrepTask): string {
  return t.id.toString() + '|' + t.title + '|' + t.stage.toString() + '|' + t.done.toString() +
    '|' + t.dueDate + '|' + t.custom.toString() + '|' + t.note;
}

function stageColor(stage: number): string {
  if (stage === 0) {
    return '#8E8FFA';
  }
  if (stage === 1) {
    return '#5BB4E5';
  }
  if (stage === 2) {
    return '#E8B23A';
  }
  if (stage === 3) {
    return '#FF9F68';
  }
  return '#FF6B8A';
}

function stageBg(stage: number): string {
  if (stage === 0) {
    return '#F0F0FF';
  }
  if (stage === 1) {
    return '#EAF6FD';
  }
  if (stage === 2) {
    return '#FFF6DE';
  }
  if (stage === 3) {
    return '#FFF0E6';
  }
  return '#FFF0F4';
}

@Component
export struct TaskView {
  @Prop @Watch('onTickChange') tick: number = 0;
  @State loading: boolean = true;
  @State tasks: PrepTask[] = [];
  @State collapsed: boolean[] = [false, false, false, false, false];

  private dao: TaskDao = new TaskDao();
  private addDialog: CustomDialogController = new CustomDialogController({
    builder: TaskEditDialog({
      onSave: (t: PrepTask): void => {
        this.createTask(t);
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    this.refresh();
  }

  onTickChange(propName: string): void {
    this.refresh();
  }

  private async refresh(): Promise<void> {
    try {
      const list: PrepTask[] = await this.dao.queryAll();
      this.tasks = list;
    } catch (err) {
      console.error('Task refresh failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '任务数据加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private doneCount(): number {
    let count: number = 0;
    for (let i = 0; i < this.tasks.length; i++) {
      if (this.tasks[i].done === 1) {
        count++;
      }
    }
    return count;
  }

  private tasksOfStage(stage: number): PrepTask[] {
    const list: PrepTask[] = [];
    for (let i = 0; i < this.tasks.length; i++) {
      if (this.tasks[i].stage === stage) {
        list.push(this.tasks[i]);
      }
    }
    return list;
  }

  private doneOfStage(stage: number): number {
    let count: number = 0;
    for (let i = 0; i < this.tasks.length; i++) {
      if (this.tasks[i].stage === stage && this.tasks[i].done === 1) {
        count++;
      }
    }
    return count;
  }

  private toggleCollapse(stage: number): void {
    const next: boolean[] = this.collapsed.slice();
    next[stage] = !next[stage];
    this.collapsed = next;
  }

  private async toggleTask(t: PrepTask): Promise<void> {
    try {
      await this.dao.updateDone(t.id, t.done === 1 ? 0 : 1);
      await this.refresh();
    } catch (err) {
      console.error('toggle task failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '更新任务状态失败' });
    }
  }

  private openAdd(): void {
    this.addDialog = new CustomDialogController({
      builder: TaskEditDialog({
        onSave: (t: PrepTask): void => {
          this.createTask(t);
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.addDialog.open();
  }

  private async createTask(t: PrepTask): Promise<void> {
    try {
      await this.dao.insert(t);
      promptAction.showToast({ message: '已添加自定义任务' });
      await this.refresh();
    } catch (err) {
      console.error('create task failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '添加任务失败' });
    }
  }

  private confirmDelete(t: PrepTask): void {
    AlertDialog.show({
      title: '删除任务',
      message: '确定删除「' + t.title + '」吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.removeTask(t.id);
        }
      }
    });
  }

  private async removeTask(id: number): Promise<void> {
    try {
      await this.dao.delete(id);
      promptAction.showToast({ message: '已删除' });
      await this.refresh();
    } catch (err) {
      console.error('delete task failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '删除失败' });
    }
  }

  build() {
    Column() {
      Row() {
        Column({ space: 2 }) {
          Text('筹备任务')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2C2C31')
          Text('已完成 ' + this.doneCount().toString() + ' / ' + this.tasks.length.toString() + ' 项')
            .fontSize(12)
            .fontColor('#9A9AA2')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Button('+ 自定义')
          .type(ButtonType.Capsule)
          .fontSize(13)
          .fontColor(Color.White)
          .backgroundColor('#FF6B8A')
          .height(36)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            this.openAdd();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      Scroll() {
        Column({ space: 12 }) {
          Column({ space: 8 }) {
            Row() {
              Text('总进度')
                .fontSize(12)
                .fontColor('#7A7A82')
              Blank()
              Text(this.tasks.length > 0 ? Math.round(this.doneCount() / this.tasks.length * 100).toString() + '%' : '0%')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FF6B8A')
            }
            .width('100%')
            Progress({
              value: this.doneCount(),
              total: this.tasks.length > 0 ? this.tasks.length : 1,
              type: ProgressType.Linear
            })
              .width('100%')
              .height(8)
              .color('#FF6B8A')
              .backgroundColor('#F3E9EC')
              .style({ strokeWidth: 8 })
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({ radius: 12, color: '#14000000', offsetY: 4 })

          if (this.loading) {
            Column({ space: 10 }) {
              LoadingProgress().width(36).height(36).color('#FF6B8A')
              Text('正在加载任务清单…').fontSize(12).fontColor('#9A9AA2')
            }
            .width('100%')
            .padding({ top: 50, bottom: 50 })
          } else if (this.tasks.length === 0) {
            EmptyState({
              icon: '✅',
              title: '还没有筹备任务',
              desc: '添加自定义任务，让筹备更有条理',
              actionText: '添加自定义任务',
              onAction: () => {
                this.openAdd();
              }
            })
          } else {
            ForEach(STAGES, (stage: number) => {
              Column() {
                Row({ space: 8 }) {
                  Text(STAGE_LABELS[stage])
                    .fontSize(11)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(stageColor(stage))
                    .backgroundColor(stageBg(stage))
                    .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                    .borderRadius(9)
                  Text(this.doneOfStage(stage).toString() + '/' + this.tasksOfStage(stage).length.toString())
                    .fontSize(11)
                    .fontColor('#9A9AA2')
                    .layoutWeight(1)
                  Text(this.collapsed[stage] ? '展开' : '收起')
                    .fontSize(11)
                    .fontColor('#9A9AA2')
                  Text(this.collapsed[stage] ? '▸' : '▾')
                    .fontSize(12)
                    .fontColor('#B0B0B8')
                }
                .width('100%')
                .padding({ left: 12, right: 12, top: 12, bottom: 12 })
                .onClick(() => {
                  this.toggleCollapse(stage);
                })

                if (!this.collapsed[stage]) {
                  Divider().color('#F5EEF0')
                  if (this.tasksOfStage(stage).length === 0) {
                    Text('这个阶段暂时没有任务')
                      .fontSize(11)
                      .fontColor('#B0B0B8')
                      .width('100%')
                      .textAlign(TextAlign.Center)
                      .padding({ top: 14, bottom: 14 })
                  } else {
                    ForEach(this.tasksOfStage(stage), (t: PrepTask) => {
                      Row({ space: 10 }) {
                        Text(t.done === 1 ? '✓' : '')
                          .width(24)
                          .height(24)
                          .borderRadius(12)
                          .border({ width: 1.5, color: t.done === 1 ? '#FF6B8A' : '#D9D9DF' })
                          .backgroundColor(t.done === 1 ? '#FF6B8A' : Color.White)
                          .fontSize(13)
                          .fontColor(Color.White)
                          .textAlign(TextAlign.Center)
                          .onClick(() => {
                            this.toggleTask(t);
                          })
                        Column({ space: 2 }) {
                          Text(t.title)
                            .fontSize(14)
                            .fontColor(t.done === 1 ? '#A8A8B0' : '#2C2C31')
                            .decoration({
                              type: t.done === 1 ? TextDecorationType.LineThrough : TextDecorationType.None,
                              color: '#A8A8B0'
                            })
                            .maxLines(2)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                          Row({ space: 6 }) {
                            if (t.custom === 1) {
                              Text('自定义')
                                .fontSize(9)
                                .fontColor('#8E8FFA')
                                .backgroundColor('#F0F0FF')
                                .padding({ left: 6, right: 6, top: 1, bottom: 1 })
                                .borderRadius(6)
                            }
                            if (t.dueDate !== '') {
                              Text('截止 ' + t.dueDate)
                                .fontSize(10)
                                .fontColor('#A0A0A8')
                            }
                          }
                        }
                        .alignItems(HorizontalAlign.Start)
                        .layoutWeight(1)
                        if (t.custom === 1) {
                          Text('删除')
                            .fontSize(11)
                            .fontColor('#E5484D')
                            .padding({ left: 6, right: 4, top: 4, bottom: 4 })
                            .onClick(() => {
                              this.confirmDelete(t);
                            })
                        }
                      }
                      .width('100%')
                      .padding({ left: 12, right: 12, top: 11, bottom: 11 })
                      .alignItems(VerticalAlign.Center)
                      if (t !== this.tasksOfStage(stage)[this.tasksOfStage(stage).length - 1]) {
                        Divider().color('#F8F3F5').margin({ left: 46 })
                      }
                    }, (t: PrepTask) => taskKey(t))
                  }
                }
              }
              .width('100%')
              .backgroundColor(Color.White)
              .borderRadius(16)
              .shadow({ radius: 12, color: '#14000000', offsetY: 4 })
            }, (stage: number) => stage.toString())
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 24 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F9')
  }
}

@CustomDialog
struct TaskEditDialog {
  controller: CustomDialogController;
  onSave: (t: PrepTask) => void = () => {
  };
  @State title: string = '';
  @State stage: number = 0;
  @State dueDate: string = '';
  @State note: string = '';

  private submit(): void {
    if (this.title.trim() === '') {
      promptAction.showToast({ message: '请填写任务标题' });
      return;
    }
    const t: PrepTask = new PrepTask();
    t.title = this.title.trim();
    t.stage = this.stage;
    t.done = 0;
    t.dueDate = this.dueDate.trim();
    t.note = this.note.trim();
    t.custom = 1;
    this.onSave(t);
    this.controller.close();
  }

  build() {
    Column({ space: 12 }) {
      Text('新增自定义任务')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C2C31')
        .width('100%')

      Scroll() {
        Column({ space: 12 }) {
          Column({ space: 6 }) {
            Text('任务标题').fontSize(12).fontColor('#8A8A92').width('100%')
            TextInput({ text: this.title, placeholder: '需要做什么？' })
              .height(42)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.title = v;
              })
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('所属阶段').fontSize(12).fontColor('#8A8A92').width('100%')
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(STAGES, (stage: number) => {
                Text(STAGE_LABELS[stage])
                  .fontSize(12)
                  .fontColor(this.stage === stage ? Color.White : '#6E6E76')
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .backgroundColor(this.stage === stage ? '#FF6B8A' : '#F7F3F4')
                  .borderRadius(14)
                  .margin({ right: 8, bottom: 8 })
                  .onClick(() => {
                    this.stage = stage;
                  })
              }, (stage: number) => stage.toString())
            }
            .width('100%')
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('截止日期').fontSize(12).fontColor('#8A8A92').width('100%')
            TextInput({ text: this.dueDate, placeholder: '如 2027-05-20，可留空' })
              .height(42)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.dueDate = v;
              })
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('备注').fontSize(12).fontColor('#8A8A92').width('100%')
            TextArea({ text: this.note, placeholder: '补充说明（选填）' })
              .height(66)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.note = v;
              })
          }
          .width('100%')
        }
        .width('100%')
      }
      .width('100%')
      .constraintSize({ maxHeight: 420 })
      .scrollBar(BarState.Off)

      Row({ space: 12 }) {
        Button('取消')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#F2EAEC')
          .fontColor('#55555C')
          .onClick(() => {
            this.controller.close();
          })
        Button('添加')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#FF6B8A')
          .fontColor(Color.White)
          .onClick(() => {
            this.submit();
          })
      }
      .width('100%')
    }
    .width('90%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(18)
  }
}
