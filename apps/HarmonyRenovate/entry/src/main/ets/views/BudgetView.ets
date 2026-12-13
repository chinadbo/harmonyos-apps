import { BusinessError } from '@ohos.base'
import promptAction from '@ohos.promptAction'
import { Project } from '../model/Project'
import { BudgetItem } from '../model/BudgetItem'
import { SPACES, BUDGET_CATEGORIES } from '../model/Enums'
import { DbHelper } from '../db/DbHelper'
import { BudgetDao } from '../db/BudgetDao'
import { BudgetRing } from '../components/BudgetRing'
import { SpaceBars, SpaceTotal } from '../components/SpaceBars'
import { EmptyState } from '../components/EmptyState'
import { formatMoney } from '../util/MoneyUtil'
import { todayStr } from '../util/DateUtil'

@Component
export struct BudgetView {
  @Prop @Watch('onProjectChanged') project: Project = new Project()

  @State allItems: BudgetItem[] = []
  @State items: BudgetItem[] = []
  @State spaceTotals: SpaceTotal[] = []
  @State totalPlanned: number = 0
  @State totalActual: number = 0
  @State filterSpace: string = ''
  @State overCount: number = 0
  @State overAmount: number = 0
  @State loaded: boolean = false

  @State showDialog: boolean = false
  @State editingId: number = 0
  @State fSpace: string = SPACES[0]
  @State fCategory: string = BUDGET_CATEGORIES[0]
  @State fName: string = ''
  @State fPlanned: string = ''
  @State fActual: string = ''
  @State fPayNode: string = ''
  @State fDate: string = ''
  @State showSpaceOpt: boolean = false
  @State showCatOpt: boolean = false

  private editingItem: BudgetItem | null = null

  aboutToAppear(): void {
    this.reload()
  }

  private onProjectChanged(): void {
    this.reload()
  }

  private budgetDao(): BudgetDao {
    return new BudgetDao(DbHelper.getInstance().getStore())
  }

  private async reload(): Promise<void> {
    try {
      const all: BudgetItem[] = await this.budgetDao().queryAll()
      this.allItems = all
      let planned: number = 0
      let actual: number = 0
      let oc: number = 0
      let oa: number = 0
      const map: Map<string, SpaceTotal> = new Map<string, SpaceTotal>()
      for (let i = 0; i < all.length; i++) {
        const it: BudgetItem = all[i]
        planned += it.planned
        actual += it.actual
        if (it.planned > 0 && it.actual > it.planned) {
          oc++
          oa += it.actual - it.planned
        }
        let st: SpaceTotal | undefined = map.get(it.space)
        if (st === undefined) {
          const fresh: SpaceTotal = { space: it.space, planned: 0, actual: 0 }
          map.set(it.space, fresh)
          st = fresh
        }
        st.planned += it.planned
        st.actual += it.actual
      }
      const totals: SpaceTotal[] = []
      for (let i = 0; i < SPACES.length; i++) {
        const st: SpaceTotal | undefined = map.get(SPACES[i])
        if (st !== undefined) {
          totals.push(st)
        }
      }
      this.totalPlanned = planned
      this.totalActual = actual
      this.overCount = oc
      this.overAmount = oa
      this.spaceTotals = totals
      this.applyFilter()
      this.loaded = true
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetView] reload failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '预算数据加载失败' })
      this.loaded = true
    }
  }

  private applyFilter(): void {
    const out: BudgetItem[] = []
    for (let i = 0; i < this.allItems.length; i++) {
      const it: BudgetItem = this.allItems[i]
      if (this.filterSpace.length === 0 || it.space === this.filterSpace) {
        out.push(it)
      }
    }
    this.items = out
  }

  private isOver(item: BudgetItem): boolean {
    return item.planned > 0 && item.actual > item.planned
  }

  private diffText(item: BudgetItem): string {
    const d: number = item.actual - item.planned
    const sign: string = d > 0 ? '+' : ''
    return sign + formatMoney(d)
  }

  private openAdd(): void {
    this.editingId = 0
    this.editingItem = null
    this.fSpace = SPACES[0]
    this.fCategory = BUDGET_CATEGORIES[0]
    this.fName = ''
    this.fPlanned = ''
    this.fActual = ''
    this.fPayNode = ''
    this.fDate = todayStr()
    this.showSpaceOpt = false
    this.showCatOpt = false
    this.showDialog = true
  }

  private openEdit(item: BudgetItem): void {
    this.editingId = item.id
    this.editingItem = item
    this.fSpace = item.space
    this.fCategory = item.category
    this.fName = item.name
    this.fPlanned = item.planned.toString()
    this.fActual = item.actual.toString()
    this.fPayNode = item.payNode
    this.fDate = item.date
    this.showSpaceOpt = false
    this.showCatOpt = false
    this.showDialog = true
  }

  private async submit(): Promise<void> {
    const name: string = this.fName.trim()
    if (name.length === 0) {
      promptAction.showToast({ message: '请输入明细名称' })
      return
    }
    const planned: number = Number.parseFloat(this.fPlanned)
    if (Number.isNaN(planned) || planned < 0) {
      promptAction.showToast({ message: '预算金额需为有效数字' })
      return
    }
    const actual: number = Number.parseFloat(this.fActual)
    if (Number.isNaN(actual) || actual < 0) {
      promptAction.showToast({ message: '实际金额需为有效数字' })
      return
    }
    const date: string = this.fDate.trim().length > 0 ? this.fDate.trim() : todayStr()
    const isEdit: boolean = this.editingId > 0 && this.editingItem !== null
    try {
      if (isEdit) {
        const it: BudgetItem = this.editingItem as BudgetItem
        it.space = this.fSpace
        it.category = this.fCategory
        it.name = name
        it.planned = planned
        it.actual = actual
        it.payNode = this.fPayNode.trim()
        it.date = date
        await this.budgetDao().updateBudget(it)
      } else {
        const it: BudgetItem = new BudgetItem(0, this.fSpace, this.fCategory, name, planned, actual, 0,
          this.fPayNode.trim(), date)
        await this.budgetDao().insertBudget(it)
      }
      this.showDialog = false
      await this.reload()
      promptAction.showToast({ message: isEdit ? '预算已更新' : '已记录一笔' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[BudgetView] submit failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '保存失败: ' + e.message })
    }
  }

  @Builder
  spaceChip(label: string, value: string) {
    Text(label)
      .fontSize(13)
      .fontColor(this.filterSpace === value ? '#FFFFFF' : '#5A5F5C')
      .backgroundColor(this.filterSpace === value ? '#2E7D6F' : '#FFFFFF')
      .borderRadius(16)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .margin({ right: 8 })
      .onClick(() => {
        this.filterSpace = value
        this.applyFilter()
      })
  }

  @Builder
  itemCard(item: BudgetItem) {
    Column() {
      Row() {
        Text(item.name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2A2E2C')
          .layoutWeight(1)
        if (this.isOver(item)) {
          Text('超支')
            .fontSize(10)
            .fontColor('#FFFFFF')
            .backgroundColor('#E5484D')
            .borderRadius(8)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        }
      }
      .width('100%')

      Text(item.space + ' · ' + item.category)
        .fontSize(11)
        .fontColor('#8A8F8C')
        .width('100%')
        .margin({ top: 2 })

      Row() {
        Column() {
          Text('预算')
            .fontSize(10)
            .fontColor('#8A8F8C')
          Text(formatMoney(item.planned))
            .fontSize(13)
            .fontColor('#2A2E2C')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Column() {
          Text('实际')
            .fontSize(10)
            .fontColor('#8A8F8C')
          Text(formatMoney(item.actual))
            .fontSize(13)
            .fontColor(this.isOver(item) ? '#E5484D' : '#2A2E2C')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Column() {
          Text('差额')
            .fontSize(10)
            .fontColor('#8A8F8C')
          Text(this.diffText(item))
            .fontSize(13)
            .fontColor(this.isOver(item) ? '#E5484D' : '#2E7D6F')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 10 })
    .onClick(() => this.openEdit(item))
  }

  @Builder
  editDialog() {
    Column() {
      Column() {
        Text(this.editingId > 0 ? '编辑预算' : '记一笔')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A2E2C')
          .width('100%')
          .margin({ bottom: 14 })

        Scroll() {
          Column() {
            Text('空间')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
            Row() {
              Text(this.fSpace)
                .fontSize(14)
                .fontColor('#2A2E2C')
                .layoutWeight(1)
              Text(this.showSpaceOpt ? '收起' : '选择')
                .fontSize(12)
                .fontColor('#2E7D6F')
            }
            .width('100%')
            .padding(10)
            .backgroundColor('#F5F7F6')
            .borderRadius(8)
            .margin({ top: 6 })
            .onClick(() => {
              this.showSpaceOpt = !this.showSpaceOpt
            })
            if (this.showSpaceOpt) {
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(SPACES, (sp: string) => {
                  Text(sp)
                    .fontSize(12)
                    .fontColor(this.fSpace === sp ? '#FFFFFF' : '#5A5F5C')
                    .backgroundColor(this.fSpace === sp ? '#2E7D6F' : '#F0F3F1')
                    .borderRadius(14)
                    .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                    .margin({ right: 6, top: 6, bottom: 2 })
                    .onClick(() => {
                      this.fSpace = sp
                      this.showSpaceOpt = false
                    })
                }, (sp: string) => 'sp_' + sp)
              }
              .width('100%')
            }

            Text('品类')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
              .margin({ top: 12 })
            Row() {
              Text(this.fCategory)
                .fontSize(14)
                .fontColor('#2A2E2C')
                .layoutWeight(1)
              Text(this.showCatOpt ? '收起' : '选择')
                .fontSize(12)
                .fontColor('#2E7D6F')
            }
            .width('100%')
            .padding(10)
            .backgroundColor('#F5F7F6')
            .borderRadius(8)
            .margin({ top: 6 })
            .onClick(() => {
              this.showCatOpt = !this.showCatOpt
            })
            if (this.showCatOpt) {
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(BUDGET_CATEGORIES, (cat: string) => {
                  Text(cat)
                    .fontSize(12)
                    .fontColor(this.fCategory === cat ? '#FFFFFF' : '#5A5F5C')
                    .backgroundColor(this.fCategory === cat ? '#2E7D6F' : '#F0F3F1')
                    .borderRadius(14)
                    .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                    .margin({ right: 6, top: 6, bottom: 2 })
                    .onClick(() => {
                      this.fCategory = cat
                      this.showCatOpt = false
                    })
                }, (cat: string) => 'cat_' + cat)
              }
              .width('100%')
            }

            Text('明细名称')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
              .margin({ top: 12 })
            TextInput({ placeholder: '如：客厅地砖', text: this.fName })
              .fontSize(14)
              .height(42)
              .margin({ top: 6 })
              .onChange((v: string) => {
                this.fName = v
              })

            Row({ space: 10 }) {
              Column() {
                Text('预算(元)')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: '0', text: this.fPlanned })
                  .type(InputType.Number)
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.fPlanned = v
                  })
              }
              .layoutWeight(1)

              Column() {
                Text('实际(元)')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: '0', text: this.fActual })
                  .type(InputType.Number)
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.fActual = v
                  })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .margin({ top: 12 })

            Text('付款节点')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
              .margin({ top: 12 })
            TextInput({ placeholder: '定金 / 中期 / 尾款', text: this.fPayNode })
              .fontSize(14)
              .height(42)
              .margin({ top: 6 })
              .onChange((v: string) => {
                this.fPayNode = v
              })

            Text('日期')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
              .margin({ top: 12 })
            TextInput({ placeholder: 'YYYY-MM-DD', text: this.fDate })
              .fontSize(14)
              .height(42)
              .margin({ top: 6, bottom: 4 })
              .onChange((v: string) => {
                this.fDate = v
              })
          }
          .width('100%')
        }
        .constraintSize({ maxHeight: 380 })
        .scrollBar(BarState.Off)

        Row({ space: 10 }) {
          Button('取消')
            .fontSize(14)
            .height(42)
            .layoutWeight(1)
            .backgroundColor('#F0F3F1')
            .fontColor('#2A2E2C')
            .onClick(() => {
              this.showDialog = false
            })
          Button('保存')
            .fontSize(14)
            .height(42)
            .layoutWeight(1)
            .backgroundColor('#2E7D6F')
            .fontColor('#FFFFFF')
            .onClick(() => this.submit())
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

  build() {
    Stack() {
      Stack({ alignContent: Alignment.BottomEnd }) {
        Column() {
          Row() {
            Text('预算')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2A2E2C')
              .layoutWeight(1)
            Text(formatMoney(this.totalActual) + ' / ' + formatMoney(this.project.totalBudget))
              .fontSize(12)
              .fontColor('#8A8F8C')
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 8 })

          Scroll() {
            Column({ space: 12 }) {
              Column() {
                BudgetRing({
                  planned: this.totalPlanned,
                  actual: this.totalActual,
                  budget: this.project.totalBudget
                })
              }
              .width('100%')
              .padding(8)
              .backgroundColor('#FFFFFF')
              .borderRadius(14)

              Column() {
                SpaceBars({ spaceTotals: this.spaceTotals })
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .backgroundColor('#FFFFFF')
              .borderRadius(14)

              if (this.overCount > 0) {
                Row() {
                  Text('⚠️')
                    .fontSize(14)
                  Text(this.overCount.toString() + ' 项超支，合计 ' + formatMoney(this.overAmount))
                    .fontSize(12)
                    .fontColor('#E5484D')
                    .margin({ left: 6 })
                    .layoutWeight(1)
                }
                .width('100%')
                .padding({ left: 12, right: 12, top: 10, bottom: 10 })
                .backgroundColor('#FDF2F2')
                .borderRadius(10)
              }

              Scroll() {
                Row() {
                  this.spaceChip('全部', '')
                  ForEach(SPACES, (sp: string) => {
                    this.spaceChip(sp, sp)
                  }, (sp: string) => 'fsp_' + sp)
                }
              }
              .width('100%')
              .height(34)
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)

              if (this.loaded && this.items.length === 0) {
                EmptyState({ icon: '💰', text: '还没有预算明细', hint: '点击右下角「＋ 记一笔」' })
              } else {
                Column() {
                  ForEach(this.items, (item: BudgetItem) => {
                    this.itemCard(item)
                  }, (item: BudgetItem) => 'bi_' + item.id.toString())
                }
                .width('100%')
              }
            }
            .width('100%')
            .padding({ left: 16, right: 16, bottom: 90 })
          }
          .layoutWeight(1)
          .width('100%')
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F2F4F3')

        Button('＋ 记一笔')
          .fontSize(15)
          .fontColor('#FFFFFF')
          .backgroundColor('#2E7D6F')
          .height(48)
          .borderRadius(24)
          .padding({ left: 22, right: 22 })
          .margin({ right: 16, bottom: 20 })
          .onClick(() => this.openAdd())
      }
      .width('100%')
      .height('100%')

      if (this.showDialog) {
        this.editDialog()
      }
    }
    .width('100%')
    .height('100%')
  }
}
