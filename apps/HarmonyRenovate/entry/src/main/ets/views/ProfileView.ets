import common from '@ohos.app.ability.common'
import preferences from '@ohos.data.preferences'
import util from '@ohos.util'
import { BusinessError } from '@ohos.base'
import promptAction from '@ohos.promptAction'

import { Project } from '../model/Project'
import { PhotoItem } from '../model/PhotoItem'
import { DbHelper } from '../db/DbHelper'
import { StageDao } from '../db/StageDao'
import { BudgetDao } from '../db/BudgetDao'
import { MaterialDao } from '../db/MaterialDao'
import { InspectionDao } from '../db/InspectionDao'
import { PhotoDao } from '../db/PhotoDao'
import { StatCard } from '../components/StatCard'
import { PhotoGrid } from '../components/PhotoGrid'
import { BasicDataSource } from '../util/IdSource'
import { NotifyService } from '../service/NotifyService'
import { PhotoStore } from '../service/PhotoStore'
import { formatMoney } from '../util/MoneyUtil'
import { parseDate, formatDate, daysBetween } from '../util/DateUtil'

interface PrivacyScopeItem {
  category: string
  title: string
  detail: string
  storage: string
  uploaded: boolean
}

interface PrivacyPermItem {
  name: string
  scene: string
}

interface PrivacyDoc {
  title: string
  appName: string
  version: string
  updatedAt: string
  summary: string
  dataScope: PrivacyScopeItem[]
  permissions: PrivacyPermItem[]
  thirdPartySdk: string
  network: string
  uninstall: string
  contact: string
}

@Component
export struct ProfileView {
  @Prop @Watch('onProjectChanged') project: Project = new Project()

  @State pName: string = ''
  @State pStart: string = ''
  @State pEnd: string = ''
  @State pArea: number = 0
  @State pBudget: number = 0

  @State stageCount: number = 0
  @State budgetCount: number = 0
  @State materialCount: number = 0
  @State inspectionCount: number = 0
  @State photoCount: number = 0

  @State notifyOn: boolean = true
  @State previewPath: string = ''
  @State privacyText: string = ''

  @State showEditDialog: boolean = false
  @State eName: string = ''
  @State eStart: string = ''
  @State eEnd: string = ''
  @State eArea: string = ''
  @State eBudget: string = ''
  @State showPrivacyDialog: boolean = false
  @State photoDataSource: BasicDataSource = new BasicDataSource()

  aboutToAppear(): void {
    this.syncFromProject()
    this.loadStats()
    this.loadPhotos()
    this.loadNotify()
  }

  private onProjectChanged(): void {
    this.syncFromProject()
  }

  private syncFromProject(): void {
    this.pName = this.project.name
    this.pStart = this.project.startDate
    this.pEnd = this.project.endDate
    this.pArea = this.project.area
    this.pBudget = this.project.totalBudget
  }

  private async loadStats(): Promise<void> {
    try {
      const store = DbHelper.getInstance().getStore()
      const stages = await new StageDao(store).queryAll()
      const budgets = await new BudgetDao(store).queryAll()
      const materials = await new MaterialDao(store).queryAll()
      const inspections = await new InspectionDao(store).queryAll()
      const photoCnt: number = await new PhotoDao(store).count()
      this.stageCount = stages.length
      this.budgetCount = budgets.length
      this.materialCount = materials.length
      this.inspectionCount = inspections.length
      this.photoCount = photoCnt
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[ProfileView] loadStats failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '统计数据加载失败' })
    }
  }

  private async loadPhotos(): Promise<void> {
    try {
      const store = DbHelper.getInstance().getStore()
      const photos: PhotoItem[] = await new PhotoDao(store).queryAll()
      const ds: BasicDataSource = new BasicDataSource()
      ds.setData(photos)
      this.photoDataSource = ds
      this.photoCount = photos.length
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[ProfileView] loadPhotos failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '照片加载失败' })
    }
  }

  private async loadNotify(): Promise<void> {
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext
      const pref: preferences.Preferences = await preferences.getPreferences(context, 'renovate_setting')
      const v = await pref.get('notify_on', true)
      this.notifyOn = v as boolean
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[ProfileView] loadNotify failed: code=${e.code} message=${e.message}`)
    }
  }

  private async onNotifyToggle(isOn: boolean): Promise<void> {
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext
      if (isOn) {
        await NotifyService.requestEnable(context)
      }
      const pref: preferences.Preferences = await preferences.getPreferences(context, 'renovate_setting')
      await pref.put('notify_on', isOn)
      await pref.flush()
      this.notifyOn = isOn
      promptAction.showToast({ message: isOn ? '通知提醒已开启' : '通知提醒已关闭' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[ProfileView] onNotifyToggle failed: code=${e.code} message=${e.message}`)
      this.notifyOn = !isOn
      promptAction.showToast({ message: '通知设置失败: ' + e.message })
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

  private openEditDialog(): void {
    this.eName = this.pName
    this.eStart = this.pStart
    this.eEnd = this.pEnd
    this.eArea = this.pArea > 0 ? this.pArea.toString() : ''
    this.eBudget = this.pBudget.toString()
    this.showEditDialog = true
  }

  private async saveProject(): Promise<void> {
    const name: string = this.eName.trim()
    if (name.length === 0) {
      promptAction.showToast({ message: '请输入项目名称' })
      return
    }
    if (!this.isValidDate(this.eStart)) {
      promptAction.showToast({ message: '开工日格式应为 YYYY-MM-DD' })
      return
    }
    if (!this.isValidDate(this.eEnd)) {
      promptAction.showToast({ message: '完工日格式应为 YYYY-MM-DD' })
      return
    }
    if (daysBetween(this.eStart, this.eEnd) <= 0) {
      promptAction.showToast({ message: '完工日应晚于开工日' })
      return
    }
    const area: number = Number.parseFloat(this.eArea)
    if (Number.isNaN(area) || area <= 0) {
      promptAction.showToast({ message: '面积需为有效数字' })
      return
    }
    const budget: number = Number.parseFloat(this.eBudget)
    if (Number.isNaN(budget) || budget < 0) {
      promptAction.showToast({ message: '总预算需为有效数字' })
      return
    }
    try {
      const store = DbHelper.getInstance().getStore()
      await store.executeSql(
        'UPDATE project SET name = ?, start_date = ?, end_date = ?, total_budget = ?, area = ? WHERE id = ?',
        [name, this.eStart.trim(), this.eEnd.trim(), budget, area, this.project.id])
      this.pName = name
      this.pStart = this.eStart.trim()
      this.pEnd = this.eEnd.trim()
      this.pArea = area
      this.pBudget = budget
      this.showEditDialog = false
      promptAction.showToast({ message: '项目信息已更新' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[ProfileView] saveProject failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '保存失败: ' + e.message })
    }
  }

  private async openPrivacy(): Promise<void> {
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext
      const bytes: Uint8Array = await context.resourceManager.getRawFileContent('privacy_statement.json')
      const decoder: util.TextDecoder = util.TextDecoder.create('utf-8')
      const raw: string = decoder.decodeToString(bytes)
      let text: string = raw
      try {
        const doc: PrivacyDoc = JSON.parse(raw) as PrivacyDoc
        text = this.buildPrivacyText(doc)
      } catch (parseErr) {
        text = raw
      }
      this.privacyText = text
      this.showPrivacyDialog = true
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[ProfileView] openPrivacy failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '隐私声明读取失败: ' + e.message })
    }
  }

  private buildPrivacyText(doc: PrivacyDoc): string {
    let s: string = ''
    s += doc.title + '\n'
    s += doc.appName + '  v' + doc.version + '（更新于 ' + doc.updatedAt + '）\n\n'
    s += doc.summary + '\n\n'
    s += '【数据范围】\n'
    for (let i = 0; i < doc.dataScope.length; i++) {
      const d: PrivacyScopeItem = doc.dataScope[i]
      s += (i + 1) + '. ' + d.title + '：' + d.detail + '\n'
      s += '   存储：' + d.storage + '；上传服务器：' + (d.uploaded ? '是' : '否') + '\n'
    }
    s += '\n【权限使用】\n'
    for (let i = 0; i < doc.permissions.length; i++) {
      const p: PrivacyPermItem = doc.permissions[i]
      s += p.name + '：' + p.scene + '\n'
    }
    s += '\n【第三方 SDK】\n' + doc.thirdPartySdk + '\n'
    s += '\n【网络】\n' + doc.network + '\n'
    s += '\n【卸载】\n' + doc.uninstall + '\n'
    s += '\n联系方式：' + doc.contact + '\n'
    return s
  }

  private confirmClear(): void {
    AlertDialog.show({
      title: '清空数据',
      message: '将删除全部阶段、预算、材料、验收与照片数据（保留项目基础信息），是否继续？',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '继续',
        fontColor: '#E5484D',
        action: () => {
          this.confirmClearSecond()
        }
      }
    })
  }

  private confirmClearSecond(): void {
    AlertDialog.show({
      title: '再次确认',
      message: '此操作不可恢复！确定要清空全部业务数据吗？',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确认清空',
        fontColor: '#E5484D',
        action: () => {
          this.doClearAll()
        }
      }
    })
  }

  private async doClearAll(): Promise<void> {
    try {
      const store = DbHelper.getInstance().getStore()
      const photos: PhotoItem[] = await new PhotoDao(store).queryAll()
      for (let i = 0; i < photos.length; i++) {
        PhotoStore.delete(photos[i].path)
      }
      await store.executeSql('DELETE FROM inspection')
      await store.executeSql('DELETE FROM photo')
      await store.executeSql('DELETE FROM material')
      await store.executeSql('DELETE FROM budget_item')
      await store.executeSql('DELETE FROM stage')
      this.previewPath = ''
      await this.loadStats()
      await this.loadPhotos()
      promptAction.showToast({ message: '数据已清空' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[ProfileView] doClearAll failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '清空失败: ' + e.message })
    }
  }

  @Builder
  infoItem(label: string, value: string) {
    Column() {
      Text(label)
        .fontSize(11)
        .fontColor('#8A8F8C')
      Text(value)
        .fontSize(14)
        .fontColor('#2A2E2C')
        .margin({ top: 3 })
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1)
  }

  @Builder
  projectEditDialog() {
    Column() {
      Column() {
        Text('编辑项目信息')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A2E2C')
          .width('100%')
          .margin({ bottom: 14 })

        Scroll() {
          Column() {
            Text('项目名称')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
            TextInput({ placeholder: '项目名称', text: this.eName })
              .fontSize(14)
              .height(42)
              .margin({ top: 6 })
              .onChange((v: string) => {
                this.eName = v
              })

            Row({ space: 10 }) {
              Column() {
                Text('开工日')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: 'YYYY-MM-DD', text: this.eStart })
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.eStart = v
                  })
              }
              .layoutWeight(1)
              Column() {
                Text('完工日')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: 'YYYY-MM-DD', text: this.eEnd })
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.eEnd = v
                  })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .margin({ top: 12 })

            Row({ space: 10 }) {
              Column() {
                Text('面积(m²)')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: '0', text: this.eArea })
                  .type(InputType.Number)
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.eArea = v
                  })
              }
              .layoutWeight(1)
              Column() {
                Text('总预算(元)')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: '0', text: this.eBudget })
                  .type(InputType.Number)
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.eBudget = v
                  })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .margin({ top: 12, bottom: 4 })
          }
          .width('100%')
        }
        .constraintSize({ maxHeight: 360 })
        .scrollBar(BarState.Off)

        Row({ space: 10 }) {
          Button('取消')
            .fontSize(14)
            .height(42)
            .layoutWeight(1)
            .backgroundColor('#F0F3F1')
            .fontColor('#2A2E2C')
            .onClick(() => {
              this.showEditDialog = false
            })
          Button('保存')
            .fontSize(14)
            .height(42)
            .layoutWeight(1)
            .backgroundColor('#2E7D6F')
            .fontColor('#FFFFFF')
            .onClick(() => this.saveProject())
        }
        .width('100%')
        .margin({ top: 16 })
      }
      .width('88%')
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

  @Builder
  privacyDialog() {
    Column() {
      Column() {
        Text('隐私声明')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A2E2C')
          .width('100%')
        Scroll() {
          Text(this.privacyText)
            .fontSize(13)
            .fontColor('#3A3F3C')
            .lineHeight(20)
            .width('100%')
            .textAlign(TextAlign.Start)
        }
        .constraintSize({ maxHeight: 460 })
        .scrollBar(BarState.Off)
        .margin({ top: 12 })

        Button('我知道了')
          .fontSize(14)
          .height(44)
          .width('100%')
          .backgroundColor('#2E7D6F')
          .fontColor('#FFFFFF')
          .margin({ top: 16 })
          .onClick(() => {
            this.showPrivacyDialog = false
          })
      }
      .width('90%')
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

  @Builder
  previewOverlay() {
    Stack() {
      Image(this.previewPath)
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Contain)
      Text('点击任意位置关闭')
        .fontSize(12)
        .fontColor('#FFFFFF')
        .opacity(0.7)
        .position({ x: 0, y: 24 })
        .width('100%')
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
    .onClick(() => {
      this.previewPath = ''
    })
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 12 }) {
          // 项目信息卡
          Column() {
            Row() {
              Text('项目信息')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#2A2E2C')
                .layoutWeight(1)
              Text('编辑')
                .fontSize(12)
                .fontColor('#2E7D6F')
                .padding(4)
                .onClick(() => this.openEditDialog())
            }
            .width('100%')

            Text(this.pName.length > 0 ? this.pName : '未命名项目')
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1A1A1A')
              .width('100%')
              .margin({ top: 10 })

            Row() {
              this.infoItem('开工', this.pStart.length > 0 ? this.pStart : '—')
              this.infoItem('完工', this.pEnd.length > 0 ? this.pEnd : '—')
            }
            .width('100%')
            .margin({ top: 12 })

            Row() {
              this.infoItem('面积', this.pArea.toString() + ' m²')
              this.infoItem('总预算', formatMoney(this.pBudget))
            }
            .width('100%')
            .margin({ top: 10 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)

          // 数据统计
          Column() {
            Text('数据统计')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#2A2E2C')
              .width('100%')
              .margin({ bottom: 10 })
            Row({ space: 10 }) {
              Column() {
                StatCard({ label: '阶段', value: this.stageCount.toString(), accent: '#2E7D6F' })
              }
              .layoutWeight(1)
              Column() {
                StatCard({ label: '预算项', value: this.budgetCount.toString(), accent: '#FF8A3D' })
              }
              .layoutWeight(1)
              Column() {
                StatCard({ label: '材料', value: this.materialCount.toString(), accent: '#3A6DF0' })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)

            Row({ space: 10 }) {
              Column() {
                StatCard({ label: '验收项', value: this.inspectionCount.toString(), accent: '#8E44AD' })
              }
              .layoutWeight(1)
              Column() {
                StatCard({ label: '照片', value: this.photoCount.toString(), accent: '#2E7D6F' })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .margin({ top: 10 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)

          // 照片墙
          Column() {
            Row() {
              Text('照片墙')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#2A2E2C')
                .layoutWeight(1)
              Text(this.photoCount.toString() + ' 张')
                .fontSize(12)
                .fontColor('#8A8F8C')
            }
            .width('100%')
            .margin({ bottom: 10 })

            Column() {
              PhotoGrid({
                dataSource: this.photoDataSource,
                onPhotoClick: (item: PhotoItem) => {
                  this.previewPath = item.path
                }
              })
            }
            .width('100%')
            .height(240)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)

          // 设置
          Column() {
            Row() {
              Column() {
                Text('到货 / 验收提醒')
                  .fontSize(14)
                  .fontColor('#2A2E2C')
                Text('开启后可在到货日收到本地通知')
                  .fontSize(11)
                  .fontColor('#8A8F8C')
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.notifyOn })
                .onChange((isOn: boolean) => {
                  this.onNotifyToggle(isOn)
                })
            }
            .width('100%')

            Divider()
              .color('#EEF1EF')
              .margin({ top: 12, bottom: 12 })

            Row() {
              Text('隐私声明')
                .fontSize(14)
                .fontColor('#2A2E2C')
                .layoutWeight(1)
              Text('查看 ▸')
                .fontSize(13)
                .fontColor('#2E7D6F')
            }
            .width('100%')
            .onClick(() => this.openPrivacy())
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)

          // 危险操作
          Column() {
            Row() {
              Column() {
                Text('清空数据')
                  .fontSize(14)
                  .fontColor('#E5484D')
                Text('删除全部阶段 / 预算 / 材料 / 验收 / 照片')
                  .fontSize(11)
                  .fontColor('#8A8F8C')
                  .margin({ top: 2 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text('清空 ▸')
                .fontSize(13)
                .fontColor('#E5484D')
            }
            .width('100%')
            .onClick(() => this.confirmClear())
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 24 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)

      if (this.showEditDialog) {
        this.projectEditDialog()
      }

      if (this.showPrivacyDialog) {
        this.privacyDialog()
      }

      if (this.previewPath.length > 0) {
        this.previewOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F2F4F3')
  }
}
