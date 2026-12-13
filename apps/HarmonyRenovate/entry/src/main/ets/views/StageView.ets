import { Project } from '../model/Project'
import { Stage } from '../model/Stage'
import { Inspection } from '../model/Inspection'
import { StageStatus } from '../model/Enums'
import { DbHelper } from '../db/DbHelper'
import { StageDao } from '../db/StageDao'
import { InspectionDao } from '../db/InspectionDao'
import { ProgressBar } from '../components/ProgressBar'
import { EmptyState } from '../components/EmptyState'
import { addDays, todayStr } from '../util/DateUtil'
import { BusinessError } from '@ohos.base'
import promptAction from '@ohos.promptAction'

@Component
export struct StageView {
  @Prop @Watch('onProjectChanged') project: Project = new Project()

  @State stages: Stage[] = []
  @State expandedId: number = -1
  @State loaded: boolean = false
  @State showAddDialog: boolean = false
  @State addName: string = ''
  @State addDaysText: string = ''
  @State noteDraft: string = ''

  aboutToAppear(): void {
    this.reload()
  }

  private onProjectChanged(): void {
    this.reload()
  }

  private stageDao(): StageDao {
    return new StageDao(DbHelper.getInstance().getStore())
  }

  private async reload(): Promise<void> {
    try {
      const list: Stage[] = await this.stageDao().queryAll()
      this.stages = list
      this.loaded = true
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[StageView] reload failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '阶段数据加载失败' })
      this.loaded = true
    }
  }

  private statusText(status: number): string {
    if (status === StageStatus.ACCEPTED) {
      return '已验收'
    }
    if (status === StageStatus.IN_PROGRESS) {
      return '进行中'
    }
    return '未开始'
  }

  private statusColor(status: number): string {
    if (status === StageStatus.ACCEPTED) {
      return '#2E7D6F'
    }
    if (status === StageStatus.IN_PROGRESS) {
      return '#FF8A3D'
    }
    return '#8A8F8C'
  }

  private toggleExpand(stage: Stage): void {
    if (this.expandedId === stage.id) {
      this.expandedId = -1
    } else {
      this.expandedId = stage.id
      this.noteDraft = stage.note
    }
  }

  private async changeProgress(stage: Stage, delta: number): Promise<void> {
    let np: number = stage.progress + delta
    if (np < 0) {
      np = 0
    }
    if (np > 100) {
      np = 100
    }
    if (np === stage.progress) {
      return
    }
    try {
      await this.stageDao().updateProgress(stage.id, np)
      await this.reload()
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '进度更新失败: ' + e.message })
    }
  }

  private prevBlocker(stage: Stage): Stage | null {
    let blocker: Stage | null = null
    for (let i = 0; i < this.stages.length; i++) {
      const s: Stage = this.stages[i]
      if (s.seq < stage.seq && s.status !== StageStatus.ACCEPTED) {
        if (blocker === null || s.seq > blocker.seq) {
          blocker = s
        }
      }
    }
    return blocker
  }

  private async startStage(stage: Stage): Promise<void> {
    if (stage.status !== StageStatus.NOT_STARTED) {
      return
    }
    const blocker: Stage | null = this.prevBlocker(stage)
    if (blocker !== null) {
      promptAction.showToast({ message: '请先完成并验收「' + blocker.name + '」' })
      return
    }
    try {
      await this.stageDao().updateStatus(stage.id, StageStatus.IN_PROGRESS)
      await this.reload()
      promptAction.showToast({ message: '「' + stage.name + '」已开始施工' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '操作失败: ' + e.message })
    }
  }

  private async acceptStage(stage: Stage): Promise<void> {
    if (stage.status !== StageStatus.IN_PROGRESS) {
      return
    }
    try {
      const inspectionDao = new InspectionDao(DbHelper.getInstance().getStore())
      const items: Inspection[] = await inspectionDao.queryByStage(stage.id)
      if (items.length === 0) {
        promptAction.showToast({ message: '请先到「验收」页导入该阶段验收项' })
        return
      }
      let allChecked: boolean = true
      let hasFailed: boolean = false
      for (let i = 0; i < items.length; i++) {
        const it: Inspection = items[i]
        if (it.checked !== 1) {
          allChecked = false
        }
        if (it.checked === 1 && it.passed === 0) {
          hasFailed = true
        }
      }
      if (!allChecked) {
        promptAction.showToast({ message: '请先到「验收」页完成全部检查项' })
        return
      }
      if (hasFailed) {
        promptAction.showToast({ message: '存在不合格项，请整改后再验收' })
        return
      }
      stage.status = StageStatus.ACCEPTED
      stage.progress = 100
      stage.actualEnd = todayStr()
      await this.stageDao().updateStage(stage)
      await this.reload()
      promptAction.showToast({ message: '「' + stage.name + '」已标记验收' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '操作失败: ' + e.message })
    }
  }

  private async saveNote(stage: Stage): Promise<void> {
    try {
      stage.note = this.noteDraft
      await this.stageDao().updateStage(stage)
      promptAction.showToast({ message: '备注已保存' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '保存失败: ' + e.message })
    }
  }

  private confirmDelete(stage: Stage): void {
    if (stage.status !== StageStatus.NOT_STARTED) {
      promptAction.showToast({ message: '仅「未开始」阶段可删除' })
      return
    }
    AlertDialog.show({
      title: '删除阶段',
      message: '确定删除「' + stage.name + '」吗？该操作不可恢复。',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.doDelete(stage.id)
        }
      }
    })
  }

  private async doDelete(id: number): Promise<void> {
    try {
      await this.stageDao().deleteStage(id)
      if (this.expandedId === id) {
        this.expandedId = -1
      }
      await this.reload()
      promptAction.showToast({ message: '阶段已删除' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '删除失败: ' + e.message })
    }
  }

  private openAddDialog(): void {
    this.addName = ''
    this.addDaysText = ''
    this.showAddDialog = true
  }

  private async submitAdd(): Promise<void> {
    const name: string = this.addName.trim()
    if (name.length === 0) {
      promptAction.showToast({ message: '请输入阶段名称' })
      return
    }
    const days: number = Number.parseInt(this.addDaysText, 10)
    if (Number.isNaN(days) || days <= 0) {
      promptAction.showToast({ message: '工期天数需为正整数' })
      return
    }
    let maxSeq: number = 0
    for (let i = 0; i < this.stages.length; i++) {
      if (this.stages[i].seq > maxSeq) {
        maxSeq = this.stages[i].seq
      }
    }
    let base: string = todayStr()
    if (this.stages.length > 0) {
      const last: Stage = this.stages[this.stages.length - 1]
      if (last.planEnd.length > 0) {
        base = last.planEnd
      } else if (this.project.startDate.length > 0) {
        base = this.project.startDate
      }
    } else if (this.project.startDate.length > 0) {
      base = this.project.startDate
    }
    const planStart: string = base
    const planEnd: string = addDays(base, days)
    const stage = new Stage(0, name, maxSeq + 1, planStart, planEnd, '', 0, 0, 0, '')
    try {
      await this.stageDao().insertStage(stage)
      this.showAddDialog = false
      await this.reload()
      promptAction.showToast({ message: '已新增阶段' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '新增失败: ' + e.message })
    }
  }

  @Builder
  stageCard(stage: Stage) {
    Column() {
      Row() {
        Text(stage.seq.toString())
          .width(26)
          .height(26)
          .borderRadius(13)
          .backgroundColor(this.statusColor(stage.status))
          .fontColor('#FFFFFF')
          .fontSize(13)
          .textAlign(TextAlign.Center)
        Column() {
          Row() {
            Text(stage.name)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#2A2E2C')
            Text(this.statusText(stage.status))
              .fontSize(10)
              .fontColor('#FFFFFF')
              .backgroundColor(this.statusColor(stage.status))
              .borderRadius(8)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .margin({ left: 8 })
          }
          .width('100%')

          Text((stage.planStart.length > 0 ? stage.planStart : '—') +
            ' ~ ' + (stage.planEnd.length > 0 ? stage.planEnd : '—'))
            .fontSize(11)
            .fontColor('#8A8F8C')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 10 })
        Text(this.expandedId === stage.id ? '▴' : '▾')
          .fontSize(14)
          .fontColor('#B5BAB7')
      }
      .width('100%')
      .onClick(() => this.toggleExpand(stage))

      Row() {
        ProgressBar({ progress: stage.progress, barColor: this.statusColor(stage.status) })
        Text(stage.progress.toString() + '%')
          .fontSize(11)
          .fontColor('#5A5F5C')
          .width(42)
          .textAlign(TextAlign.End)
      }
      .width('100%')
      .margin({ top: 10 })

      if (this.expandedId === stage.id) {
        Column() {
          Row({ space: 8 }) {
            Button('−5%')
              .fontSize(13)
              .height(34)
              .layoutWeight(1)
              .backgroundColor('#F0F3F1')
              .fontColor('#2A2E2C')
              .onClick(() => this.changeProgress(stage, -5))
            Button('＋5%')
              .fontSize(13)
              .height(34)
              .layoutWeight(1)
              .backgroundColor('#E6F0ED')
              .fontColor('#2E7D6F')
              .onClick(() => this.changeProgress(stage, 5))
          }
          .width('100%')

          Row({ space: 8 }) {
            if (stage.status === StageStatus.NOT_STARTED) {
              Button('开始施工')
                .fontSize(13)
                .height(36)
                .layoutWeight(1)
                .backgroundColor('#FF8A3D')
                .fontColor('#FFFFFF')
                .onClick(() => this.startStage(stage))
            }
            if (stage.status === StageStatus.IN_PROGRESS) {
              Button('标记已验收')
                .fontSize(13)
                .height(36)
                .layoutWeight(1)
                .backgroundColor('#2E7D6F')
                .fontColor('#FFFFFF')
                .onClick(() => this.acceptStage(stage))
            }
            if (stage.status === StageStatus.ACCEPTED) {
              Text('已验收' + (stage.actualEnd.length > 0 ? ' · ' + stage.actualEnd : ''))
                .fontSize(13)
                .fontColor('#2E7D6F')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
            }
          }
          .width('100%')
          .margin({ top: 8 })

          TextInput({ placeholder: '阶段备注', text: this.noteDraft })
            .fontSize(13)
            .height(40)
            .margin({ top: 8 })
            .onChange((value: string) => {
              this.noteDraft = value
            })

          Row() {
            Button('保存备注')
              .fontSize(12)
              .height(32)
              .backgroundColor('#F0F3F1')
              .fontColor('#2A2E2C')
              .onClick(() => this.saveNote(stage))
            Blank()
            if (stage.status === StageStatus.NOT_STARTED) {
              Text('删除')
                .fontSize(12)
                .fontColor('#E5484D')
                .padding({ left: 10, right: 2 })
                .onClick(() => this.confirmDelete(stage))
            }
          }
          .width('100%')
          .margin({ top: 8 })
        }
        .width('100%')
        .margin({ top: 10 })
        .padding({ top: 10 })
        .borderWidth({ top: 1 })
        .borderColor('#EEF1EF')
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 10 })
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Text('施工阶段')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2A2E2C')
            .layoutWeight(1)
          Button('＋ 新增阶段')
            .fontSize(13)
            .height(34)
            .backgroundColor('#2E7D6F')
            .fontColor('#FFFFFF')
            .onClick(() => this.openAddDialog())
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 10 })

        if (this.loaded && this.stages.length === 0) {
          EmptyState({ icon: '🔨', text: '还没有施工阶段', hint: '点击右上角「＋ 新增阶段」' })
        } else {
          Scroll() {
            Column() {
              ForEach(this.stages, (item: Stage) => {
                this.stageCard(item)
              }, (item: Stage) => item.id.toString() + '_' + item.progress.toString() + '_' +
                item.status.toString() + '_' + (this.expandedId === item.id ? '1' : '0') + '_' +
                item.planStart + '_' + item.planEnd + '_' + item.note)
            }
            .width('100%')
            .padding({ left: 16, right: 16, bottom: 16 })
          }
          .layoutWeight(1)
          .width('100%')
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F2F4F3')

      if (this.showAddDialog) {
        Column() {
          Column() {
            Text('新增阶段')
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2A2E2C')
              .margin({ bottom: 14 })
            TextInput({ placeholder: '阶段名称', text: this.addName })
              .fontSize(14)
              .height(44)
              .margin({ bottom: 10 })
              .onChange((value: string) => {
                this.addName = value
              })
            TextInput({ placeholder: '工期天数', text: this.addDaysText })
              .type(InputType.Number)
              .fontSize(14)
              .height(44)
              .margin({ bottom: 6 })
              .onChange((value: string) => {
                this.addDaysText = value
              })
            Text('计划区间将根据上一阶段结束日自动计算')
              .fontSize(11)
              .fontColor('#8A8F8C')
              .width('100%')
              .margin({ bottom: 16 })
            Row({ space: 10 }) {
              Button('取消')
                .fontSize(14)
                .height(40)
                .layoutWeight(1)
                .backgroundColor('#F0F3F1')
                .fontColor('#2A2E2C')
                .onClick(() => {
                  this.showAddDialog = false
                })
              Button('确定')
                .fontSize(14)
                .height(40)
                .layoutWeight(1)
                .backgroundColor('#2E7D6F')
                .fontColor('#FFFFFF')
                .onClick(() => this.submitAdd())
            }
            .width('100%')
          }
          .width('86%')
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#66000000')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }
}
