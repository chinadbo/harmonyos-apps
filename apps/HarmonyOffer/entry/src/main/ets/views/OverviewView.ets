import { Job } from '../model/Job';
import { Interview } from '../model/Interview';
import { Task } from '../model/Task';
import { OfferStatus, INTERVIEW_ROUND_LABELS } from '../model/Enums';
import { JobDao } from '../db/JobDao';
import { InterviewDao } from '../db/InterviewDao';
import { OfferDao } from '../db/OfferDao';
import { TaskDao } from '../db/TaskDao';
import { StatCard } from '../components/StatCard';
import { FunnelChart } from '../components/FunnelChart';
import { EmptyState } from '../components/EmptyState';
import { daysLabel } from '../util/TextUtil';
import { todayStr, daysUntil, weekdayCn } from '../util/DateUtil';

@Component
export struct OverviewView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State activeCount: number = 0;
  @State interviewCount: number = 0;
  @State offerPending: number = 0;
  @State totalCount: number = 0;
  @State stageCounts: number[] = [0, 0, 0, 0, 0, 0, 0, 0];
  @State upcoming: Interview[] = [];
  @State openTasks: Task[] = [];
  @State jobNames: Record<string, string> = {};
  @State chartLoaded: boolean = false;

  private jobDao: JobDao = new JobDao();
  private interviewDao: InterviewDao = new InterviewDao();
  private offerDao: OfferDao = new OfferDao();
  private taskDao: TaskDao = new TaskDao();

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.chartLoaded = false;
      const active: number = await this.jobDao.countActive();
      const stages: number[] = await this.jobDao.stageCounts();
      const total: number = await this.jobDao.countAll();
      const ivPending: number = await this.interviewDao.countPending();
      const upcomingAll: Interview[] = await this.interviewDao.queryUpcoming();
      const offerCount: number = await this.offerDao.countByStatus(OfferStatus.PENDING);
      const tasksAll: Task[] = await this.taskDao.queryOpen();
      const jobs: Job[] = await this.jobDao.queryAll();

      const names: Record<string, string> = {};
      for (let i = 0; i < jobs.length; i++) {
        names['' + jobs[i].id] = jobs[i].company;
      }

      this.activeCount = active;
      this.stageCounts = stages;
      this.totalCount = total;
      this.interviewCount = ivPending;
      this.upcoming = upcomingAll.slice(0, 3);
      this.offerPending = offerCount;
      this.openTasks = tasksAll.slice(0, 3);
      this.jobNames = names;
    } catch (e) {
      console.error('OverviewView load failed');
    }
    this.chartLoaded = true;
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

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Column({ space: 4 }) {
          Text('求职投递管家')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2F3542')
          Text(todayStr() + ' ' + weekdayCn(todayStr()))
            .fontSize(12)
            .fontColor('#7A828C')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 8 })

        Row({ space: 8 }) {
          StatCard({ label: '在投岗位', value: '' + this.activeCount, accent: '#3B6FB6' })
            .layoutWeight(1)
          StatCard({ label: '待面试', value: '' + this.interviewCount, accent: '#F5A623' })
            .layoutWeight(1)
          StatCard({ label: '待定Offer', value: '' + this.offerPending, accent: '#2E9E6B' })
            .layoutWeight(1)
          StatCard({ label: '累计投递', value: '' + this.totalCount, accent: '#6C8EE0' })
            .layoutWeight(1)
        }
        .width('100%')

        Column({ space: 8 }) {
          Text('投递漏斗')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2F3542')
          if (this.chartLoaded) {
            FunnelChart({ counts: this.stageCounts, total: this.totalCount })
          } else {
            Column() {
              Text('加载中...')
                .fontSize(13)
                .fontColor('#9AA3AD')
            }
            .width('100%')
            .height(240)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }
        .width('100%')
        .padding(14)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .alignItems(HorizontalAlign.Start)

        Column({ space: 8 }) {
          Text('近期面试')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2F3542')
          if (this.upcoming.length === 0) {
            EmptyState({ icon: '🎯', text: '暂无近期面试', hint: '在「面试」页添加面试安排' })
          } else {
            ForEach(this.upcoming, (itv: Interview) => {
              Row({ space: 10 }) {
                Column({ space: 4 }) {
                  Row({ space: 8 }) {
                    Text(this.companyName(itv.jobId))
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#2F3542')
                    Text(this.roundLabel(itv.round))
                      .fontSize(11)
                      .fontColor('#3B6FB6')
                      .padding({ top: 2, bottom: 2, left: 8, right: 8 })
                      .backgroundColor('#EAF1FB')
                      .borderRadius(8)
                  }
                  .alignItems(VerticalAlign.Center)

                  Text(itv.date + ' ' + itv.time)
                    .fontSize(12)
                    .fontColor('#7A828C')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(daysLabel(daysUntil(itv.date)))
                  .fontSize(12)
                  .fontColor(daysUntil(itv.date) <= 1 ? '#E5484D' : '#F5A623')
              }
              .width('100%')
              .padding(10)
              .backgroundColor('#FFF9F0')
              .borderRadius(8)
              .border({ width: { left: 3 }, color: '#F5A623' })
              .alignItems(VerticalAlign.Center)
            }, (itv: Interview) => itv.id + '_' + itv.date + '_' + itv.time)
          }
        }
        .width('100%')
        .padding(14)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .alignItems(HorizontalAlign.Start)

        Column({ space: 8 }) {
          Text('待办准备')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2F3542')
          if (this.openTasks.length === 0) {
            EmptyState({ icon: '📝', text: '暂无待办准备', hint: '添加面试准备任务，临阵不慌' })
          } else {
            ForEach(this.openTasks, (task: Task) => {
              Row({ space: 10 }) {
                Column({ space: 2 }) {
                  Text(task.title)
                    .fontSize(14)
                    .fontColor('#2F3542')
                  if (task.dueDate.length > 0) {
                    Text('截止 ' + task.dueDate)
                      .fontSize(12)
                      .fontColor('#7A828C')
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                if (task.dueDate.length > 0) {
                  Text(daysLabel(daysUntil(task.dueDate)))
                    .fontSize(12)
                    .fontColor(daysUntil(task.dueDate) < 0 ? '#E5484D' : '#3B6FB6')
                }
              }
              .width('100%')
              .padding(10)
              .backgroundColor('#F5F7FA')
              .borderRadius(8)
              .alignItems(VerticalAlign.Center)
            }, (task: Task) => task.id + '_' + task.dueDate + '_' + task.title)
          }
        }
        .width('100%')
        .padding(14)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .alignItems(HorizontalAlign.Start)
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
  }
}
