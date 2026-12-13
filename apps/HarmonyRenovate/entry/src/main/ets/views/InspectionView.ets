import common from '@ohos.app.ability.common'
import photoAccessHelper from '@ohos.photoAccessHelper'
import { BusinessError } from '@ohos.base'
import promptAction from '@ohos.promptAction'
import { Project } from '../model/Project'
import { Stage } from '../model/Stage'
import { Inspection } from '../model/Inspection'
import { DbHelper } from '../db/DbHelper'
import { StageDao } from '../db/StageDao'
import { InspectionDao } from '../db/InspectionDao'
import { ProgressBar } from '../components/ProgressBar'
import { EmptyState } from '../components/EmptyState'
import { PhotoStore } from '../service/PhotoStore'
import { todayStr } from '../util/DateUtil'

@Component
export struct InspectionView {
  @Prop @Watch('onProjectChanged') project: Project = new Project()

  @State stages: Stage[] = []
  @State selectedStageId: number = 0
  @State selectedStageName: string = ''
  @State inspections: Inspection[] = []
  @State failedItems: Inspection[] = []
  @State passedCount: number = 0
  @State failedCount: number = 0
  @State notCheckedCount: number = 0
  @State totalCount: number = 0
  @State progressPct: number = 0
  @State loaded: boolean = false

  aboutToAppear(): void {
    this.loadStages()
  }

  private onProjectChanged(): void {
    this.selectedStageId = 0
    this.selectedStageName = ''
    this.loadStages()
  }

  private inspectionDao(): InspectionDao {
    return new InspectionDao(DbHelper.getInstance().getStore())
  }

  private async loadStages(): Promise<void> {
    try {
      const list: Stage[] = await new StageDao(DbHelper.getInstance().getStore()).queryAll()
      this.stages = list
      if (list.length === 0) {
        this.selectedStageId = 0
        this.selectedStageName = ''
        this.inspections = []
        this.refreshCounts()
      } else {
        let sel: Stage = list[0]
        for (let i = 0; i < list.length; i++) {
          if (list[i].id === this.selectedStageId) {
            sel = list[i]
          }
        }
        this.selectedStageId = sel.id
        this.selectedStageName = sel.name
        await this.loadInspections()
      }
      this.loaded = true
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionView] loadStages failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '阶段数据加载失败' })
      this.loaded = true
    }
  }

  private async loadInspections(): Promise<void> {
    try {
      if (this.selectedStageId === 0) {
        this.inspections = []
        this.refreshCounts()
        return
      }
      const list: Inspection[] = await this.inspectionDao().queryByStage(this.selectedStageId)
      this.inspections = list
      this.refreshCounts()
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionView] loadInspections failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '验收数据加载失败' })
    }
  }

  private async selectStage(s: Stage): Promise<void> {
    this.selectedStageId = s.id
    this.selectedStageName = s.name
    await this.loadInspections()
  }

  private refreshCounts(): void {
    let passed: number = 0
    let failed: number = 0
    let checked: number = 0
    const fails: Inspection[] = []
    for (let i = 0; i < this.inspections.length; i++) {
      const it: Inspection = this.inspections[i]
      if (it.checked === 1) {
        checked++
        if (it.passed === 1) {
          passed++
        } else {
          failed++
          fails.push(it)
        }
      }
    }
    const total: number = this.inspections.length
    this.passedCount = passed
    this.failedCount = failed
    this.notCheckedCount = total - checked
    this.totalCount = total
    this.progressPct = total > 0 ? Math.round(checked / total * 100) : 0
    this.failedItems = fails
  }

  private isPass(item: Inspection): boolean {
    return item.checked === 1 && item.passed === 1
  }

  private isFail(item: Inspection): boolean {
    return item.checked === 1 && item.passed === 0
  }

  private async onCheck(item: Inspection, isOn: boolean): Promise<void> {
    try {
      item.checked = isOn ? 1 : 0
      if (!isOn) {
        item.passed = 0
      }
      await this.inspectionDao().updateInspection(item)
      this.inspections = this.inspections.slice()
      this.refreshCounts()
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '勾选状态保存失败: ' + e.message })
    }
  }

  private async setPass(item: Inspection, pass: boolean): Promise<void> {
    try {
      item.checked = 1
      item.passed = pass ? 1 : 0
      item.checkDate = todayStr()
      await this.inspectionDao().updateInspection(item)
      this.inspections = this.inspections.slice()
      this.refreshCounts()
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '验收状态保存失败: ' + e.message })
    }
  }

  private async persistNote(item: Inspection): Promise<void> {
    try {
      await this.inspectionDao().updateInspection(item)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '备注保存失败: ' + e.message })
    }
  }

  private async pickPhoto(item: Inspection): Promise<void> {
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext
      const options: photoAccessHelper.PhotoSelectOptions = new photoAccessHelper.PhotoSelectOptions()
      options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE
      options.maxSelectNumber = 1
      const picker: photoAccessHelper.PhotoViewPicker = new photoAccessHelper.PhotoViewPicker()
      const result: photoAccessHelper.PhotoSelectResult = await picker.select(options)
      if (result.photoUris === undefined || result.photoUris.length === 0) {
        return
      }
      const uri: string = result.photoUris[0]
      const destPath: string = await PhotoStore.importFromUri(context, uri)
      if (item.photoPath.length > 0) {
        PhotoStore.delete(item.photoPath)
      }
      item.photoPath = destPath
      await this.inspectionDao().updateInspection(item)
      this.inspections = this.inspections.slice()
      promptAction.showToast({ message: '照片已保存' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionView] pickPhoto failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '照片保存失败: ' + e.message })
    }
  }

  private async importTemplates(): Promise<void> {
    if (this.selectedStageId === 0) {
      promptAction.showToast({ message: '请先选择或创建施工阶段' })
      return
    }
    try {
      const dao: InspectionDao = this.inspectionDao()
      const existing: Inspection[] = await dao.queryByStage(this.selectedStageId)
      if (existing.length > 0) {
        promptAction.showToast({ message: '该阶段已存在验收项，无需重复导入' })
        return
      }
      const count: number = await dao.importTemplatesForStage(this.selectedStageId, this.selectedStageName)
      if (count === 0) {
        promptAction.showToast({ message: '未匹配到「' + this.selectedStageName + '」的标准清单' })
        return
      }
      await this.loadInspections()
      promptAction.showToast({ message: '已导入 ' + count.toString() + ' 项标准清单' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[InspectionView] importTemplates failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '导入失败: ' + e.message })
    }
  }

  @Builder
  itemRow(item: Inspection) {
    Column() {
      Row() {
        Toggle({ type: ToggleType.Checkbox, isOn: item.checked === 1 })
          .width(24)
          .height(24)
          .onChange((isOn: boolean) => {
            this.onCheck(item, isOn)
          })
        Text(item.title)
          .fontSize(14)
          .fontColor(item.checked === 1 ? '#2A2E2C' : '#5A5F5C')
          .layoutWeight(1)
          .margin({ left: 8 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Column() {
        Row({ space: 8 }) {
          Text('合格')
            .fontSize(11)
            .fontColor(this.isPass(item) ? '#FFFFFF' : '#2E7D6F')
            .backgroundColor(this.isPass(item) ? '#2E7D6F' : '#E6F0ED')
            .borderRadius(12)
            .padding({ left: 12, right: 12, top: 4, bottom: 4 })
            .onClick(() => {
              this.setPass(item, true)
            })
          Text('不合格')
            .fontSize(11)
            .fontColor(this.isFail(item) ? '#FFFFFF' : '#E5484D')
            .backgroundColor(this.isFail(item) ? '#E5484D' : '#FDF2F2')
            .borderRadius(12)
            .padding({ left: 12, right: 12, top: 4, bottom: 4 })
            .onClick(() => {
              this.setPass(item, false)
            })
          Blank()
          Text(item.photoPath.length > 0 ? '📷 重拍' : '📷 拍照')
            .fontSize(12)
            .fontColor('#2E7D6F')
            .padding({ left: 6, right: 2 })
            .onClick(() => {
              this.pickPhoto(item)
            })
        }
        .width('100%')

        if (this.isFail(item)) {
          TextInput({ text: item.note, placeholder: '填写整改备注' })
            .width('100%')
            .fontSize(13)
            .height(40)
            .margin({ top: 8 })
            .backgroundColor('#F7F9F8')
            .onChange((v: string) => {
              item.note = v
            })
            .onEditChange((editing: boolean) => {
              if (!editing) {
                this.persistNote(item)
              }
            })
        }

        if (item.photoPath.length > 0) {
          Image(item.photoPath)
            .width(72)
            .height(72)
            .objectFit(ImageFit.Cover)
            .borderRadius(8)
            .margin({ top: 8 })
        }
      }
      .width('100%')
      .padding({ left: 32, top: 8 })
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 10 })
  }

  @Builder
  failedSummary() {
    if (this.failedCount > 0) {
      Column() {
        Text('不合格整改清单（' + this.failedCount.toString() + '）')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#E5484D')
          .width('100%')
        ForEach(this.failedItems, (it: Inspection) => {
          Row() {
            Text('•')
              .fontSize(13)
              .fontColor('#E5484D')
            Column() {
              Text(it.title)
                .fontSize(13)
                .fontColor('#2A2E2C')
              Text(it.note.length > 0 ? '整改：' + it.note : '待填写整改备注')
                .fontSize(11)
                .fontColor('#8A8F8C')
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 6 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
          .padding({ top: 6, bottom: 6 })
        }, (it: Inspection) => 'fail_' + it.id.toString())
      }
      .width('100%')
      .padding(14)
      .backgroundColor('#FDF2F2')
      .borderRadius(12)
      .borderWidth(1)
      .borderColor('#F5D3D3')
      .margin({ top: 4, bottom: 12 })
    }
  }

  @Builder
  stageStats() {
    Column() {
      Row() {
        Column() {
          Text(this.passedCount.toString())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2E7D6F')
          Text('合格')
            .fontSize(11)
            .fontColor('#8A8F8C')
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Column() {
          Text(this.failedCount.toString())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#E5484D')
          Text('不合格')
            .fontSize(11)
            .fontColor('#8A8F8C')
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Column() {
          Text(this.notCheckedCount.toString())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#8A8F8C')
          Text('未检')
            .fontSize(11)
            .fontColor('#8A8F8C')
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      ProgressBar({
        progress: this.progressPct,
        barColor: this.failedCount > 0 ? '#FF8A3D' : '#2E7D6F'
      })
        .margin({ top: 10 })

      Row() {
        Text('已检 ' + (this.passedCount + this.failedCount).toString() + ' / ' + this.totalCount.toString())
          .fontSize(11)
          .fontColor('#8A8F8C')
        Blank()
        Text(this.progressPct.toString() + '%')
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2E7D6F')
      }
      .width('100%')
      .margin({ top: 6 })
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
  }

  build() {
    Column() {
      Row() {
        Text('验收')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A2E2C')
          .layoutWeight(1)
        Button('导入标准清单')
          .fontSize(12)
          .height(32)
          .backgroundColor('#E6F0ED')
          .fontColor('#2E7D6F')
          .onClick(() => this.importTemplates())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 8 })

      if (this.loaded && this.stages.length === 0) {
        EmptyState({ icon: '✅', text: '还没有施工阶段', hint: '请先在「阶段」页新增阶段' })
      } else {
        Scroll() {
          Row() {
            ForEach(this.stages, (s: Stage) => {
              Text(s.name)
                .fontSize(13)
                .fontColor(this.selectedStageId === s.id ? '#FFFFFF' : '#5A5F5C')
                .backgroundColor(this.selectedStageId === s.id ? '#2E7D6F' : '#FFFFFF')
                .borderRadius(16)
                .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                .margin({ right: 8 })
                .onClick(() => this.selectStage(s))
            }, (s: Stage) => 'stg_' + s.id.toString())
          }
          .padding({ left: 16, right: 8 })
        }
        .width('100%')
        .height(42)
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)

        Column() {
          this.stageStats()
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 4 })

        Scroll() {
          Column() {
            if (this.loaded && this.inspections.length === 0) {
              EmptyState({ icon: '📋', text: '该阶段暂无验收项', hint: '点击右上角「导入标准清单」' })
            } else {
              ForEach(this.inspections, (item: Inspection) => {
                this.itemRow(item)
              }, (item: Inspection) => 'insp_' + item.id.toString())
            }
            this.failedSummary()
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 6, bottom: 16 })
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F2F4F3')
  }
}
