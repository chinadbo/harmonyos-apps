/**
 * 分析 Tab
 * 求值 / 二分法求根 / 采样 + 黄金分割求极值 / 复合梯形定积分。
 */

import promptAction from '@ohos.promptAction'
import { AstNode, ExpressionCompiler } from '../core/parser'
import { ExtremumPoint, NumericAnalysis, RootResult } from '../core/numeric'
import { formatNumber } from '../core/coordinate'
import { FunctionItem, FunctionType } from '../model/FunctionItem'
import { UiColors } from '../model/UiTheme'

class RangePair {
  min: number = 0
  max: number = 0

  constructor(min: number, max: number) {
    this.min = min
    this.max = max
  }
}

@Component
export struct AnalysisTab {
  @StorageLink('functionList') @Watch('onFunctionsChanged') functions: FunctionItem[] = []
  @StorageProp('angleMode') angleMode: string = 'rad'
  @StorageProp('theme') theme: string = 'dark'

  @State selectedId: string = ''
  @State xInput: string = '1'
  @State evalResult: string = ''
  @State rangeMin: string = '-10'
  @State rangeMax: string = '10'
  @State aInput: string = '0'
  @State bInput: string = '1'
  @State integralResult: string = ''
  @State roots: RootResult[] = []
  @State extrema: ExtremumPoint[] = []
  @State rootSearched: boolean = false
  @State extremaSearched: boolean = false

  aboutToAppear(): void {
    this.ensureSelection()
  }

  onFunctionsChanged(changedPropertyName: string): void {
    this.ensureSelection()
  }

  private ensureSelection(): void {
    const list = this.cartesianList()
    if (list.length === 0) {
      this.selectedId = ''
      return
    }
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === this.selectedId) {
        return
      }
    }
    this.selectedId = list[0].id
  }

  private cartesianList(): FunctionItem[] {
    const result: FunctionItem[] = []
    for (let i = 0; i < this.functions.length; i++) {
      if (this.functions[i].type === FunctionType.CARTESIAN) {
        result.push(this.functions[i])
      }
    }
    return result
  }

  private selectedItem(): FunctionItem | null {
    for (let i = 0; i < this.functions.length; i++) {
      if (this.functions[i].id === this.selectedId) {
        return this.functions[i]
      }
    }
    return null
  }

  private compileSelected(): AstNode | null {
    const item = this.selectedItem()
    if (item === null) {
      promptAction.showToast({ message: '请先选择一个函数' })
      return null
    }
    try {
      return ExpressionCompiler.compileCartesian(item.expr)
    } catch (error) {
      const err = error as Error
      promptAction.showToast({ message: '表达式错误：' + err.message })
      return null
    }
  }

  private parseRange(): RangePair | null {
    const first = Number.parseFloat(this.rangeMin)
    const second = Number.parseFloat(this.rangeMax)
    if (!Number.isFinite(first) || !Number.isFinite(second)) {
      promptAction.showToast({ message: '区间边界必须是有效数字' })
      return null
    }
    if (Math.abs(second - first) < 1e-12) {
      promptAction.showToast({ message: '区间不能为空' })
      return null
    }
    return new RangePair(Math.min(first, second), Math.max(first, second))
  }

  private parseIntegralBounds(): RangePair | null {
    const a = Number.parseFloat(this.aInput)
    const b = Number.parseFloat(this.bInput)
    if (!Number.isFinite(a) || !Number.isFinite(b)) {
      promptAction.showToast({ message: '积分上下限必须是有效数字' })
      return null
    }
    if (Math.abs(b - a) < 1e-12) {
      promptAction.showToast({ message: '积分上下限不能相同' })
      return null
    }
    return new RangePair(a, b)
  }

  private doEvaluate(): void {
    const ast = this.compileSelected()
    if (ast === null) {
      return
    }
    const x = Number.parseFloat(this.xInput)
    if (!Number.isFinite(x)) {
      promptAction.showToast({ message: 'x 必须是有效数字' })
      return
    }
    const y = NumericAnalysis.evaluateAt(ast, x, this.angleMode)
    if (Number.isFinite(y)) {
      this.evalResult = 'f(' + formatNumber(x, 6) + ') = ' + formatNumber(y, 10)
    } else {
      this.evalResult = 'f(' + formatNumber(x, 6) + ') 在此处未定义（NaN / ∞）'
    }
  }

  private doFindRoots(): void {
    const ast = this.compileSelected()
    if (ast === null) {
      return
    }
    const range = this.parseRange()
    if (range === null) {
      return
    }
    this.roots = NumericAnalysis.findRoots(ast, range.min, range.max, this.angleMode)
    this.rootSearched = true
  }

  private doFindExtrema(): void {
    const ast = this.compileSelected()
    if (ast === null) {
      return
    }
    const range = this.parseRange()
    if (range === null) {
      return
    }
    this.extrema = NumericAnalysis.findExtrema(ast, range.min, range.max, this.angleMode)
    this.extremaSearched = true
  }

  private doIntegral(): void {
    const ast = this.compileSelected()
    if (ast === null) {
      return
    }
    const bounds = this.parseIntegralBounds()
    if (bounds === null) {
      return
    }
    const value = NumericAnalysis.integrate(ast, bounds.min, bounds.max, this.angleMode)
    if (Number.isFinite(value)) {
      this.integralResult = '∫[' + formatNumber(bounds.min, 4) + ', ' + formatNumber(bounds.max, 4) +
        '] f(x) dx ≈ ' + formatNumber(value, 10)
    } else {
      this.integralResult = '该区间内函数存在未定义点，积分无法计算'
    }
  }

  private extremumKind(point: ExtremumPoint): string {
    return point.isMaximum ? '极大值' : '极小值'
  }

  @Builder
  cardHeader(title: string, hint: string) {
    Column({ space: 3 }) {
      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(UiColors.text(this.theme))
        .width('100%')
        .textAlign(TextAlign.Start)
      Text(hint)
        .fontSize(11)
        .fontColor(UiColors.faintText(this.theme))
        .width('100%')
        .textAlign(TextAlign.Start)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  functionChip(item: FunctionItem) {
    Row({ space: 6 }) {
      Column()
        .width(8)
        .height(8)
        .borderRadius(4)
        .backgroundColor(item.color)
      Text(item.name.length > 0 ? item.name : item.expr)
        .fontSize(12)
        .fontColor(this.selectedId === item.id ? UiColors.ON_ACCENT : UiColors.text(this.theme))
        .maxLines(1)
    }
    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
    .borderRadius(15)
    .backgroundColor(this.selectedId === item.id ? UiColors.ACCENT : UiColors.chip(this.theme))
    .onClick(() => {
      this.selectedId = item.id
    })
  }

  @Builder
  labeledInput(label: string, value: string, placeholder: string, onTextChange: (next: string) => void) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(11)
        .fontColor(UiColors.subText(this.theme))
        .width('100%')
        .textAlign(TextAlign.Start)
      TextInput({ text: value, placeholder: placeholder })
        .fontSize(13)
        .fontColor(UiColors.text(this.theme))
        .placeholderColor(UiColors.faintText(this.theme))
        .caretColor(UiColors.ACCENT)
        .backgroundColor(UiColors.input(this.theme))
        .borderRadius(9)
        .height(36)
        .width('100%')
        .onChange((next: string) => {
          onTextChange(next)
        })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  actionButton(label: string, action: () => void) {
    Button(label)
      .fontSize(13)
      .fontColor(UiColors.ON_ACCENT)
      .backgroundColor(UiColors.ACCENT)
      .height(36)
      .borderRadius(18)
      .onClick(() => {
        action()
      })
  }

  build() {
    Column() {
      Column({ space: 3 }) {
        Text('数值分析')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(UiColors.text(this.theme))
        Text('角度单位：' + (this.angleMode === 'deg' ? '角度 deg' : '弧度 rad'))
          .fontSize(11)
          .fontColor(UiColors.faintText(this.theme))
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16, top: 12, bottom: 6 })

      if (this.cartesianList().length === 0) {
        Column({ space: 8 }) {
          Text('请先在「函数」页添加直角坐标函数')
            .fontSize(13)
            .fontColor(UiColors.subText(this.theme))
          Text('分析页支持 f(x) 的求值、求根、极值与定积分')
            .fontSize(11)
            .fontColor(UiColors.faintText(this.theme))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 10 }) {
            Scroll() {
              Row({ space: 8 }) {
                ForEach(this.cartesianList(), (item: FunctionItem) => {
                  this.functionChip(item)
                }, (item: FunctionItem) => item.id)
              }
              .padding({ right: 16 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')

            Column({ space: 10 }) {
              this.cardHeader('求值', '输入 x，计算当前函数在该点的函数值')
              Row({ space: 10 }) {
                this.labeledInput('x =', this.xInput, '例如 1.5', (next: string) => {
                  this.xInput = next
                })
                this.actionButton('计算', () => {
                  this.doEvaluate()
                })
              }
              .width('100%')
              .alignItems(VerticalAlign.Bottom)

              if (this.evalResult.length > 0) {
                Text(this.evalResult)
                  .fontSize(13)
                  .fontColor(UiColors.SUCCESS)
                  .width('100%')
                  .textAlign(TextAlign.Start)
                  .padding(10)
                  .borderRadius(10)
                  .backgroundColor(UiColors.chip(this.theme))
              }
            }
            .width('100%')
            .padding(14)
            .borderRadius(16)
            .backgroundColor(UiColors.card(this.theme))
            .border({ width: 1, color: UiColors.border(this.theme) })
            .alignItems(HorizontalAlign.Start)

            Column({ space: 10 }) {
              this.cardHeader('求根', '在区间内扫描变号点，再用二分法精化')
              Row({ space: 10 }) {
                this.labeledInput('区间起点', this.rangeMin, '-10', (next: string) => {
                  this.rangeMin = next
                })
                this.labeledInput('区间终点', this.rangeMax, '10', (next: string) => {
                  this.rangeMax = next
                })
              }
              .width('100%')
              Row({ space: 10 }) {
                this.actionButton('查找根', () => {
                  this.doFindRoots()
                })
                this.actionButton('查找极值', () => {
                  this.doFindExtrema()
                })
              }
              .width('100%')

              if (this.rootSearched) {
                if (this.roots.length === 0) {
                  Text('在该区间内未找到变号根')
                    .fontSize(12)
                    .fontColor(UiColors.faintText(this.theme))
                    .width('100%')
                    .textAlign(TextAlign.Start)
                } else {
                  Column({ space: 6 }) {
                    ForEach(this.roots, (root: RootResult) => {
                      Row() {
                        Text('x = ' + formatNumber(root.x, 10))
                          .fontSize(12)
                          .fontColor(UiColors.text(this.theme))
                          .layoutWeight(1)
                          .textAlign(TextAlign.Start)
                        Text('f(x) ≈ ' + formatNumber(root.y, 6))
                          .fontSize(11)
                          .fontColor(UiColors.faintText(this.theme))
                      }
                      .width('100%')
                    }, (root: RootResult) => root.x.toString() + ':' + root.y.toString())
                  }
                  .width('100%')
                  .padding(10)
                  .borderRadius(10)
                  .backgroundColor(UiColors.chip(this.theme))
                }
              }

              if (this.extremaSearched) {
                if (this.extrema.length === 0) {
                  Text('在该区间内未找到局部极值')
                    .fontSize(12)
                    .fontColor(UiColors.faintText(this.theme))
                    .width('100%')
                    .textAlign(TextAlign.Start)
                } else {
                  Column({ space: 6 }) {
                    ForEach(this.extrema, (point: ExtremumPoint) => {
                      Row() {
                        Text('x = ' + formatNumber(point.x, 10))
                          .fontSize(12)
                          .fontColor(UiColors.text(this.theme))
                          .layoutWeight(1)
                          .textAlign(TextAlign.Start)
                        Text(this.extremumKind(point) + '  y ≈ ' + formatNumber(point.y, 6))
                          .fontSize(11)
                          .fontColor(point.isMaximum ? UiColors.WARNING : UiColors.SUCCESS)
                      }
                      .width('100%')
                    }, (point: ExtremumPoint) => point.x.toString() + ':' + (point.isMaximum ? 'max' : 'min'))
                  }
                  .width('100%')
                  .padding(10)
                  .borderRadius(10)
                  .backgroundColor(UiColors.chip(this.theme))
                }
              }
            }
            .width('100%')
            .padding(14)
            .borderRadius(16)
            .backgroundColor(UiColors.card(this.theme))
            .border({ width: 1, color: UiColors.border(this.theme) })
            .alignItems(HorizontalAlign.Start)

            Column({ space: 10 }) {
              this.cardHeader('定积分', '复合梯形法，1000 等分')
              Row({ space: 10 }) {
                this.labeledInput('下限 a', this.aInput, '0', (next: string) => {
                  this.aInput = next
                })
                this.labeledInput('上限 b', this.bInput, '1', (next: string) => {
                  this.bInput = next
                })
                this.actionButton('积分', () => {
                  this.doIntegral()
                })
              }
              .width('100%')
              .alignItems(VerticalAlign.Bottom)

              if (this.integralResult.length > 0) {
                Text(this.integralResult)
                  .fontSize(13)
                  .fontColor(UiColors.SUCCESS)
                  .width('100%')
                  .textAlign(TextAlign.Start)
                  .padding(10)
                  .borderRadius(10)
                  .backgroundColor(UiColors.chip(this.theme))
              }
            }
            .width('100%')
            .padding(14)
            .borderRadius(16)
            .backgroundColor(UiColors.card(this.theme))
            .border({ width: 1, color: UiColors.border(this.theme) })
            .alignItems(HorizontalAlign.Start)

            Text('提示：求根与极值共用上面的区间；角度模式会影响含三角函数的表达式。')
              .fontSize(11)
              .fontColor(UiColors.faintText(this.theme))
              .width('100%')
              .textAlign(TextAlign.Start)
              .padding({ bottom: 12 })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4 })
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
