import promptAction from '@ohos.promptAction';
import { Scheduler } from '../service/Scheduler';
import { MemberDao } from '../db/MemberDao';
import { Member } from '../model/Member';
import { DutyTask } from '../model/DutyTask';
import { DateUtil } from '../util/DateUtil';
import { MemberAvatar } from '../components/MemberAvatar';
import { EmptyView } from '../components/EmptyView';

@Component
export struct WeekView {
  @Prop @Watch('onActiveChange') active: boolean = false;
  onGoMember: () => void = () => {};

  @State loading: boolean = true;
  @State weekStart: string = DateUtil.weekStart(DateUtil.todayStr());
  @State members: Member[] = [];
  @State tasks: DutyTask[] = [];
  @State selectedMemberId: number = 0;
  @State selectedDate: string = '';

  private memberDao: MemberDao = new MemberDao();

  aboutToAppear(): void {
    if (this.active) {
      this.load();
    }
  }

  onActiveChange(propName: string): void {
    if (this.active) {
      this.load();
    }
  }

  private async load(): Promise<void> {
    try {
      this.members = await this.memberDao.queryAll();
      this.tasks = await Scheduler.weekTasks(this.weekStart);
    } catch (err) {
      console.error('WeekView load failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '排班加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private weekDates(): string[] {
    const dates: string[] = [];
    for (let i = 0; i < 7; i++) {
      dates.push(DateUtil.addDays(this.weekStart, i));
    }
    return dates;
  }

  private isCurrentWeek(): boolean {
    return this.weekStart === DateUtil.weekStart(DateUtil.todayStr());
  }

  private shiftWeek(weeks: number): void {
    this.weekStart = DateUtil.addDays(this.weekStart, weeks * 7);
    this.selectedDate = '';
    this.selectedMemberId = 0;
    this.load();
  }

  private backToThisWeek(): void {
    const cur: string = DateUtil.weekStart(DateUtil.todayStr());
    if (this.weekStart !== cur) {
      this.weekStart = cur;
      this.selectedDate = '';
      this.selectedMemberId = 0;
      this.load();
    }
  }

  private tasksOf(memberId: number, dateStr: string): DutyTask[] {
    const list: DutyTask[] = [];
    for (let i = 0; i < this.tasks.length; i++) {
      const t: DutyTask = this.tasks[i];
      if (t.assigneeId === memberId && t.dateStr === dateStr) {
        list.push(t);
      }
    }
    return list;
  }

  private allDone(memberId: number, dateStr: string): boolean {
    const list: DutyTask[] = this.tasksOf(memberId, dateStr);
    if (list.length === 0) {
      return false;
    }
    for (let i = 0; i < list.length; i++) {
      if (!list[i].done) {
        return false;
      }
    }
    return true;
  }

  private activeMembers(): Member[] {
    const list: Member[] = [];
    for (let i = 0; i < this.members.length; i++) {
      if (!this.members[i].offDuty) {
        list.push(this.members[i]);
      }
    }
    return list;
  }

  private selectedMember(): Member | null {
    for (let i = 0; i < this.members.length; i++) {
      if (this.members[i].id === this.selectedMemberId) {
        return this.members[i];
      }
    }
    return null;
  }

  private selectedName(): string {
    const m: Member | null = this.selectedMember();
    return m === null ? '' : m.name;
  }

  private selectedColor(): string {
    const m: Member | null = this.selectedMember();
    return m === null ? '#90A4AE' : m.colorHex;
  }

  private detailTasks(): DutyTask[] {
    if (this.selectedDate === '' || this.selectedMemberId === 0) {
      return [];
    }
    return this.tasksOf(this.selectedMemberId, this.selectedDate);
  }

  private selectCell(memberId: number, dateStr: string): void {
    this.selectedMemberId = memberId;
    this.selectedDate = dateStr;
  }

  private closeDetail(): void {
    this.selectedDate = '';
    this.selectedMemberId = 0;
  }

  private async doSwap(task: DutyTask, memberId: number): Promise<void> {
    if (task.done || task.skipped || task.assigneeId === memberId) {
      return;
    }
    try {
      await Scheduler.setOverride(task.dateStr, task.choreId, task.slot, memberId);
      this.selectedMemberId = memberId;
      promptAction.showToast({ message: '已换人' });
      await this.load();
    } catch (err) {
      console.error('WeekView doSwap failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '换人失败，请重试' });
    }
  }

  private statusText(task: DutyTask): string {
    if (task.done) {
      return '已完成';
    }
    if (task.skipped) {
      return '已跳过';
    }
    return '待完成';
  }

  private statusColor(task: DutyTask): string {
    if (task.done) {
      return '#3AAE7C';
    }
    if (task.skipped) {
      return '#8A979B';
    }
    return '#D98B10';
  }

  private statusBg(task: DutyTask): string {
    if (task.done) {
      return '#E5F4EC';
    }
    if (task.skipped) {
      return '#EDF1F1';
    }
    return '#FFF4E0';
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Row() {
          Column({ space: 3 }) {
            Text('排班总览')
              .fontSize(23)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2A2E')
            Text('成员 × 日期 · 点格子查看详情与换人')
              .fontSize(12)
              .fontColor('#7C8B8F')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          if (!this.isCurrentWeek()) {
            Text('回本周')
              .fontSize(12)
              .fontColor('#2E9B8A')
              .padding({ left: 10, right: 10, top: 6, bottom: 6 })
              .backgroundColor('#E7F4F1')
              .borderRadius(12)
              .onClick(() => {
                this.backToThisWeek();
              })
          }
        }
        .width('100%')

        Row() {
          Stack({ alignContent: Alignment.Center }) {
            Text('◀')
              .fontSize(12)
              .fontColor('#5B6B6F')
          }
          .width(34)
          .height(34)
          .backgroundColor(Color.White)
          .borderRadius(17)
          .onClick(() => {
            this.shiftWeek(-1);
          })

          Column({ space: 1 }) {
            Text(DateUtil.rangeLabel(this.weekStart, DateUtil.addDays(this.weekStart, 6)))
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2A2E')
            Text(this.isCurrentWeek() ? '本周' : '切换周次预览排班')
              .fontSize(10)
              .fontColor(this.isCurrentWeek() ? '#2E9B8A' : '#8A979B')
          }
          .layoutWeight(1)

          Stack({ alignContent: Alignment.Center }) {
            Text('▶')
              .fontSize(12)
              .fontColor('#5B6B6F')
          }
          .width(34)
          .height(34)
          .backgroundColor(Color.White)
          .borderRadius(17)
          .onClick(() => {
            this.shiftWeek(1);
          })
        }
        .width('100%')
        .padding({ left: 8, right: 8, top: 6, bottom: 6 })
        .backgroundColor('#FAFCFB')
        .borderRadius(18)

        if (this.loading) {
          Column({ space: 10 }) {
            LoadingProgress()
              .width(36)
              .height(36)
              .color('#2E9B8A')
            Text('正在生成排班预览…')
              .fontSize(12)
              .fontColor('#8A979B')
          }
          .width('100%')
          .padding({ top: 60 })
        } else if (this.members.length === 0) {
          EmptyView({
            icon: '📅',
            title: '还没有家庭成员',
            subtitle: '添加成员后，这里会按轮值规则自动生成一周排班矩阵',
            actionText: '去添加成员',
            onAction: () => {
              this.onGoMember();
            }
          })
        } else {
          Column({ space: 8 }) {
            // 表头：星期 + 日期
            Row() {
              Text('成员')
                .fontSize(11)
                .fontColor('#8A979B')
                .width(62)
              ForEach(this.weekDates(), (dateStr: string) => {
                Column({ space: 1 }) {
                  Text(DateUtil.weekdayShort(dateStr))
                    .fontSize(11)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(dateStr === DateUtil.todayStr() ? '#FFFFFF' : '#7C8B8F')
                  Text(DateUtil.shortDate(dateStr))
                    .fontSize(9)
                    .fontColor(dateStr === DateUtil.todayStr() ? '#E7F4F1' : '#A5B2B5')
                }
                .layoutWeight(1)
                .padding({ top: 5, bottom: 5 })
                .backgroundColor(dateStr === DateUtil.todayStr() ? '#2E9B8A' : Color.Transparent)
                .borderRadius(10)
              }, (dateStr: string): string => 'head_' + dateStr)
            }
            .width('100%')

            // 成员行
            ForEach(this.members, (m: Member) => {
              Row() {
                Row({ space: 5 }) {
                  MemberAvatar({ name: m.name, colorHex: m.colorHex, size: 26 })
                  Column({ space: 0 }) {
                    Text(m.name)
                      .fontSize(11)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(m.offDuty ? '#A5B2B5' : '#1F2A2E')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    if (m.offDuty) {
                      Text('免值')
                        .fontSize(9)
                        .fontColor('#C58A2A')
                    }
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                }
                .width(62)

                ForEach(this.weekDates(), (dateStr: string) => {
                  Stack({ alignContent: Alignment.Center }) {
                    if (this.tasksOf(m.id, dateStr).length === 0) {
                      Text('·')
                        .fontSize(16)
                        .fontColor('#D3DEDD')
                    } else {
                      Text(this.tasksOf(m.id, dateStr).length.toString())
                        .fontSize(12)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(this.allDone(m.id, dateStr) ? '#FFFFFF' : m.colorHex)
                    }
                  }
                  .width(30)
                  .height(30)
                  .layoutWeight(1)
                  .backgroundColor(this.tasksOf(m.id, dateStr).length === 0 ? Color.Transparent :
                    (this.allDone(m.id, dateStr) ? m.colorHex : '#EAF3F1'))
                  .borderRadius(15)
                  .border({
                    width: (this.selectedMemberId === m.id && this.selectedDate === dateStr) ? 2 : 0,
                    color: '#1F2A2E'
                  })
                  .onClick(() => {
                    this.selectCell(m.id, dateStr);
                  })
                }, (dateStr: string): string => 'cell_' + m.id.toString() + '_' + dateStr)
              }
              .width('100%')
              .height(44)
              .opacity(m.offDuty ? 0.72 : 1)
            }, (m: Member): string => 'row_' + m.id.toString() + '|' + m.name + '|' + (m.offDuty ? '0' : '1'))

            Row({ space: 4 }) {
              Text('数字 = 当天分给该成员的家务数，点格子看详情')
                .fontSize(10)
                .fontColor('#A5B2B5')
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
          }
          .width('100%')
          .padding(12)
          .backgroundColor(Color.White)
          .borderRadius(18)
          .shadow({ radius: 10, color: '#140E2A2A', offsetY: 2 })

          if (this.selectedDate !== '' && this.selectedMember() !== null) {
            Column({ space: 10 }) {
              Row({ space: 8 }) {
                MemberAvatar({
                  name: this.selectedName(),
                  colorHex: this.selectedColor(),
                  size: 30
                })
                Column({ space: 1 }) {
                  Text(this.selectedName() + ' · ' +
                    DateUtil.monthDayLabel(this.selectedDate) + ' ' + DateUtil.weekdayLabel(this.selectedDate))
                    .fontSize(15)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1F2A2E')
                  Text('当日家务 ' + this.detailTasks().length.toString() + ' 项')
                    .fontSize(11)
                    .fontColor('#8A979B')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text('✕')
                  .fontSize(14)
                  .fontColor('#8A979B')
                  .padding(6)
                  .onClick(() => {
                    this.closeDetail();
                  })
              }
              .width('100%')

              if (this.detailTasks().length === 0) {
                Text('这一格没有分配到家务')
                  .fontSize(12)
                  .fontColor('#8A979B')
                  .width('100%')
                  .padding({ top: 8, bottom: 8 })
              } else {
                ForEach(this.detailTasks(), (task: DutyTask) => {
                  Column({ space: 8 }) {
                    Row({ space: 8 }) {
                      Text(task.icon)
                        .fontSize(18)
                      Column({ space: 1 }) {
                        Text(task.title)
                          .fontSize(14)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#1F2A2E')
                        Text(task.dueInfo)
                          .fontSize(11)
                          .fontColor('#9AA8AB')
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)

                      Text(this.statusText(task))
                        .fontSize(11)
                        .fontColor(this.statusColor(task))
                        .backgroundColor(this.statusBg(task))
                        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                        .borderRadius(10)
                    }
                    .width('100%')

                    if (!task.done && !task.skipped) {
                      Flex({ wrap: FlexWrap.Wrap, alignItems: ItemAlign.Center }) {
                        ForEach(this.activeMembers(), (m: Member) => {
                          Row({ space: 4 }) {
                            MemberAvatar({ name: m.name, colorHex: m.colorHex, size: 18 })
                            Text(m.name)
                              .fontSize(11)
                              .fontColor(m.id === task.assigneeId ? '#2E9B8A' : '#5B6B6F')
                          }
                          .padding({ left: 6, right: 8, top: 4, bottom: 4 })
                          .margin({ right: 6, bottom: 4 })
                          .backgroundColor(m.id === task.assigneeId ? '#E7F4F1' : '#F3F6F6')
                          .borderRadius(12)
                          .border({ width: m.id === task.assigneeId ? 1 : 0, color: '#2E9B8A' })
                          .onClick(() => {
                            this.doSwap(task, m.id);
                          })
                        }, (m: Member): string => 'chip_' + task.key + '_' + m.id.toString() + '_' + m.name)
                      }
                      .width('100%')
                    }
                  }
                  .width('100%')
                  .padding(10)
                  .backgroundColor('#F8FBFA')
                  .borderRadius(14)
                }, (task: DutyTask): string => 'detail_' + task.key + '|' + (task.done ? '1' : '0') + '|' +
                  task.assigneeId.toString())
              }
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(18)
            .shadow({ radius: 10, color: '#140E2A2A', offsetY: 2 })
          }
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F7F6')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
