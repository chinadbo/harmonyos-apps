/**
 * 函数管理 Tab
 * 增删改、启停、颜色、预设模板。
 */

import common from '@ohos.app.ability.common'
import promptAction from '@ohos.promptAction'
import { FunctionItem, FunctionType } from '../model/FunctionItem'
import { PresetTemplate, Presets } from '../model/Presets'
import { UiColors } from '../model/UiTheme'
import { FunctionStore } from '../store/FunctionStore'
import { FunctionEditDialog } from '../components/FunctionEditDialog'

@Component
export struct FunctionsTab {
  @StorageLink('functionList') functions: FunctionItem[] = []
  @StorageProp('theme') theme: string = 'dark'

  private dialogController: CustomDialogController | null = null

  private cartesianList(): FunctionItem[] {
    const result: FunctionItem[] = []
    for (let i = 0; i < this.functions.length; i++) {
      if (this.functions[i].type === FunctionType.CARTESIAN) {
        result.push(this.functions[i])
      }
    }
    return result
  }

  private nextSort(): number {
    return FunctionStore.nextSort(this.functions)
  }

  private openNewDialog(): void {
    const draft = FunctionItem.create('sin(x)', '新函数', Presets.colorAt(this.functions.length),
      FunctionType.CARTESIAN, '', this.nextSort())
    this.openEditor(draft, '新建函数')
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
      promptAction.showToast({ message: '已添加预设「' + template.label + '」' })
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
      message: '确定要删除「' + item.name + '」吗？此操作不可撤销。',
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

  @Builder
  presetChip(template: PresetTemplate) {
    Row({ space: 6 }) {
      Column()
        .width(8)
        .height(8)
        .borderRadius(4)
        .backgroundColor(template.color)
      Text(template.label)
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
  functionRow(item: FunctionItem) {
    Row({ space: 10 }) {
      Column()
        .width(8)
        .height(38)
        .borderRadius(4)
        .backgroundColor(item.enabled ? item.color : UiColors.faintText(this.theme))

      Column({ space: 3 }) {
        Text(item.name.length > 0 ? item.name : item.expr)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(UiColors.text(this.theme))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .textAlign(TextAlign.Start)
        Text('y = ' + item.expr)
          .fontSize(12)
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
        .width(42)
        .height(26)
        .onChange((isOn: boolean) => {
          this.setEnabled(item, isOn)
        })

      Text('编辑')
        .fontSize(12)
        .fontColor(UiColors.ACCENT)
        .padding({ left: 4, right: 4, top: 8, bottom: 8 })
        .onClick(() => {
          this.openEditor(item.clone(), '编辑函数')
        })

      Text('删除')
        .fontSize(12)
        .fontColor(UiColors.DANGER)
        .padding({ left: 4, right: 2, top: 8, bottom: 8 })
        .onClick(() => {
          this.confirmDelete(item)
        })
    }
    .width('100%')
    .padding(12)
    .borderRadius(14)
    .backgroundColor(UiColors.card(this.theme))
    .border({ width: 1, color: UiColors.border(this.theme) })
    .opacity(item.enabled ? 1 : 0.7)
  }

  build() {
    Column() {
      Row() {
        Column({ space: 2 }) {
          Text('函数管理')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(UiColors.text(this.theme))
          Text('共 ' + this.cartesianList().length + ' 个直角坐标函数')
            .fontSize(11)
            .fontColor(UiColors.faintText(this.theme))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button('新增函数')
          .fontSize(13)
          .fontColor(UiColors.ON_ACCENT)
          .backgroundColor(UiColors.ACCENT)
          .height(34)
          .borderRadius(17)
          .onClick(() => {
            this.openNewDialog()
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 6 })

      Column({ space: 6 }) {
        Text('预设模板')
          .fontSize(11)
          .fontColor(UiColors.faintText(this.theme))
          .width('100%')
          .textAlign(TextAlign.Start)
        Scroll() {
          Row({ space: 8 }) {
            ForEach(Presets.cartesian(), (template: PresetTemplate) => {
              this.presetChip(template)
            }, (template: PresetTemplate) => template.expr)
          }
          .padding({ right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }
      .width('100%')
      .padding({ left: 16, right: 0, bottom: 8 })
      .alignItems(HorizontalAlign.Start)

      if (this.cartesianList().length === 0) {
        Column({ space: 8 }) {
          Text('ƒ(x)')
            .fontSize(44)
            .fontColor(UiColors.chip(this.theme))
          Text('还没有函数')
            .fontSize(14)
            .fontColor(UiColors.subText(this.theme))
          Text('点击右上角「新增函数」，或从上方预设模板开始')
            .fontSize(12)
            .fontColor(UiColors.faintText(this.theme))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 8 }) {
          ForEach(this.cartesianList(), (item: FunctionItem) => {
            ListItem() {
              this.functionRow(item)
            }
          }, (item: FunctionItem) => item.id)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 4, bottom: 8 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
