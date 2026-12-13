import { BusinessError } from '@ohos.base'
import promptAction from '@ohos.promptAction'
import { Project } from '../model/Project'
import { Material } from '../model/Material'
import { SPACES, MATERIAL_STATUS_LABELS, MaterialStatus } from '../model/Enums'
import { DbHelper } from '../db/DbHelper'
import { MaterialDao } from '../db/MaterialDao'
import { EmptyState } from '../components/EmptyState'
import { formatMoney } from '../util/MoneyUtil'
import { todayStr, addDays } from '../util/DateUtil'

@Component
export struct MaterialView {
  @Prop @Watch('onProjectChanged') project: Project = new Project()

  @State allMaterials: Material[] = []
  @State items: Material[] = []
  @State counts: number[] = [0, 0, 0, 0]
  @State totalCount: number = 0
  @State arrivalToday: number = 0
  @State filterStatus: number = -1
  @State filterSpace: string = ''
  @State loaded: boolean = false

  @State showDialog: boolean = false
  @State editingId: number = 0
  @State fName: string = ''
  @State fBrand: string = ''
  @State fSpec: string = ''
  @State fSpace: string = SPACES[0]
  @State fQty: string = ''
  @State fUnit: string = ''
  @State fPrice: string = ''
  @State fArrive: string = ''
  @State showSpaceOpt: boolean = false

  private editingItem: Material | null = null

  aboutToAppear(): void {
    this.reload()
  }

  private onProjectChanged(): void {
    this.reload()
  }

  private materialDao(): MaterialDao {
    return new MaterialDao(DbHelper.getInstance().getStore())
  }

  private async reload(): Promise<void> {
    try {
      const all: Material[] = await this.materialDao().queryAll()
      this.allMaterials = all
      const c: number[] = [0, 0, 0, 0]
      let arrival: number = 0
      const today: string = todayStr()
      for (let i = 0; i < all.length; i++) {
        const m: Material = all[i]
        if (m.status >= 0 && m.status <= 3) {
          c[m.status] = c[m.status] + 1
        }
        if (m.status < 2 && m.arriveDate === today) {
          arrival++
        }
      }
      this.counts = c
      this.totalCount = all.length
      this.arrivalToday = arrival
      this.applyFilter()
      this.loaded = true
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[MaterialView] reload failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '材料数据加载失败' })
      this.loaded = true
    }
  }

  private applyFilter(): void {
    const out: Material[] = []
    for (let i = 0; i < this.allMaterials.length; i++) {
      const m: Material = this.allMaterials[i]
      if (this.filterStatus >= 0 && m.status !== this.filterStatus) {
        continue
      }
      if (this.filterSpace.length > 0 && m.space !== this.filterSpace) {
        continue
      }
      out.push(m)
    }
    this.items = out
  }

  private statusLabel(status: number): string {
    if (status >= 0 && status < MATERIAL_STATUS_LABELS.length) {
      return MATERIAL_STATUS_LABELS[status]
    }
    return '未知'
  }

  private statusColor(status: number): string {
    if (status === MaterialStatus.ORDERED) {
      return '#FF8A3D'
    }
    if (status === MaterialStatus.ARRIVED) {
      return '#2E7D6F'
    }
    if (status === MaterialStatus.INSTALLED) {
      return '#3A6DF0'
    }
    return '#8A8F8C'
  }

  private nextLabel(status: number): string {
    if (status >= 0 && status < MATERIAL_STATUS_LABELS.length - 1) {
      return MATERIAL_STATUS_LABELS[status + 1]
    }
    return ''
  }

  private brandSpec(m: Material): string {
    let s: string = ''
    if (m.brand.length > 0) {
      s = m.brand
    }
    if (m.spec.length > 0) {
      if (s.length > 0) {
        s += ' · '
      }
      s += m.spec
    }
    if (s.length === 0) {
      s = '—'
    }
    return s
  }

  private openAdd(): void {
    this.editingId = 0
    this.editingItem = null
    this.fName = ''
    this.fBrand = ''
    this.fSpec = ''
    this.fSpace = SPACES[0]
    this.fQty = ''
    this.fUnit = ''
    this.fPrice = ''
    this.fArrive = addDays(todayStr(), 5)
    this.showSpaceOpt = false
    this.showDialog = true
  }

  private openEdit(m: Material): void {
    this.editingId = m.id
    this.editingItem = m
    this.fName = m.name
    this.fBrand = m.brand
    this.fSpec = m.spec
    this.fSpace = m.space
    this.fQty = m.qty.toString()
    this.fUnit = m.unit
    this.fPrice = m.unitPrice.toString()
    this.fArrive = m.arriveDate
    this.showSpaceOpt = false
    this.showDialog = true
  }

  private async submit(): Promise<void> {
    const name: string = this.fName.trim()
    if (name.length === 0) {
      promptAction.showToast({ message: '请输入材料名称' })
      return
    }
    const qty: number = Number.parseFloat(this.fQty)
    if (Number.isNaN(qty) || qty <= 0) {
      promptAction.showToast({ message: '数量需为大于 0 的数字' })
      return
    }
    const unitPrice: number = Number.parseFloat(this.fPrice)
    if (Number.isNaN(unitPrice) || unitPrice < 0) {
      promptAction.showToast({ message: '单价需为有效数字' })
      return
    }
    const totalPrice: number = Math.round(qty * unitPrice * 100) / 100
    const arrive: string = this.fArrive.trim().length > 0 ? this.fArrive.trim() : todayStr()
    const isEdit: boolean = this.editingId > 0 && this.editingItem !== null
    try {
      if (isEdit) {
        const m: Material = this.editingItem as Material
        m.name = name
        m.brand = this.fBrand.trim()
        m.spec = this.fSpec.trim()
        m.space = this.fSpace
        m.qty = qty
        m.unit = this.fUnit.trim()
        m.unitPrice = unitPrice
        m.totalPrice = totalPrice
        m.arriveDate = arrive
        await this.materialDao().updateMaterial(m)
      } else {
        const m: Material = new Material(0, name, this.fBrand.trim(), this.fSpec.trim(), this.fSpace,
          qty, this.fUnit.trim(), unitPrice, totalPrice, MaterialStatus.TODO, arrive, '')
        await this.materialDao().insertMaterial(m)
      }
      this.showDialog = false
      await this.reload()
      promptAction.showToast({ message: isEdit ? '材料已更新' : '已添加材料' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[MaterialView] submit failed: code=${e.code} message=${e.message}`)
      promptAction.showToast({ message: '保存失败: ' + e.message })
    }
  }

  private async advance(m: Material): Promise<void> {
    const next: number = m.status + 1
    if (next > 3) {
      return
    }
    try {
      await this.materialDao().updateStatus(m.id, next)
      await this.reload()
      promptAction.showToast({ message: '已更新为「' + MATERIAL_STATUS_LABELS[next] + '」' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '状态更新失败: ' + e.message })
    }
  }

  private confirmDelete(m: Material): void {
    AlertDialog.show({
      title: '删除材料',
      message: '确定删除「' + m.name + '」吗？该操作不可恢复。',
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
          this.doDelete(m.id)
        }
      }
    })
  }

  private async doDelete(id: number): Promise<void> {
    try {
      await this.materialDao().deleteMaterial(id)
      await this.reload()
      promptAction.showToast({ message: '材料已删除' })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      promptAction.showToast({ message: '删除失败: ' + e.message })
    }
  }

  @Builder
  statusChip(label: string, value: number, count: number) {
    Text(label + ' ' + count.toString())
      .fontSize(12)
      .fontColor(this.filterStatus === value ? '#FFFFFF' : '#5A5F5C')
      .backgroundColor(this.filterStatus === value ? '#2E7D6F' : '#FFFFFF')
      .borderRadius(15)
      .padding({ left: 10, right: 10, top: 5, bottom: 5 })
      .margin({ right: 8 })
      .onClick(() => {
        this.filterStatus = value
        this.applyFilter()
      })
  }

  @Builder
  spaceChip(label: string, value: string) {
    Text(label)
      .fontSize(12)
      .fontColor(this.filterSpace === value ? '#FFFFFF' : '#5A5F5C')
      .backgroundColor(this.filterSpace === value ? '#2E7D6F' : '#FFFFFF')
      .borderRadius(15)
      .padding({ left: 10, right: 10, top: 5, bottom: 5 })
      .margin({ right: 8 })
      .onClick(() => {
        this.filterSpace = value
        this.applyFilter()
      })
  }

  @Builder
  materialCard(m: Material) {
    Column() {
      Row() {
        Text(m.name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2A2E2C')
          .layoutWeight(1)
        Text(this.statusLabel(m.status))
          .fontSize(10)
          .fontColor('#FFFFFF')
          .backgroundColor(this.statusColor(m.status))
          .borderRadius(8)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
      }
      .width('100%')

      Text(this.brandSpec(m))
        .fontSize(11)
        .fontColor('#8A8F8C')
        .width('100%')
        .margin({ top: 3 })

      Row() {
        Text('数量 ' + m.qty.toString() + (m.unit.length > 0 ? m.unit : ''))
          .fontSize(12)
          .fontColor('#5A5F5C')
          .layoutWeight(1)
        Text('单价 ' + formatMoney(m.unitPrice))
          .fontSize(12)
          .fontColor('#5A5F5C')
          .layoutWeight(1)
        Text('总价 ' + formatMoney(m.totalPrice))
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2A2E2C')
      }
      .width('100%')
      .margin({ top: 8 })

      Text('到货 ' + (m.arriveDate.length > 0 ? m.arriveDate : '—'))
        .fontSize(11)
        .fontColor('#8A8F8C')
        .width('100%')
        .margin({ top: 4 })

      Row({ space: 8 }) {
        if (m.status < 3) {
          Button('→ ' + this.nextLabel(m.status))
            .fontSize(12)
            .height(32)
            .layoutWeight(1)
            .backgroundColor('#E6F0ED')
            .fontColor('#2E7D6F')
            .onClick(() => this.advance(m))
        } else {
          Text('✅ 已安装完成')
            .fontSize(12)
            .fontColor('#2E7D6F')
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
        }
        Button('编辑')
          .fontSize(12)
          .height(32)
          .width(64)
          .backgroundColor('#F0F3F1')
          .fontColor('#2A2E2C')
          .onClick(() => this.openEdit(m))
        Button('删除')
          .fontSize(12)
          .height(32)
          .width(64)
          .backgroundColor('#FDF2F2')
          .fontColor('#E5484D')
          .onClick(() => this.confirmDelete(m))
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 10 })
  }

  @Builder
  editDialog() {
    Column() {
      Column() {
        Text(this.editingId > 0 ? '编辑材料' : '添加材料')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A2E2C')
          .width('100%')
          .margin({ bottom: 14 })

        Scroll() {
          Column() {
            Text('材料名称')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
            TextInput({ placeholder: '如：客厅地砖', text: this.fName })
              .fontSize(14)
              .height(42)
              .margin({ top: 6 })
              .onChange((v: string) => {
                this.fName = v
              })

            Row({ space: 10 }) {
              Column() {
                Text('品牌')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: '品牌', text: this.fBrand })
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.fBrand = v
                  })
              }
              .layoutWeight(1)
              Column() {
                Text('规格')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: '规格', text: this.fSpec })
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.fSpec = v
                  })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .margin({ top: 12 })

            Text('空间')
              .fontSize(12)
              .fontColor('#5A5F5C')
              .width('100%')
              .margin({ top: 12 })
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
                }, (sp: string) => 'msp_' + sp)
              }
              .width('100%')
            }

            Row({ space: 10 }) {
              Column() {
                Text('数量')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: '0', text: this.fQty })
                  .type(InputType.Number)
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.fQty = v
                  })
              }
              .layoutWeight(1)
              Column() {
                Text('单位')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: '片/桶/米/套', text: this.fUnit })
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.fUnit = v
                  })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .margin({ top: 12 })

            Row({ space: 10 }) {
              Column() {
                Text('单价(元)')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: '0', text: this.fPrice })
                  .type(InputType.Number)
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.fPrice = v
                  })
              }
              .layoutWeight(1)
              Column() {
                Text('到货日')
                  .fontSize(12)
                  .fontColor('#5A5F5C')
                  .width('100%')
                TextInput({ placeholder: 'YYYY-MM-DD', text: this.fArrive })
                  .fontSize(14)
                  .height(42)
                  .margin({ top: 6 })
                  .onChange((v: string) => {
                    this.fArrive = v
                  })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .margin({ top: 12 })

            Text('总价将根据「数量 × 单价」自动计算')
              .fontSize(11)
              .fontColor('#8A8F8C')
              .width('100%')
              .margin({ top: 10, bottom: 4 })
          }
          .width('100%')
        }
        .constraintSize({ maxHeight: 400 })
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

  build() {
    Stack() {
      Stack({ alignContent: Alignment.BottomEnd }) {
        Column() {
          Row() {
            Text('材料')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2A2E2C')
              .layoutWeight(1)
            Text('共 ' + this.totalCount.toString() + ' 项')
              .fontSize(12)
              .fontColor('#8A8F8C')
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 8 })

          Column() {
            if (this.arrivalToday > 0) {
              Row() {
                Text('📦')
                  .fontSize(14)
                Text('今日有 ' + this.arrivalToday.toString() + ' 项材料预计到货，请及时查收')
                  .fontSize(12)
                  .fontColor('#8A5A00')
                  .margin({ left: 6 })
                  .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 10, bottom: 10 })
              .backgroundColor('#FFF6E0')
              .borderRadius(10)
              .margin({ bottom: 10 })
            }

            Scroll() {
              Row() {
                this.statusChip('全部', -1, this.totalCount)
                this.statusChip(MATERIAL_STATUS_LABELS[0], 0, this.counts[0])
                this.statusChip(MATERIAL_STATUS_LABELS[1], 1, this.counts[1])
                this.statusChip(MATERIAL_STATUS_LABELS[2], 2, this.counts[2])
                this.statusChip(MATERIAL_STATUS_LABELS[3], 3, this.counts[3])
              }
            }
            .width('100%')
            .height(34)
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)

            Scroll() {
              Row() {
                this.spaceChip('全部空间', '')
                ForEach(SPACES, (sp: string) => {
                  this.spaceChip(sp, sp)
                }, (sp: string) => 'mspf_' + sp)
              }
            }
            .width('100%')
            .height(34)
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .margin({ top: 4 })
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 4 })

          Scroll() {
            Column() {
              if (this.loaded && this.items.length === 0) {
                EmptyState({ icon: '🧱', text: '还没有材料', hint: '点击右下角「＋ 添加材料」' })
              } else {
                ForEach(this.items, (item: Material) => {
                  this.materialCard(item)
                }, (item: Material) => 'mi_' + item.id.toString())
              }
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 6, bottom: 90 })
          }
          .layoutWeight(1)
          .width('100%')
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F2F4F3')

        Button('＋ 添加材料')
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
