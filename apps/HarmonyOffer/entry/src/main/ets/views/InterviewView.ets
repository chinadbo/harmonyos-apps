import promptAction from '@ohos.promptAction';
import { BusinessError } from '@ohos.base';
import { Interview } from '../model/Interview';
import { Job } from '../model/Job';
import { InterviewMode, InterviewRound, INTERVIEW_MODE_LABELS, INTERVIEW_ROUND_LABELS } from '../model/Enums';
import { InterviewDao } from '../db/InterviewDao';
import { JobDao } from '../db/JobDao';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';
import { daysLabel } from '../util/TextUtil';
import { todayStr, daysUntil, minutesUntil, weekdayCn } from '../util/DateUtil';
import { parseNum } from '../util/MoneyUtil';

const STAR_VALUES: number[] = [1, 2, 3, 4, 5];

@Component
export struct InterviewView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State interviews: Interview[] = [];
  @State jobs: Job[] = [];
  @State jobNames: Record<string, string> = {};
  @State showAdd: boolean = false;
  @State showFeedback: boolean = false;
  @State feedbackId: number = 0;
  @State selJobId: number = 0;
  @State roundIdx: number = 0;
  @State date: string = '';
  @State time: string = '';
  @State modeIdx: number = 0;
  @State interviewer: string = '';
  @State duration: string = '60';
  @State rating: number = 0;
  @State feedback: string = '';

  private interviewDao: InterviewDao = new InterviewDao();
  private jobDao: JobDao = new JobDao();

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      const interviews: Interview[] = await this.interviewDao.queryAll();
      const jobs: Job[] = await this.jobDao.queryAll();
      const names: Record<string, string> = {};
      for (let i = 0; i < jobs.length; i++) {
        names['' + jobs[i].id] = jobs[i].company;
      }
      this.jobs = jobs;
      this.jobNames = names;
      this.interviews = interviews;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error('InterviewView load failed: ' + err.message);
    }
  }

  private pad2(n: number): string {
    return n < 10 ? '0' + n : '' + n;
  }

  private countdownText(): string {
    let min: number = -1;
    for (let i = 0; i < this.interviews.length; i++) {
      const itv: Interview = this.interviews[i];
      if (itv.rating !== 0) {
        continue;
      }
      const m: number = minutesUntil(itv.date, itv.time);
      if (m > 0 && (min < 0 || m < min)) {
        min = m;
      }
    }
    if (min <= 0) {
      return '今天无面试';
    }
    const h: number = Math.floor(min / 60);
    const mm: number = min % 60;
    return '距下一场 ' + this.pad2(h) + '小时' + this.pad2(mm) + '分';
  }

  private companyName(jobId: number): string {
    const name: string | undefined = this.jobNames['' + jobId];
    if (name !== undefined && name.length > 0) {
      return name;
    }
    return '岗位#' + jobId;
  }

  private roundLabel(round: number): string {
    const idx: number = round - 1;
    if (idx >= 0 && idx < INTERVIEW_ROUND_LABELS.length) {
      return INTERVIEW_ROUND_LABELS[idx];
    }
    return '面试';
  }

  private modeLabel(mode: number): string {
    if (mode >= 0 && mode < INTERVIEW_MODE_LABELS.length) {
      return INTERVIEW_MODE_LABELS[mode];
    }
    return '现场';
  }

  private isNewDate(idx: number): boolean {
    if (idx === 0) {
      return true;
    }
    return this.interviews[idx - 1].date !== this.interviews[idx].date;
  }

  private resetForm(): void {
    this.selJobId = this.jobs.length > 0 ? this.jobs[0].id : 0;
    this.roundIdx = 0;
    this.date = todayStr();
    this.time = '10:00';
    this.modeIdx = 0;
    this.interviewer = '';
    this.duration = '60';
    this.rating = 0;
    this.feedback = '';
  }

  private openAdd(): void {
    this.resetForm();
    this.showAdd = true;
  }

  private openFeedback(itv: Interview): void {
    this.feedbackId = itv.id;
    this.rating = itv.rating;
    this.feedback = itv.feedback;
    this.showFeedback = true;
  }

  private async saveInterview(): Promise<void> {
    try {
      if (this.selJobId <= 0) {
        promptAction.showToast({ message: '请先选择岗位（可先在「岗位」页添加）' });
        return;
      }
      const date: string = this.date.trim();
      const time: string = this.time.trim();
      if (date.length === 0) {
        promptAction.showToast({ message: '请填写面试日期（YYYY-MM-DD）' });
        return;
      }
      if (time.length === 0) {
        promptAction.showToast({ message: '请填写面试时间（HH:mm）' });
        return;
      }
      const itv: Interview = new Interview();
      itv.jobId = this.selJobId;
      itv.round = (this.roundIdx + 1) as InterviewRound;
      itv.date = date;
      itv.time = time;
      itv.mode = this.modeIdx as InterviewMode;
      itv.interviewer = this.interviewer.trim();
      itv.durationMin = Math.max(1, Math.round(parseNum(this.duration, 60)));
      itv.rating = 0;
      itv.feedback = '';
      const rowId: number = await this.interviewDao.insertInterview(itv);
      if (rowId < 0) {
        promptAction.showToast({ message: '保存失败' });
        return;
      }
      promptAction.showToast({ message: '已新增面试' });
      this.showAdd = false;
      this.resetForm();
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '保存失败：' + err.message });
    }
  }

  private async saveFeedback(): Promise<void> {
    try {
      if (this.feedbackId <= 0) {
        return;
      }
      await this.interviewDao.updateRating(this.feedbackId, this.rating, this.feedback.trim());
      promptAction.showToast({ message: '已保存反馈' });
      this.showFeedback = false;
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '保存失败：' + err.message });
    }
  }

  private confirmDelete(itv: Interview): void {
    AlertDialog.show({
      title: '删除面试',
      message: '确定删除「' + this.companyName(itv.jobId) + ' ' + this.roundLabel(itv.round as number) + '」吗？该操作不可恢复。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.doDelete(itv.id);
        }
      }
    });
  }

  private async doDelete(id: number): Promise<void> {
    try {
      await this.interviewDao.deleteInterview(id);
      if (this.feedbackId === id) {
        this.showFeedback = false;
        this.feedbackId = 0;
      }
      promptAction.showToast({ message: '已删除面试' });
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '删除失败：' + err.message });
    }
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 12 }) {
          Row() {
            Column({ space: 4 }) {
              Text('面试日程')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2F3542')
              Text(this.countdownText())
                .fontSize(12)
                .fontColor(this.countdownText() === '今天无面试' ? '#9AA3AD' : '#F5A623')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Button('+ 新增面试')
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

          if (this.interviews.length === 0) {
            EmptyState({ icon: '🎯', text: '暂无面试安排', hint: '点击「+ 新增面试」记录面试日程' })
          } else {
            ForEach(this.interviews, (itv: Interview, idx: number) => {
              Column({ space: 8 }) {
                if (this.isNewDate(idx)) {
                  Text(itv.date + ' ' + weekdayCn(itv.date))
                    .fontSize(13)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#7A828C')
                }
                Column({ space: 8 }) {
                  Row({ space: 8 }) {
                    Text(this.companyName(itv.jobId))
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#2F3542')
                      .layoutWeight(1)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    TagChip({
                      text: this.roundLabel(itv.round as number),
                      bgColor: '#EAF1FB',
                      fgColor: '#3B6FB6'
                    })
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)

                  Row({ space: 10 }) {
                    Text(itv.date + ' ' + itv.time)
                      .fontSize(12)
                      .fontColor('#4B5563')
                    TagChip({
                      text: this.modeLabel(itv.mode as number),
                      bgColor: '#ECEFF3',
                      fgColor: '#4B5563'
                    })
                    Blank()
                    Text(daysLabel(daysUntil(itv.date)))
                      .fontSize(12)
                      .fontColor(daysUntil(itv.date) <= 1 ? '#E5484D' : '#F5A623')
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)

                  Row({ space: 10 }) {
                    if (itv.rating > 0) {
                      Text('★'.repeat(itv.rating))
                        .fontSize(14)
                        .fontColor('#F5A623')
                    } else {
                      Text('未评分')
                        .fontSize(11)
                        .fontColor('#9AA3AD')
                    }
                    if (itv.interviewer.length > 0) {
                      Text('面试官：' + itv.interviewer)
                        .fontSize(12)
                        .fontColor('#7A828C')
                        .layoutWeight(1)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                    } else {
                      Blank()
                    }
                    Text(itv.durationMin + ' 分钟')
                      .fontSize(12)
                      .fontColor('#7A828C')
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)

                  if (itv.feedback.length > 0) {
                    Text('反馈：' + itv.feedback)
                      .fontSize(12)
                      .fontColor('#4B5563')
                      .width('100%')
                  }

                  Divider()
                    .color('#ECEFF3')
                    .strokeWidth(1)

                  Row({ space: 10 }) {
                    Text('记录反馈')
                      .fontSize(12)
                      .fontColor('#3B6FB6')
                      .padding({ top: 6, bottom: 6, left: 10, right: 10 })
                      .backgroundColor('#EAF1FB')
                      .borderRadius(8)
                      .onClick(() => {
                        this.openFeedback(itv);
                      })
                    Text('删除')
                      .fontSize(12)
                      .fontColor('#E5484D')
                      .padding({ top: 6, bottom: 6, left: 10, right: 10 })
                      .backgroundColor('#FDECEC')
                      .borderRadius(8)
                      .onClick(() => {
                        this.confirmDelete(itv);
                      })
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)
                }
                .width('100%')
                .padding(14)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
            }, (itv: Interview) => itv.id + '_' + itv.jobId + '_' + itv.round + '_' + itv.date + '_' + itv.time +
              '_' + itv.mode + '_' + itv.interviewer + '_' + itv.durationMin + '_' + itv.rating + '_' + itv.feedback)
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
                Text('新增面试')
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

              Text('选择岗位')
                .fontSize(12)
                .fontColor('#7A828C')
                .width('100%')
              if (this.jobs.length === 0) {
                Text('暂无岗位，请先在「岗位」页添加')
                  .fontSize(12)
                  .fontColor('#E5484D')
                  .width('100%')
              } else {
                Scroll() {
                  Row({ space: 8 }) {
                    ForEach(this.jobs, (job: Job) => {
                      Text(job.company)
                        .fontSize(12)
                        .fontColor(this.selJobId === job.id ? '#FFFFFF' : '#4B5563')
                        .backgroundColor(this.selJobId === job.id ? '#3B6FB6' : '#ECEFF3')
                        .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                        .borderRadius(14)
                        .onClick(() => {
                          this.selJobId = job.id;
                        })
                    }, (job: Job) => '' + job.id)
                  }
                }
                .scrollable(ScrollDirection.Horizontal)
                .scrollBar(BarState.Off)
                .width('100%')
              }

              Text('轮次')
                .fontSize(12)
                .fontColor('#7A828C')
                .width('100%')
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(INTERVIEW_ROUND_LABELS, (label: string, idx: number) => {
                  Text(label)
                    .fontSize(12)
                    .fontColor(this.roundIdx === idx ? '#FFFFFF' : '#4B5563')
                    .backgroundColor(this.roundIdx === idx ? '#3B6FB6' : '#ECEFF3')
                    .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                    .borderRadius(14)
                    .margin({ right: 8, bottom: 8 })
                    .onClick(() => {
                      this.roundIdx = idx;
                    })
                }, (label: string, idx: number) => label + '_' + idx)
              }
              .width('100%')

              Row({ space: 8 }) {
                TextInput({ placeholder: '面试日期 YYYY-MM-DD', text: this.date })
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.date = value;
                  })
                TextInput({ placeholder: '时间 HH:mm', text: this.time })
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.time = value;
                  })
              }
              .width('100%')

              Text('面试形式')
                .fontSize(12)
                .fontColor('#7A828C')
                .width('100%')
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(INTERVIEW_MODE_LABELS, (label: string, idx: number) => {
                  Text(label)
                    .fontSize(12)
                    .fontColor(this.modeIdx === idx ? '#FFFFFF' : '#4B5563')
                    .backgroundColor(this.modeIdx === idx ? '#3B6FB6' : '#ECEFF3')
                    .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                    .borderRadius(14)
                    .margin({ right: 8, bottom: 8 })
                    .onClick(() => {
                      this.modeIdx = idx;
                    })
                }, (label: string, idx: number) => label + '_' + idx)
              }
              .width('100%')

              TextInput({ placeholder: '面试官（可选）', text: this.interviewer })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.interviewer = value;
                })

              TextInput({ placeholder: '时长（分钟）', text: this.duration })
                .type(InputType.Number)
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.duration = value;
                })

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
                    this.saveInterview();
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

      if (this.showFeedback) {
        Column() {
          Column({ space: 12 }) {
            Row() {
              Text('记录反馈')
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2F3542')
              Blank()
              Text('✕')
                .fontSize(16)
                .fontColor('#9AA3AD')
                .onClick(() => {
                  this.showFeedback = false;
                })
            }
            .width('100%')

            Row({ space: 8 }) {
              ForEach(STAR_VALUES, (v: number) => {
                Text(v <= this.rating ? '★' : '☆')
                  .fontSize(28)
                  .fontColor(v <= this.rating ? '#F5A623' : '#D0D5DD')
                  .onClick(() => {
                    this.rating = v;
                  })
              }, (v: number) => '' + v)
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)

            TextInput({ placeholder: '面试复盘反馈（可选）', text: this.feedback })
              .height(42)
              .fontSize(14)
              .backgroundColor('#F5F7FA')
              .borderRadius(8)
              .onChange((value: string) => {
                this.feedback = value;
              })

            Row({ space: 10 }) {
              Button('取消')
                .layoutWeight(1)
                .height(40)
                .fontSize(14)
                .fontColor('#4B5563')
                .backgroundColor('#ECEFF3')
                .onClick(() => {
                  this.showFeedback = false;
                })
              Button('保存')
                .layoutWeight(1)
                .height(40)
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor('#3B6FB6')
                .onClick(() => {
                  this.saveFeedback();
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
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
