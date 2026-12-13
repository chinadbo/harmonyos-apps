import common from '@ohos.app.ability.common'
import relationalStore from '@ohos.relationalStore'
import promptAction from '@ohos.promptAction'
import { BusinessError } from '@ohos.base'

import { Project } from '../model/Project'
import { DbHelper } from '../db/DbHelper'
import { StageDao } from '../db/StageDao'
import { BudgetDao } from '../db/BudgetDao'

import { OverviewView } from '../views/OverviewView'
import { StageView } from '../views/StageView'
import { BudgetView } from '../views/BudgetView'
import { MaterialView } from '../views/MaterialView'
import { InspectionView } from '../views/InspectionView'
import { ProfileView } from '../views/ProfileView'

import { todayStr, addDays, daysBetween, parseDate, formatDate } from '../util/DateUtil'

@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @State project: Project = new Project()
  @State readyToShow: boolean = false
  @State hasProject: boolean = false
  @State showSetup: boolean = false
  @State initError: string = ''

  @State formName: string = ''
  @State formStart: string = ''
  @State formEnd: string = ''
  @State formBudget: string = ''
  @State formArea: string = ''

  private inited: boolean = false

  aboutToAppear(): void {
    this.formStart = todayStr()
    this.formEnd = addDays(todayStr(), 120)
    this.bootstrap()
  }

  onPageShow(): void {
    if (this.inited) {
      this.reloadProject()
    }
  }

  private async bootstrap(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await DbHelper.getInstance().init(context)
      this.inited = true
      const has: boolean = await this.loadProjectInternal()
      this.readyToShow = true
      if (has) {
        this.hasProject = true
      } else {
        this.showSetup = true
      }
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[Index] bootstrap failed: code=${e.code} message=${e.message}`)
      this.initError = e.message
      this.readyToShow = true
    }
  }

  private async loadProjectInternal(): Promise<boolean> {
    const store: relationalStore.RdbStore = DbHelper.getInstance().getStore()
    const rs: relationalStore.ResultSet = await store.querySql('SELECT * FROM project ORDER BY id ASC LIMIT 1')
    try {
      if (rs.goToFirstRow()) {
        this.project = new Project(
          rs.getLong(rs.getColumnIndex('id')),
          rs.getString(rs.getColumnIndex('name')),
          rs.getString(rs.getColumnIndex('start_date')),
          rs.getString(rs.getColumnIndex('end_date')),
          rs.getDouble(rs.getColumnIndex('total_budget')),
          rs.getDouble(rs.getColumnIndex('area')),
          rs.getString(rs.getColumnIndex('note'))
        )
        return true
      }
      return false
    } finally {
      rs.close()
    }
  }

  private async reloadProject(): Promise<void> {
    try {
      const has: boolean = await this.loadProjectInternal()
      if (has) {
        this.hasProject = true
      }
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[Index] reloadProject failed: code=${e.code} message=${e.message}`)
    }
  }

  private isValidDate(s: string): boolean {
    if (s.length !== 10) {
      return false
    }
    if (s.charAt(4) !== '-' || s.charAt(7) !== '-') {
      return false
    }
    const d: Date = parseDate(s)
    if (Number.isNaN(d.getTime())) {
      return false
    }
    return formatDate(d) === s
  }

  private async submitSetup(): Promise<void> {
    const name: string = this.formName.trim()
    if (name.length === 0) {
      promptAction.showToast({ message: '请输入项目名称' })
      return
    }
    if (!this.isValidDate(this.formStart)) {
      promptAction.showToast({ message: '开工日格式应为 YYYY-MM-DD' })
      return
    }
    if (!this.isValidDate(this.formEnd)) {
      promptAction.showToast({ message: '预计完工格式应为 YYYY-MM-DD' })
      return
    }
    if (daysBetween(this.formStart, this.formEnd) <= 0) {
      promptAction.showToast({ message: '预计完工应晚于开工日' })
      return
    }
    const budget: number = Number.parseFloat(this.formBudget)
    if (Number.isNaN(budget) || budget < 0) {
      promptAction.showToast({ message: '总预算需为有效数字' })
      return
    }
    const area: number = Number.parseFloat(this.formArea)
    if (Number.isNaN(area) || area <= 0) {
      promptAction.showToast({ message: '面积需为有效数字' })
      return
    }
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore()
      const values: relationalStore.ValuesBucket = {
        name: name,
        start_date: this.formStart,
        end_date: this.formEnd,
        total_budget: budget,
        area: area,
        note: ''
      }
      const rowId: number = await store.insert('project', values)
      const stageDao = new StageDao(store)
      await stageDao.importTemplates(this.formStart, this.formEnd, budget)
      const budgetDao = new BudgetDao(store)
      await budgetDao.importPresets()

      this.project = new Project(rowId, name, this.formStart, this.formEnd, budget, area, '')
      this.hasProject = true
      this.readyToShow = true
      this.showSetup = false
      promptAction.showToast({ message: '项目创建成功' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[Index] submitSetup failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '创建失败: ' + e.message })
    }
  }

  @Builder
  tabBarBuilder(index: number, emoji: string, name: string) {
    Column() {
      Text(emoji)
        .fontSize(20)
      Text(name)
        .fontSize(10)
        .fontColor(this.currentIndex === index ? '#2E7D6F' : '#8A8F8C')
        .margin({ top: 2 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  setupOverlay() {
    Column() {
      Column() {
        Text('新建项目')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A2E2C')
          .width('100%')
          .margin({ bottom: 4 })
        Text('让我们一起跟踪你的装修进度')
          .fontSize(12)
          .fontColor('#8A8F8C')
          .width('100%')
          .margin({ bottom: 16 })

        Text('项目名称')
          .fontSize(12)
          .fontColor('#5A5F5C')
          .width('100%')
        TextInput({ placeholder: '如：新家装修', text: this.formName })
          .fontSize(14)
          .height(44)
          .margin({ top: 6, bottom: 12 })
          .onChange((value: string) => {
            this.formName = value
          })

        Text('开工日')
          .fontSize(12)
          .fontColor('#5A5F5C')
          .width('100%')
        TextInput({ placeholder: 'YYYY-MM-DD', text: this.formStart })
          .fontSize(14)
          .height(44)
          .margin({ top: 6, bottom: 12 })
          .onChange((value: string) => {
            this.formStart = value
          })

        Text('预计完工')
          .fontSize(12)
          .fontColor('#5A5F5C')
          .width('100%')
        TextInput({ placeholder: 'YYYY-MM-DD', text: this.formEnd })
          .fontSize(14)
          .height(44)
          .margin({ top: 6, bottom: 12 })
          .onChange((value: string) => {
            this.formEnd = value
          })

        Row({ space: 12 }) {
          Column() {
            Text('总预算(元)')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
            TextInput({ placeholder: '0', text: this.formBudget })
              .type(InputType.Number)
              .fontSize(14)
              .height(44)
              .margin({ top: 6 })
              .onChange((value: string) => {
                this.formBudget = value
              })
          }
          .layoutWeight(1)

          Column() {
            Text('面积(m²)')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
            TextInput({ placeholder: '0', text: this.formArea })
              .type(InputType.Number)
              .fontSize(14)
              .height(44)
              .margin({ top: 6 })
              .onChange((value: string) => {
                this.formArea = value
              })
          }
          .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        Button('创建项目')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .height(46)
          .width('100%')
          .backgroundColor('#2E7D6F')
          .fontColor('#FFFFFF')
          .margin({ top: 22 })
          .onClick(() => this.submitSetup())
      }
      .width('88%')
      .padding(22)
      .backgroundColor('#FFFFFF')
      .borderRadius(18)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#99000000')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Stack() {
      Column() {
        if (this.hasProject) {
          Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
            TabContent() {
              OverviewView({ project: this.project })
            }
            .tabBar(this.tabBarBuilder(0, '📊', '概览'))

            TabContent() {
              StageView({ project: this.project })
            }
            .tabBar(this.tabBarBuilder(1, '🔨', '阶段'))

            TabContent() {
              BudgetView({ project: this.project })
            }
            .tabBar(this.tabBarBuilder(2, '💰', '预算'))

            TabContent() {
              MaterialView({ project: this.project })
            }
            .tabBar(this.tabBarBuilder(3, '🧱', '材料'))

            TabContent() {
              InspectionView({ project: this.project })
            }
            .tabBar(this.tabBarBuilder(4, '✅', '验收'))

            TabContent() {
              ProfileView({ project: this.project })
            }
            .tabBar(this.tabBarBuilder(5, '👤', '我的'))
          }
          .width('100%')
          .height('100%')
          .barMode(BarMode.Fixed)
          .barHeight(56)
          .scrollable(false)
          .onChange((index: number) => {
            this.currentIndex = index
            this.reloadProject()
          })
        } else if (this.initError.length > 0) {
          Column() {
            Text('初始化失败')
              .fontSize(16)
              .fontColor('#E5484D')
            Text(this.initError)
              .fontSize(12)
              .fontColor('#8A8F8C')
              .margin({ top: 8 })
              .textAlign(TextAlign.Center)
            Button('重试')
              .fontSize(14)
              .margin({ top: 16 })
              .onClick(() => {
                this.initError = ''
                this.bootstrap()
              })
          }
          .width('100%')
          .height('100%')
          .padding(24)
          .justifyContent(FlexAlign.Center)
        } else if (!this.readyToShow) {
          Column() {
            LoadingProgress()
              .width(48)
              .height(48)
            Text('正在加载…')
              .fontSize(12)
              .fontColor('#8A8F8C')
              .margin({ top: 8 })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F2F4F3')

      if (this.showSetup) {
        this.setupOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }
}
