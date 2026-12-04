/**
 * 函数表达式编辑弹窗
 * 输入过程中实时校验语法，校验失败时禁用保存并展示错误信息。
 */

import { ExpressionCompiler } from '../core/parser'
import { FunctionItem, FunctionType } from '../model/FunctionItem'
import { UiColors } from '../model/UiTheme'
import { ColorPicker } from './ColorPicker'

@CustomDialog
export struct FunctionEditDialog {
  controller?: CustomDialogController
  editItem: FunctionItem = new FunctionItem()
  dialogTitle: string = '编辑函数'
  onSave: (item: FunctionItem) => void = () => {}

  @StorageProp('theme') theme: string = 'dark'
  @State nameValue: string = ''
  @State exprValue: string = ''
  @State paramValue: string = ''
  @State colorValue: string = '#5B9DFF'
  @State errorText: string = ''

  aboutToAppear(): void {
    this.nameValue = this.editItem.name
    this.exprValue = this.editItem.expr
    this.paramValue = this.editItem.paramExpr
    this.colorValue = this.editItem.color
    this.validate()
  }

  private isParametric(): boolean {
    return this.editItem.type === FunctionType.PARAMETRIC
  }

  private isPolar(): boolean {
    return this.editItem.type === FunctionType.POLAR
  }

  private firstLabel(): string {
    if (this.isParametric()) {
      return 'x(t) ='
    }
    if (this.isPolar()) {
      return 'r(θ) ='
    }
    return 'f(x) ='
  }

  private firstPlaceholder(): string {
    if (this.isParametric()) {
      return '例如 3*cos(t)'
    }
    if (this.isPolar()) {
      return '例如 2*cos(3*theta)'
    }
    return '例如 sin(x)/x'
  }

  private variableHint(): string {
    if (this.isParametric()) {
      return '变量 t，支持 + - * / ^、sin/cos/tan、ln/log/sqrt/abs/exp、pi、e，以及隐式乘法（如 2t、3sin(t)）'
    }
    if (this.isPolar()) {
      return '变量 θ（也可写 theta），支持 + - * / ^、sin/cos/tan、ln/log/sqrt/abs/exp、pi、e，以及隐式乘法'
    }
    return '变量 x，支持 + - * / ^、sin/cos/tan/asin/acos/atan、ln/log/sqrt/abs/exp、pi、e，以及隐式乘法（如 2x、3(x+1)）'
  }

  private validate(): void {
    const expr = this.exprValue.trim()
    if (expr.length === 0) {
      this.errorText = '表达式不能为空'
      return
    }
    try {
      ExpressionCompiler.compileForType(expr, this.editItem.type)
      if (this.isParametric()) {
        const param = this.paramValue.trim()
        if (param.length === 0) {
          this.errorText = 'y(t) 表达式不能为空'
          return
        }
        ExpressionCompiler.compileParametric(param)
      }
      this.errorText = ''
    } catch (error) {
      const err = error as Error
      this.errorText = err.message
    }
  }

  private confirm(): void {
    this.validate()
    if (this.errorText.length > 0) {
      return
    }
    const saved = this.editItem.clone()
    const trimmedName = this.nameValue.trim()
    saved.name = trimmedName.length > 0 ? trimmedName : this.exprValue.trim()
    saved.expr = this.exprValue.trim()
    saved.paramExpr = this.isParametric() ? this.paramValue.trim() : ''
    saved.color = this.colorValue
    this.onSave(saved)
    this.close()
  }

  private close(): void {
    this.controller?.close()
  }

  @Builder
  expressionInput(label: string, value: string, placeholder: string,
                  onChange: (next: string) => void) {
    Column({ space: 5 }) {
      Text(label)
        .fontSize(12)
        .fontColor(UiColors.subText(this.theme))
        .width('100%')
        .textAlign(TextAlign.Start)
      TextInput({ text: value, placeholder: placeholder })
        .fontSize(14)
        .fontColor(UiColors.text(this.theme))
        .placeholderColor(UiColors.faintText(this.theme))
        .caretColor(UiColors.ACCENT)
        .backgroundColor(UiColors.input(this.theme))
        .borderRadius(10)
        .height(40)
        .width('100%')
        .onChange((next: string) => {
          onChange(next)
        })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Text(this.dialogTitle)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(UiColors.text(this.theme))
        Blank()
        Text('×')
          .fontSize(22)
          .fontColor(UiColors.subText(this.theme))
          .padding({ left: 8, right: 4 })
          .onClick(() => {
            this.close()
          })
      }
      .width('100%')

      Column({ space: 5 }) {
        Text('名称')
          .fontSize(12)
          .fontColor(UiColors.subText(this.theme))
          .width('100%')
          .textAlign(TextAlign.Start)
        TextInput({ text: this.nameValue, placeholder: '例如：正弦波' })
          .fontSize(14)
          .fontColor(UiColors.text(this.theme))
          .placeholderColor(UiColors.faintText(this.theme))
          .caretColor(UiColors.ACCENT)
          .backgroundColor(UiColors.input(this.theme))
          .borderRadius(10)
          .height(40)
          .width('100%')
          .onChange((next: string) => {
            this.nameValue = next
          })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      this.expressionInput(this.firstLabel(), this.exprValue, this.firstPlaceholder(), (next: string) => {
        this.exprValue = next
        this.validate()
      })

      if (this.isParametric()) {
        this.expressionInput('y(t) =', this.paramValue, '例如 3*sin(t)', (next: string) => {
          this.paramValue = next
          this.validate()
        })
      }

      Text(this.variableHint())
        .fontSize(11)
        .fontColor(UiColors.faintText(this.theme))
        .lineHeight(16)
        .width('100%')
        .textAlign(TextAlign.Start)

      if (this.errorText.length > 0) {
        Text('表达式错误：' + this.errorText)
          .fontSize(12)
          .fontColor(UiColors.DANGER)
          .width('100%')
          .textAlign(TextAlign.Start)
      }

      ColorPicker({
        selectedColor: this.colorValue,
        onColorPicked: (color: string) => {
          this.colorValue = color
        }
      })

      Row({ space: 10 }) {
        Button('取消')
          .fontSize(14)
          .fontColor(UiColors.text(this.theme))
          .backgroundColor(UiColors.chip(this.theme))
          .layoutWeight(1)
          .height(40)
          .onClick(() => {
            this.close()
          })
        Button('保存')
          .fontSize(14)
          .fontColor(UiColors.ON_ACCENT)
          .backgroundColor(UiColors.ACCENT)
          .layoutWeight(1)
          .height(40)
          .enabled(this.errorText.length === 0 && this.exprValue.trim().length > 0)
          .opacity(this.errorText.length === 0 ? 1 : 0.5)
          .onClick(() => {
            this.confirm()
          })
      }
      .width('100%')
      .margin({ top: 2 })
    }
    .width('90%')
    .padding(20)
    .borderRadius(20)
    .backgroundColor(UiColors.card(this.theme))
    .border({ width: 1, color: UiColors.border(this.theme) })
  }
}
