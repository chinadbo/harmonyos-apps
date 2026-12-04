/**
 * 更多模式 Tab
 * 极坐标 r(θ) 与参数方程 x(t)/y(t) 的预览与函数管理。
 */

import common from '@ohos.app.ability.common'
import promptAction from '@ohos.promptAction'
import { FunctionItem, FunctionType } from '../model/FunctionItem'
import { PresetTemplate, Presets } from '../model/Presets'
import { ViewState } from '../model/ViewState'
import { UiColors } from '../model/UiTheme'
import { FunctionStore } from '../store/FunctionStore'
import { GridCanvas } from '../components/GridCanvas'
import { FunctionEditDialog } from '../components/FunctionEditDialog'

@Component
export struct ModesTab {
  @StorageLink('functionList') functions: FunctionItem[] = []
  @StorageProp('angleMode') angleMode: string = 'rad'
  @StorageProp('gridDensity') gridDensity: number = 1
  @StorageProp('lineWidth') lineWidth: number = 2
  @StorageProp('showGrid') showGrid: boolean = true
  @StorageProp('showAxes') showAxes: boolean = true
  @StorageProp('showLabels') showLabels: boolean = true
  @StorageProp('theme') theme: string = 'dark'

  @State mode: string = FunctionType.POLAR
  @State previewView: ViewState = new ViewState(0, 0, 42, 42, 0, 0)

  private dialogController: CustomDialogController | null = null
  private lastPinchScale: number = 1
  private lastPanX: number = 0
  private lastPanY: number = 0

  private modeList(): FunctionItem[] {
    const result: FunctionItem[] = []
    for (let i = 0; i < this.functions.length; i++) {
      if (this.functions[i].type === this.mode) {
        result.push(this.functions[i])
      }
    }
    return result
  }

  private previewList(): FunctionItem[] {
    const result: FunctionItem[] = []
    const list = this.modeList()
    for (let i = 0; i < list.length; i++) {
      if (list[i].enabled) {
        result.push(list[i])
      }
    }
    return result
  }

  private nextSort(): number {
    return FunctionStore.nextSort(this.functions)
  }

  private modeTitle(): string {
    return this.mode === FunctionType.POLAR ? '极坐标 r(θ)' : '参数方程 x(t), y(t)'
  }

  private modeHint(): string {
    if (this.mode === FunctionType.POLAR) {
      if (this.angleMode === 'deg') {
        return 'θ ∈ [0°, 360°] · 双指缩放 / 单指拖动预览'
      }
      return 'θ ∈ [0, 2π] · 双指缩放 / 单指拖动预览'
    }
    if (this.angleMode === 'deg') {
      return 't ∈ [-360°, 360°] · 双指缩放 / 单指拖动预览'
    }
    return 't ∈ [-2π, 2π] · 双指缩放 / 单指拖动预览'
  }

  private templates(): PresetTemplate[] {
    if (this.mode === FunctionType.POLAR) {
      return Presets.polar()
    }
    return Presets.parametric()
  }

  private openNewDialog(): void {
    if (this.mode === FunctionType.POLAR) {
      const draft = FunctionItem.create('2*cos(3*theta)', '极坐标曲线',
        Presets.colorAt(this.functions.length), FunctionType.POLAR, '', this.nextSort())
      this.openEditor(draft, '新建极坐标函数')
    } else {
      const draft = FunctionItem.create('3*cos(t)', '参数曲线',
        Presets.colorAt(this.functions.length), FunctionType.PARAMETRIC, '3*sin(t)', this.nextSort())
      this.openEditor(draft, '新建参数方程')
    }
  }

  private openEditor(item: FunctionItem, title: string): void {
    const controller = new CustomDialogController({
      builder: FunctionEditDialog({
        editItem: item,
        dialogTitle: title,
        onSave: (saved: FunctionItem): void => {
          this.saveFunction(saved)
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center,
      customStyle: true
    })
    this.dialogController = controller
    controller.open()
  }

  private async saveFunction(item: FunctionItem): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      let exists = false
      for (let i = 0; i < this.functions.length; i++) {
        if (this.functions[i].id === item.id) {
          exists = true
          break
        }
      }
      if (exists) {
        await FunctionStore.update(context, item)
        promptAction.showToast({ message: '已更新「' + item.name + '」' })
      } else {
        item.sort = this.nextSort()
        await FunctionStore.add(context, item)
        promptAction.showToast({ message: '已添加「' + item.name + '」' })
      }
    } catch (error) {
      const err = error as Error
      promptAction.showToast({ message: '保存失败：' + err.message })
    }
  }

  private async applyTemplate(template: PresetTemplate): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const item = FunctionItem.create(template.expr, template.name, template.color,
        template.type, template.paramExpr, this.nextSort())
      await FunctionStore.add(context, item)
      promptAction.showToast({ message: '已添加「' + template.name + '」' })
    } catch (error) {
      const err = error as Error
      promptAction.showToast({ message: '添加失败：' + err.message })
    }
  }

  private async setEnabled(item: FunctionItem, enabled: boolean): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const next = item.clone()
      next.enabled = enabled
      await FunctionStore.update(context, next)
    } catch (error) {
      const err = error as Error
      promptAction.showToast({ message: '更新失败：' + err.message })
    }
  }

  private confirmDelete(item: FunctionItem): void {
    AlertDialog.show({
      title: '删除函数',
      message: '确定要删除「' + item.name + '」吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: UiColors.DANGER,
        action: () => {
          this.deleteFunction(item)
        }
      }
    })
  }

  private async deleteFunction(item: FunctionItem): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await FunctionStore.remove(context, item.id)
      promptAction.showToast({ message: '已删除「' + item.name + '」' })
    } catch (error) {
      const err = error as Error
      promptAction.showToast({ message: '删除失败：' + err.message })
    }
  }

  private handlePreviewArea(newArea: Area): void {
    const width = Number.parseFloat(newArea.width.toString())
    const height = Number.parseFloat(newArea.height.toString())
    if (!Number.isFinite(width) || !Number.isFinite(height) || width <= 0 || height <= 0) {
      return
    }
    if (Math.abs(width - this.previewView.width) < 0.5 && Math.abs(height - this.previewView.height) < 0.5) {
      return
    }
    const next = this.previewView.clone()
    next.width = width
    next.height = height
    this.previewView = next
  }

  private handlePreviewPinch(event: GestureEvent): void {
    const factor = event.scale / this.lastPinchScale
    this.lastPinchScale = event.scale
    if (!Number.isFinite(factor) || factor <= 0) {
      return
    }
    let anchorX = event.pinchCenterX
    let anchorY = event.pinchCenterY
    if (!Number.isFinite(anchorX)) {
      anchorX = this.previewView.width / 2
    }
    if (!Number.isFinite(anchorY)) {
      anchorY = this.previewView.height / 2
    }
    const next = this.previewView.clone()
    next.zoomAt(factor, anchorX, anchorY)
    this.previewView = next
  }

  private handlePreviewPan(event: GestureEvent): void {
    const deltaX = event.offsetX - this.lastPanX
    const deltaY = event.offsetY - this.lastPanY
    this.lastPanX = event.offsetX
    this.lastPanY = event.offsetY
    if (!Number.isFinite(deltaX) || !Number.isFinite(deltaY)) {
      return
    }
    const next = this.previewView.clone()
    next.panBy(deltaX, deltaY)
    this.previewView = next
  }

  @Builder
  modeButton(value: string, label: string) {
    Text(label)
      .fontSize(12)
      .fontColor(this.mode === value ? UiColors.ON_ACCENT : UiColors.subText(this.theme))
      .padding({ left: 16, right: 16, top: 7, bottom: 7 })
      .borderRadius(15)
      .backgroundColor(this.mode === value ? UiColors.ACCENT : UiColors.chip(this.theme))
      .onClick(() => {
        this.mode = value
      })
  }

  @Builder
  presetChip(template: PresetTemplate) {
    Row({ space: 6 }) {
      Column()
        .width(8)
        .height(8)
        .borderRadius(4)
        .backgroundColor(template.color)
      Text(template.name)
        .fontSize(12)
        .fontColor(UiColors.text(this.theme))
    }
    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
    .borderRadius(15)
    .backgroundColor(UiColors.chip(this.theme))
    .onClick(() => {
      this.applyTemplate(template)
    })
  }

  @Builder
  modeRow(item: FunctionItem) {
    Row({ space: 10 }) {
      Column()
        .width(8)
        .height(36)
        .borderRadius(4)
        .backgroundColor(item.enabled ? item.color : UiColors.faintText(this.theme))

      Column({ space: 3 }) {
        Text(item.name.length > 0 ? item.name : item.expr)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(UiColors.text(this.theme))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .textAlign(TextAlign.Start)
        Text(item.displayExpression())
          .fontSize(11)
          .fontColor(UiColors.subText(this.theme))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .textAlign(TextAlign.Start)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Toggle({ type: ToggleType.Switch, isOn: item.enabled })
        .selectedColor(item.color)
        .width(40)
        .height(24)
        .onChange((isOn: boolean) => {
          this.setEnabled(item, isOn)
        })

      Text('编辑')
        .fontSize(11)
        .fontColor(UiColors.ACCENT)
        .padding({ left: 4, right: 2, top: 8, bottom: 8 })
        .onClick(() => {
          this.openEditor(item.clone(), '编辑函数')
        })

      Text('删除')
        .fontSize(11)
        .fontColor(UiColors.DANGER)
        .padding({ left: 2, right: 2, top: 8, bottom: 8 })
        .onClick(() => {
          this.confirmDelete(item)
        })
    }
    .width('100%')
    .padding(11)
    .borderRadius(13)
    .backgroundColor(UiColors.card(this.theme))
    .border({ width: 1, color: UiColors.border(this.theme) })
    .opacity(item.enabled ? 1 : 0.7)
  }

  build() {
    Column() {
      Column({ space: 3 }) {
        Text('更多模式')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(UiColors.text(this.theme))
        Text('极坐标与参数方程可视化')
          .fontSize(11)
          .fontColor(UiColors.faintText(this.theme))
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      Row({ space: 8 }) {
        this.modeButton(FunctionType.POLAR, '极坐标 r(θ)')
        this.modeButton(FunctionType.PARAMETRIC, '参数方程')
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 8 })

      Column() {
        GridCanvas({
          curves: this.previewList(),
          view: this.previewView,
          angleMode: this.angleMode,
          gridDensity: this.gridDensity,
          lineWidth: this.lineWidth,
          showGrid: this.showGrid,
          showAxes: this.showAxes,
          showLabels: this.showLabels,
          theme: this.theme
        })
      }
      .width('100%')
      .height(230)
      .margin({ left: 16, right: 16 })
      .borderRadius(16)
      .clip(true)
      .border({ width: 1, color: UiColors.border(this.theme) })
      .gesture(
        GestureGroup(GestureMode.Parallel,
          PinchGesture({ fingers: 2 })
            .onActionStart(() => {
              this.lastPinchScale = 1
            })
            .onActionUpdate((event: GestureEvent) => {
              this.handlePreviewPinch(event)
            }),
          PanGesture({ fingers: 1, direction: PanDirection.All, distance: 2 })
            .onActionStart(() => {
              this.lastPanX = 0
              this.lastPanY = 0
            })
            .onActionUpdate((event: GestureEvent) => {
              this.handlePreviewPan(event)
            })
        )
      )
      .onAreaChange((oldArea: Area, newArea: Area) => {
        this.handlePreviewArea(newArea)
      })

      Row() {
        Text(this.modeHint())
          .fontSize(10)
          .fontColor(UiColors.faintText(this.theme))
          .layoutWeight(1)
          .textAlign(TextAlign.Start)
        Text(this.previewList().length + ' 条启用曲线')
          .fontSize(10)
          .fontColor(UiColors.faintText(this.theme))
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 6, bottom: 8 })

      Row() {
        Text(this.modeTitle() + ' · 列表')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(UiColors.subText(this.theme))
          .layoutWeight(1)
          .textAlign(TextAlign.Start)
        Button('新增')
          .fontSize(12)
          .fontColor(UiColors.ON_ACCENT)
          .backgroundColor(UiColors.ACCENT)
          .height(30)
          .borderRadius(15)
          .onClick(() => {
            this.openNewDialog()
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 6 })

      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.templates(), (template: PresetTemplate) => {
            this.presetChip(template)
          }, (template: PresetTemplate) => template.type + ':' + template.expr + ':' + template.paramExpr)
        }
        .padding({ right: 16 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .padding({ left: 16 })
      .margin({ bottom: 6 })

      if (this.modeList().length === 0) {
        Column({ space: 6 }) {
          Text(this.mode === FunctionType.POLAR ? 'r(θ)' : 'x(t), y(t)')
            .fontSize(34)
            .fontColor(UiColors.chip(this.theme))
          Text('还没有' + (this.mode === FunctionType.POLAR ? '极坐标' : '参数方程') + '函数')
            .fontSize(13)
            .fontColor(UiColors.subText(this.theme))
          Text('点击「新增」或选择上方预设模板')
            .fontSize(11)
            .fontColor(UiColors.faintText(this.theme))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 8 }) {
          ForEach(this.modeList(), (item: FunctionItem) => {
            ListItem() {
              this.modeRow(item)
            }
          }, (item: FunctionItem) => item.id)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, bottom: 8 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
