import { Project } from '../model/Project'
import { Stage } from '../model/Stage'
import { Inspection } from '../model/Inspection'
import { StageStatus, MaterialStatus } from '../model/Enums'
import { DbHelper } from '../db/DbHelper'
import { StageDao } from '../db/StageDao'
import { BudgetDao } from '../db/BudgetDao'
import { MaterialDao } from '../db/MaterialDao'
import { InspectionDao } from '../db/InspectionDao'
import { GanttChart } from '../components/GanttChart'
import { BudgetRing } from '../components/BudgetRing'
import { StatCard } from '../components/StatCard'
import { ProgressBar } from '../components/ProgressBar'
import { EmptyState } from '../components/EmptyState'
import { daysBetween, todayStr } from '../util/DateUtil'
import { BusinessError } from '@ohos.base'
import promptAction from '@ohos.promptAction'

@Component
export struct OverviewView {
  @Prop @Watch('onProjectChanged') project: Project = new Project()

  @State stages: Stage[] = []
  @State overdueStages: Stage[] = []
  @State pendingStages: Stage[] = []
  @State totalPlanned: number = 0
  @State totalActual: number = 0
  @State todoMaterial: number = 0
  @State failedInspection: number = 0
  @State loaded: boolean = false

  aboutToAppear(): void {
    this.loadAll()
  }

  private onProjectChanged(): void {
    this.loadAll()
  }

  private async loadAll(): Promise<void> {
    try {
      const store = DbHelper.getInstance().getStore()
      const stageDao = new StageDao(store)
      const budgetDao = new BudgetDao(store)
      const materialDao = new MaterialDao(store)
      const inspectionDao = new InspectionDao(store)

      // 先并发发起所有查询，再逐个 await
      const stageTask: Promise<Stage[]> = stageDao.queryAll()
      const plannedTask: Promise<number> = budgetDao.sumPlanned()
      const actualTask: Promise<number> = budgetDao.sumActual()
      const todoTask: Promise<number> = materialDao.countByStatus(MaterialStatus.TODO)
      const inspTask: Promise<Inspection[]> = inspectionDao.queryAll()

      const stageList: Stage[] = await stageTask
      this.totalPlanned = await plannedTask
      this.totalActual = await actualTask
      this.todoMaterial = await todoTask
      const inspList: Inspection[] = await inspTask

      let failed: number = 0
      for (let i = 0; i < inspList.length; i++) {
        if (inspList[i].checked === 1 && inspList[i].passed === 0) {
          failed++
        }
      }
      this.failedInspection = failed

      const today: string = todayStr()
      const overdue: Stage[] = []
      const pending: Stage[] = []
      for (let i = 0; i < stageList.length; i++) {
        const s: Stage = stageList[i]
        if (s.planEnd.length > 0 && s.planEnd < today && s.status !== StageStatus.ACCEPTED) {
          overdue.push(s)
        }
        if (s.status === StageStatus.IN_PROGRESS && s.progress >= 100) {
          pending.push(s)
        }
      }
      this.overdueStages = overdue
      this.pendingStages = pending.slice(0, 3)
      this.stages = stageList
      this.loaded = true
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[OverviewView] loadAll failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '概览数据加载失败' })
      this.loaded = true
    }
  }

  private acceptedCount(): number {
    let n: number = 0
    for (let i = 0; i < this.stages.length; i++) {
      if (this.stages[i].status === StageStatus.ACCEPTED) {
        n++
      }
    }
    return n
  }

  private totalDays(): number {
    const d: number = daysBetween(this.project.startDate, this.project.endDate)
    return d > 0 ? d : 0
  }

  private elapsedDays(): number {
    let d: number = daysBetween(this.project.startDate, todayStr())
    if (d < 0) {
      d = 0
    }
    const t: number = this.totalDays()
    if (t > 0 && d > t) {
      d = t
    }
    return d
  }

  private remainDays(): number {
    return daysBetween(todayStr(), this.project.endDate)
  }

  private progressPct(): number {
    const t: number = this.totalDays()
    if (t <= 0) {
      return 0
    }
    return Math.round(this.elapsedDays() / t * 100)
  }

  private overdueDays(s: Stage): number {
    return daysBetween(s.planEnd, todayStr())
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        // ① 项目名 + 剩余天数卡
        Column() {
          Row() {
            Text(this.project.name.length > 0 ? this.project.name : '我的装修')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2A2E2C')
              .layoutWeight(1)
            Text((this.project.startDate.length > 0 ? this.project.startDate : '—') +
              ' ~ ' + (this.project.endDate.length > 0 ? this.project.endDate : '—'))
              .fontSize(11)
              .fontColor('#8A8F8C')
          }
          .width('100%')

          Row() {
            Column() {
              Text(this.remainDays() >= 0 ? this.remainDays().toString() : (-this.remainDays()).toString())
                .fontSize(30)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.remainDays() >= 0 ? '#2E7D6F' : '#E5484D')
              Text(this.remainDays() >= 0 ? '剩余天数' : '已超期(天)')
                .fontSize(11)
                .fontColor('#8A8F8C')
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .width(96)

            Column() {
              ProgressBar({ progress: this.progressPct() })
              Row() {
                Text('工期进度')
                  .fontSize(11)
                  .fontColor('#8A8F8C')
                Blank()
                Text(this.progressPct().toString() + '%')
                  .fontSize(11)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#2E7D6F')
              }
              .width('100%')
              .margin({ top: 6 })
            }
            .layoutWeight(1)
          }
          .width('100%')
          .margin({ top: 12 })
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)

        // ② 甘特轴
        Column() {
          Text('施工进度轴')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#2A2E2C')
            .width('100%')
            .margin({ bottom: 6 })
          GanttChart({
            stages: this.stages,
            projectStart: this.project.startDate,
            projectEnd: this.project.endDate
          })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)

        // ③ 预算环
        Column() {
          Text('预算概览')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#2A2E2C')
            .width('100%')
            .margin({ bottom: 6 })
          BudgetRing({
            planned: this.totalPlanned,
            actual: this.totalActual,
            budget: this.project.totalBudget
          })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)

        // ④ 三列统计卡
        Row({ space: 10 }) {
          Column() {
            StatCard({
              label: '阶段完成',
              value: this.acceptedCount().toString() + '/' + this.stages.length.toString(),
              accent: '#2E7D6F'
            })
          }
          .layoutWeight(1)

          Column() {
            StatCard({
              label: '待采购',
              value: this.todoMaterial.toString(),
              accent: '#FF8A3D',
              unit: '项'
            })
          }
          .layoutWeight(1)

          Column() {
            StatCard({
              label: '验收不合格',
              value: this.failedInspection.toString(),
              accent: '#E5484D',
              unit: '项'
            })
          }
          .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        // ⑤ 逾期预警
        if (this.overdueStages.length > 0) {
          Column() {
            Text('逾期预警')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#E5484D')
              .width('100%')
              .margin({ bottom: 8 })
            ForEach(this.overdueStages, (item: Stage) => {
              Row() {
                Column() {
                  Text(item.name)
                    .fontSize(14)
                    .fontColor('#2A2E2C')
                  Text('计划完成 ' + item.planEnd)
                    .fontSize(11)
                    .fontColor('#8A8F8C')
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text('逾期 ' + this.overdueDays(item).toString() + ' 天')
                  .fontSize(12)
                  .fontColor('#E5484D')
              }
              .width('100%')
              .padding({ left: 10, top: 8, bottom: 8, right: 8 })
              .borderWidth({ left: 3 })
              .borderColor('#E5484D')
              .backgroundColor('#FDF2F2')
              .borderRadius(8)
              .margin({ bottom: 6 })
            }, (item: Stage) => 'od_' + item.id.toString() + '_' + item.planEnd + '_' + item.status.toString())
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
        }

        // ⑥ 待验收 Top3
        if (this.pendingStages.length > 0) {
          Column() {
            Text('待验收 Top3')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#2A2E2C')
              .width('100%')
              .margin({ bottom: 8 })
            ForEach(this.pendingStages, (item: Stage) => {
              Row() {
                Text('✅')
                  .fontSize(14)
                Text(item.name)
                  .fontSize(14)
                  .fontColor('#2A2E2C')
                  .margin({ left: 6 })
                  .layoutWeight(1)
                Text('进度 ' + item.progress.toString() + '%')
                  .fontSize(11)
                  .fontColor('#2E7D6F')
              }
              .width('100%')
              .padding({ top: 6, bottom: 6 })
            }, (item: Stage) => 'pd_' + item.id.toString() + '_' + item.progress.toString() + '_' + item.status.toString())
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
        }

        // 空态
        if (this.loaded && this.stages.length === 0) {
          EmptyState({ icon: '🏗️', text: '还没有施工阶段', hint: '在「阶段」页新增或导入模板' })
            .width('100%')
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }
}
