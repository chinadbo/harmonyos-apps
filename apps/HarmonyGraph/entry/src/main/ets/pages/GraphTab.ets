/**
 * 绘图 Tab
 * Canvas 渲染 + PinchGesture 缩放 + PanGesture 平移 + 自适应网格。
 */

import common from '@ohos.app.ability.common'
import promptAction from '@ohos.promptAction'
import { FunctionItem, FunctionType } from '../model/FunctionItem'
import { ViewState } from '../model/ViewState'
import { UiColors } from '../model/UiTheme'
import { PrefsStore } from '../store/PrefsStore'
import { GridCanvas } from '../components/GridCanvas'

@Component
export struct GraphTab {
  @StorageLink('functionList') functions: FunctionItem[] = []
  @StorageProp('angleMode') angleMode: string = 'rad'
  @StorageProp('gridDensity') gridDensity: number = 1
  @StorageProp('lineWidth') lineWidth: number = 2
  @StorageProp('showGrid') showGrid: boolean = true
  @StorageProp('showAxes') showAxes: boolean = true
  @StorageProp('showLabels') showLabels: boolean = true
  @StorageProp('theme') theme: string = 'dark'

  @State view: ViewState = new ViewState()

  private lastPinchScale: number = 1
  private lastPanX: number = 0
  private lastPanY: number = 0

  aboutToAppear(): void {
    this.loadSavedView()
  }

  private async loadSavedView(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      const saved = await PrefsStore.loadView(context)
      saved.width = this.view.width
      saved.height = this.view.height
      this.view = saved
    } catch (error) {
      promptAction.showToast({ message: '读取视图设置失败，已使用默认视图' })
    }
  }

  private activeCurves(): FunctionItem[] {
    const result: FunctionItem[] = []
    for (let i = 0; i < this.functions.length; i++) {
      const item = this.functions[i]
      if (item.enabled && item.type === FunctionType.CARTESIAN) {
        result.push(item)
      }
    }
    return result
  }

  private handleAreaChange(newArea: Area): void {
    const width = Number.parseFloat(newArea.width.toString())
    const height = Number.parseFloat(newArea.height.toString())
    if (!Number.isFinite(width) || !Number.isFinite(height) || width <= 0 || height <= 0) {
      return
    }
    if (Math.abs(width - this.view.width) < 0.5 && Math.abs(height - this.view.height) < 0.5) {
      return
    }
    const next = this.view.clone()
    next.width = width
    next.height = height
    this.view = next
  }

  private handlePinch(event: GestureEvent): void {
    const factor = event.scale / this.lastPinchScale
    this.lastPinchScale = event.scale
    if (!Number.isFinite(factor) || factor <= 0) {
      return
    }
    let anchorX = event.pinchCenterX
    let anchorY = event.pinchCenterY
    if (!Number.isFinite(anchorX)) {
      anchorX = this.view.width / 2
    }
    if (!Number.isFinite(anchorY)) {
      anchorY = this.view.height / 2
    }
    const next = this.view.clone()
    next.zoomAt(factor, anchorX, anchorY)
    this.view = next
  }

  private handlePan(event: GestureEvent): void {
    const deltaX = event.offsetX - this.lastPanX
    const deltaY = event.offsetY - this.lastPanY
    this.lastPanX = event.offsetX
    this.lastPanY = event.offsetY
    if (!Number.isFinite(deltaX) || !Number.isFinite(deltaY)) {
      return
    }
    if (Math.abs(deltaX) < 0.01 && Math.abs(deltaY) < 0.01) {
      return
    }
    const next = this.view.clone()
    next.panBy(deltaX, deltaY)
    this.view = next
  }

  private zoomAtCenter(factor: number): void {
    const next = this.view.clone()
    next.zoomAtCenter(factor)
    this.view = next
    this.persistView()
  }

  private resetView(): void {
    const next = this.view.clone()
    next.reset()
    next.centerX = 0
    next.centerY = 0
    next.scaleX = 40
    next.scaleY = 40
    this.view = next
    this.persistView()
  }

  private async persistView(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await PrefsStore.saveView(context, this.view)
    } catch (error) {
      promptAction.showToast({ message: '保存视图设置失败' })
    }
  }

  @Builder
  toolButton(label: string, action: () => void) {
    Text(label)
      .fontSize(12)
      .fontColor(UiColors.text(this.theme))
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .borderRadius(14)
      .backgroundColor(UiColors.chip(this.theme))
      .onClick(() => {
        action()
      })
  }

  @Builder
  legendChip(item: FunctionItem) {
    Row({ space: 6 }) {
      Column()
        .width(8)
        .height(8)
        .borderRadius(4)
        .backgroundColor(item.color)
      Text(item.name.length > 0 ? item.name : item.expr)
        .fontSize(12)
        .fontColor(UiColors.subText(this.theme))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .constraintSize({ maxWidth: 120 })
    }
    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
    .borderRadius(14)
    .backgroundColor(UiColors.chip(this.theme))
  }

  build() {
    Column() {
      Row() {
        Column({ space: 2 }) {
          Text('函数绘图')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(UiColors.text(this.theme))
          Text(this.view.describeRange())
            .fontSize(10)
            .fontColor(UiColors.faintText(this.theme))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Row({ space: 6 }) {
          this.toolButton('缩小', () => {
            this.zoomAtCenter(1 / 1.4)
          })
          this.toolButton('复位', () => {
            this.resetView()
          })
          this.toolButton('放大', () => {
            this.zoomAtCenter(1.4)
          })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 12, top: 10, bottom: 10 })

      Column() {
        GridCanvas({
          curves: this.activeCurves(),
          view: this.view,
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
      .layoutWeight(1)
      .margin({ left: 12, right: 12 })
      .borderRadius(18)
      .clip(true)
      .border({ width: 1, color: UiColors.border(this.theme) })
      .gesture(
        GestureGroup(GestureMode.Parallel,
          PinchGesture({ fingers: 2 })
            .onActionStart(() => {
              this.lastPinchScale = 1
            })
            .onActionUpdate((event: GestureEvent) => {
              this.handlePinch(event)
            })
            .onActionEnd(() => {
              this.persistView()
            }),
          PanGesture({ fingers: 1, direction: PanDirection.All, distance: 2 })
            .onActionStart(() => {
              this.lastPanX = 0
              this.lastPanY = 0
            })
            .onActionUpdate((event: GestureEvent) => {
              this.handlePan(event)
            })
            .onActionEnd(() => {
              this.persistView()
            })
        )
      )
      .onAreaChange((oldArea: Area, newArea: Area) => {
        this.handleAreaChange(newArea)
      })

      if (this.activeCurves().length > 0) {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.activeCurves(), (item: FunctionItem) => {
              this.legendChip(item)
            }, (item: FunctionItem) => item.id)
          }
          .padding({ left: 16, right: 16, top: 10, bottom: 10 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      } else {
        Text('还没有启用的直角坐标函数，去「函数」页添加一个吧')
          .fontSize(12)
          .fontColor(UiColors.faintText(this.theme))
          .padding({ top: 12, bottom: 12, left: 16, right: 16 })
          .width('100%')
          .textAlign(TextAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
