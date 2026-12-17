import promptAction from '@ohos.promptAction';
import { BusinessError } from '@ohos.base';
import { Job } from '../model/Job';
import { StageLog } from '../model/StageLog';
import { JobStage, Priority, JOB_STAGE_LABELS, PRIORITY_LABELS, JOB_SOURCES, STAGE_COLORS } from '../model/Enums';
import { JobDao } from '../db/JobDao';
import { StageLogDao } from '../db/StageLogDao';
import { Settings } from '../service/Settings';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';
import { formatK, parseNum } from '../util/MoneyUtil';
import { todayStr } from '../util/DateUtil';

@Component
export struct JobView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State jobs: Job[] = [];
  @State filterStage: number = -1;
  @State showAdd: boolean = false;
  @State expandedId: number = 0;
  @State logs: StageLog[] = [];
  @State company: string = '';
  @State title: string = '';
  @State city: string = '';
  @State salaryMin: string = '';
  @State salaryMax: string = '';
  @State source: string = '官网';
  @State note: string = '';
  @State priority: number = Priority.MID;

  private allJobs: Job[] = [];
  private jobDao: JobDao = new JobDao();
  private stageLogDao: StageLogDao = new StageLogDao();

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.allJobs = await this.jobDao.queryAll();
      this.applyFilter();
      if (this.expandedId !== 0) {
        this.logs = await this.stageLogDao.queryByJob(this.expandedId);
      }
    } catch (e) {
      console.error('JobView load failed');
    }
  }

  private applyFilter(): void {
    const list: Job[] = [];
    for (let i = 0; i < this.allJobs.length; i++) {
      const job: Job = this.allJobs[i];
      const stageNum: number = job.stage as number;
      if (this.filterStage === -1 || stageNum === this.filterStage) {
        list.push(job);
      }
    }
    this.jobs = list;
  }

  private async toggleExpand(job: Job): Promise<void> {
    if (this.expandedId === job.id) {
      this.expandedId = 0;
      this.logs = [];
      return;
    }
    this.expandedId = job.id;
    this.logs = [];
    try {
      this.logs = await this.stageLogDao.queryByJob(job.id);
    } catch (e) {
      console.error('JobView load logs failed');
    }
  }

  private async advanceStage(job: Job): Promise<void> {
    try {
      if (job.stage >= JobStage.CLOSED) {
        return;
      }
      const fromStage: JobStage = job.stage;
      const nextStage: number = (job.stage as number) + 1;
      const toStage: JobStage = nextStage as JobStage;
      await this.jobDao.updateStage(job.id, toStage);
      const log: StageLog = new StageLog();
      log.jobId = job.id;
      log.fromStage = fromStage;
      log.toStage = toStage;
      log.date = todayStr();
      log.note = '';
      await this.stageLogDao.insertLog(log);
      promptAction.showToast({ message: '已推进至「' + this.stageLabel(nextStage) + '」' });
      await this.load();
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '推进失败：' + err.message });
    }
  }

  private async closeJob(job: Job): Promise<void> {
    try {
      if (job.stage === JobStage.CLOSED) {
        return;
      }
      await this.jobDao.updateStage(job.id, JobStage.CLOSED);
      const log: StageLog = new StageLog();
      log.jobId = job.id;
      log.fromStage = job.stage;
      log.toStage = JobStage.CLOSED;
      log.date = todayStr();
      log.note = '';
      await this.stageLogDao.insertLog(log);
      promptAction.showToast({ message: '已关闭该岗位' });
      await this.load();
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '关闭失败：' + err.message });
    }
  }

  private confirmDelete(job: Job): void {
    AlertDialog.show({
      title: '删除岗位',
      message: '确定删除「' + job.company + ' - ' + job.title + '」吗？该操作不可恢复。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.doDelete(job.id);
        }
      }
    });
  }

  private async doDelete(id: number): Promise<void> {
    try {
      await this.jobDao.deleteJob(id);
      await this.stageLogDao.deleteByJob(id);
      if (this.expandedId === id) {
        this.expandedId = 0;
        this.logs = [];
      }
      promptAction.showToast({ message: '已删除岗位' });
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '删除失败：' + err.message });
    }
  }

  private openAdd(): void {
    this.resetForm();
    this.showAdd = true;
  }

  private resetForm(): void {
    this.company = '';
    this.title = '';
    this.city = '';
    this.salaryMin = '';
    this.salaryMax = '';
    this.source = '官网';
    this.note = '';
    this.priority = Priority.MID;
  }

  private async saveJob(): Promise<void> {
    try {
      const company: string = this.company.trim();
      const title: string = this.title.trim();
      if (company.length === 0 || title.length === 0) {
        promptAction.showToast({ message: '请填写公司名称和职位名称' });
        return;
      }
      const job: Job = new Job();
      job.company = company;
      job.title = title;
      job.city = this.city.trim();
      job.salaryMin = parseNum(this.salaryMin, 0);
      job.salaryMax = parseNum(this.salaryMax, 0);
      job.monthsPerYear = Settings.getDefaultMonths();
      job.source = this.source;
      job.stage = JobStage.WISHLIST;
      job.priority = this.priority as Priority;
      job.appliedDate = todayStr();
      job.note = this.note.trim();
      const rowId: number = await this.jobDao.insertJob(job);
      if (rowId < 0) {
        promptAction.showToast({ message: '保存失败' });
        return;
      }
      promptAction.showToast({ message: '已新增岗位' });
      this.showAdd = false;
      this.resetForm();
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '保存失败：' + err.message });
    }
  }

  private priorityColor(priority: number): string {
    if (priority >= 3) {
      return '#E5484D';
    }
    if (priority === 2) {
      return '#F5A623';
    }
    return '#9AA3AD';
  }

  private priorityText(priority: number): string {
    const idx: number = priority - 1;
    if (idx >= 0 && idx < PRIORITY_LABELS.length) {
      return PRIORITY_LABELS[idx];
    }
    return '中';
  }

  private stageLabel(stage: number): string {
    if (stage >= 0 && stage < JOB_STAGE_LABELS.length) {
      return JOB_STAGE_LABELS[stage];
    }
    return '未知';
  }

  private stageColor(stage: number): string {
    if (stage >= 0 && stage < STAGE_COLORS.length) {
      return STAGE_COLORS[stage];
    }
    return '#9AA3AD';
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 12 }) {
          Row() {
            Column({ space: 4 }) {
              Text('岗位管道')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2F3542')
              Text('共 ' + this.jobs.length + ' 个岗位')
                .fontSize(12)
                .fontColor('#7A828C')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Button('+ 新增岗位')
              .fontSize(13)
              .fontColor('#FFFFFF')
              .backgroundColor('#3B6FB6')
              .height(34)
              .onClick(() => {
                this.openAdd();
              })
          }
          .width('100%')
          .padding({ top: 8 })
          .alignItems(VerticalAlign.Center)

          Scroll() {
            Row({ space: 8 }) {
              Text('全部')
                .fontSize(12)
                .fontColor(this.filterStage === -1 ? '#FFFFFF' : '#4B5563')
                .backgroundColor(this.filterStage === -1 ? '#3B6FB6' : '#ECEFF3')
                .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                .borderRadius(14)
                .onClick(() => {
                  this.filterStage = -1;
                  this.applyFilter();
                })
              ForEach(JOB_STAGE_LABELS, (label: string, idx: number) => {
                Text(label)
                  .fontSize(12)
                  .fontColor(this.filterStage === idx ? '#FFFFFF' : '#4B5563')
                  .backgroundColor(this.filterStage === idx ? '#3B6FB6' : '#ECEFF3')
                  .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                  .borderRadius(14)
                  .onClick(() => {
                    this.filterStage = idx;
                    this.applyFilter();
                  })
              }, (label: string, idx: number) => label + '_' + idx)
            }
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')

          if (this.jobs.length === 0) {
            EmptyState({ icon: '💼', text: '暂无岗位', hint: '点击「+ 新增岗位」记录你的第一个投递' })
          } else {
            ForEach(this.jobs, (job: Job) => {
              Column({ space: 8 }) {
                Column({ space: 6 }) {
                  Row({ space: 8 }) {
                    Text(job.company)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#2F3542')
                    Text(job.title)
                      .fontSize(13)
                      .fontColor('#4B5563')
                      .layoutWeight(1)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Row({ space: 4 }) {
                      Row()
                        .width(8)
                        .height(8)
                        .borderRadius(4)
                        .backgroundColor(this.priorityColor(job.priority as number))
                      Text(this.priorityText(job.priority as number))
                        .fontSize(11)
                        .fontColor('#7A828C')
                    }
                    .alignItems(VerticalAlign.Center)
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)

                  Row({ space: 10 }) {
                    Text(job.city.length > 0 ? job.city : '城市未填')
                      .fontSize(12)
                      .fontColor('#7A828C')
                    Text(formatK(job.salaryMin) + '-' + formatK(job.salaryMax))
                      .fontSize(12)
                      .fontColor('#2E9E6B')
                  }
                  .alignItems(VerticalAlign.Center)

                  Row({ space: 8 }) {
                    TagChip({
                      text: this.stageLabel(job.stage as number),
                      bgColor: this.stageColor(job.stage as number)
                    })
                    if (job.source.length > 0) {
                      Text(job.source)
                        .fontSize(11)
                        .fontColor('#7A828C')
                    }
                    if (job.appliedDate.length > 0) {
                      Text(job.appliedDate)
                        .fontSize(11)
                        .fontColor('#9AA3AD')
                    }
                  }
                  .alignItems(VerticalAlign.Center)
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .onClick(() => {
                  this.toggleExpand(job);
                })

                if (this.expandedId === job.id) {
                  Column({ space: 6 }) {
                    if (job.note.length > 0) {
                      Text('备注：' + job.note)
                        .fontSize(12)
                        .fontColor('#4B5563')
                        .width('100%')
                    }
                    Text('阶段时间线')
                      .fontSize(12)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#2F3542')
                    if (this.logs.length === 0) {
                      Text('暂无阶段记录')
                        .fontSize(12)
                        .fontColor('#9AA3AD')
                    } else {
                      ForEach(this.logs, (log: StageLog) => {
                        Row({ space: 8 }) {
                          Text(this.stageLabel(log.fromStage as number) + ' → ' +
                            this.stageLabel(log.toStage as number))
                            .fontSize(12)
                            .fontColor('#4B5563')
                          Blank()
                          Text(log.date)
                            .fontSize(11)
                            .fontColor('#9AA3AD')
                        }
                        .width('100%')
                        .padding({ top: 4, bottom: 4 })
                        .alignItems(VerticalAlign.Center)
                      }, (log: StageLog) => log.id + '_' + log.jobId)
                    }
                    Row() {
                      Text('删除岗位')
                        .fontSize(12)
                        .fontColor('#E5484D')
                        .padding({ top: 4, bottom: 4, left: 8, right: 8 })
                        .onClick(() => {
                          this.confirmDelete(job);
                        })
                    }
                    .width('100%')
                    .justifyContent(FlexAlign.End)
                  }
                  .width('100%')
                  .padding(10)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .alignItems(HorizontalAlign.Start)
                }

                Divider()
                  .color('#ECEFF3')
                  .strokeWidth(1)

                Row({ space: 10 }) {
                  if (job.stage < JobStage.CLOSED) {
                    Text('推进阶段')
                      .fontSize(12)
                      .fontColor('#3B6FB6')
                      .padding({ top: 6, bottom: 6, left: 10, right: 10 })
                      .backgroundColor('#EAF1FB')
                      .borderRadius(8)
                      .onClick(() => {
                        this.advanceStage(job);
                      })
                    Text('关闭')
                      .fontSize(12)
                      .fontColor('#7A828C')
                      .padding({ top: 6, bottom: 6, left: 10, right: 10 })
                      .backgroundColor('#ECEFF3')
                      .borderRadius(8)
                      .onClick(() => {
                        this.closeJob(job);
                      })
                  } else {
                    Text('已关闭')
                      .fontSize(12)
                      .fontColor('#9AA3AD')
                  }
                  Blank()
                  Text(this.expandedId === job.id ? '收起' : '展开')
                    .fontSize(12)
                    .fontColor('#9AA3AD')
                    .onClick(() => {
                      this.toggleExpand(job);
                    })
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
              }
              .width('100%')
              .padding(14)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
            }, (job: Job) => job.id + '_' + job.stage + '_' + job.priority + '_' + job.note)
          }
        }
        .width('100%')
        .padding(16)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F7FA')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      if (this.showAdd) {
        Column() {
          Scroll() {
            Column({ space: 10 }) {
              Row() {
                Text('新增岗位')
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2F3542')
                Blank()
                Text('✕')
                  .fontSize(16)
                  .fontColor('#9AA3AD')
                  .onClick(() => {
                    this.showAdd = false;
                  })
              }
              .width('100%')

              TextInput({ placeholder: '公司名称', text: this.company })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.company = value;
                })

              TextInput({ placeholder: '职位名称', text: this.title })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.title = value;
                })

              TextInput({ placeholder: '城市', text: this.city })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.city = value;
                })

              Row({ space: 8 }) {
                TextInput({ placeholder: '月薪下限(K)', text: this.salaryMin })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.salaryMin = value;
                  })
                TextInput({ placeholder: '月薪上限(K)', text: this.salaryMax })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.salaryMax = value;
                  })
              }
              .width('100%')

              TextInput({ placeholder: '备注（可选）', text: this.note })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.note = value;
                })

              Text('来源')
                .fontSize(12)
                .fontColor('#7A828C')
                .width('100%')
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(JOB_SOURCES, (item: string) => {
                  Text(item)
                    .fontSize(12)
                    .fontColor(this.source === item ? '#FFFFFF' : '#4B5563')
                    .backgroundColor(this.source === item ? '#3B6FB6' : '#ECEFF3')
                    .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                    .borderRadius(14)
                    .margin({ right: 8, bottom: 8 })
                    .onClick(() => {
                      this.source = item;
                    })
                }, (item: string) => item)
              }
              .width('100%')

              Text('优先级')
                .fontSize(12)
                .fontColor('#7A828C')
                .width('100%')
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(PRIORITY_LABELS, (label: string, idx: number) => {
                  Text(label)
                    .fontSize(12)
                    .fontColor(this.priority === idx + 1 ? '#FFFFFF' : '#4B5563')
                    .backgroundColor(this.priority === idx + 1 ? '#3B6FB6' : '#ECEFF3')
                    .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                    .borderRadius(14)
                    .margin({ right: 8, bottom: 8 })
                    .onClick(() => {
                      this.priority = idx + 1;
                    })
                }, (label: string, idx: number) => label + '_' + idx)
              }
              .width('100%')

              Row({ space: 10 }) {
                Button('取消')
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(14)
                  .fontColor('#4B5563')
                  .backgroundColor('#ECEFF3')
                  .onClick(() => {
                    this.showAdd = false;
                  })
                Button('保存')
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#3B6FB6')
                  .onClick(() => {
                    this.saveJob();
                  })
              }
              .width('100%')
              .margin({ top: 6 })
            }
            .width('100%')
            .padding(16)
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
          .constraintSize({ maxHeight: '85%' })
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .height('100%')
        .padding(20)
        .backgroundColor('rgba(0, 0, 0, 0.45)')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }
}
