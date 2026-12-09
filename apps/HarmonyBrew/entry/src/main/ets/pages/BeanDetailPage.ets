import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { Database } from '../model/Database';
import {
  Bean, PROCESS_OPTIONS, ROAST_OPTIONS, FLAVOR_TAG_OPTIONS,
  parseTags, stringifyTags, toggleTag
} from '../model/Bean';
import { todayStr, toInt } from '../utils/Format';

interface BeanParams {
  beanId: number;
}

@Entry
@Component
struct BeanDetailPage {
  private db: Database = Database.getInstance();

  @State beanId: number = 0;
  @State name: string = '';
  @State origin: string = '';
  @State processIndex: number = 0;
  @State roastIndex: number = 2;
  @State roastDate: string = '';
  @State openDate: string = '';
  @State stockText: string = '0';
  @State notes: string = '';
  @State tags: string[] = [];
  @State customTag: string = '';
  @State showConfirmDelete: boolean = false;
  @State saving: boolean = false;

  aboutToAppear(): void {
    const params = router.getParams() as BeanParams;
    if (params && params.beanId && params.beanId > 0) {
      this.beanId = params.beanId;
      this.loadBean();
    } else {
      this.roastDate = todayStr();
    }
  }

  private async loadBean(): Promise<void> {
    try {
      const bean: Bean | null = await this.db.getBeanById(this.beanId);
      if (!bean) {
        return;
      }
      this.name = bean.name;
      this.origin = bean.origin;
      const pIdx: number = PROCESS_OPTIONS.indexOf(bean.process);
      this.processIndex = pIdx >= 0 ? pIdx : 0;
      const rIdx: number = ROAST_OPTIONS.indexOf(bean.roastLevel);
      this.roastIndex = rIdx >= 0 ? rIdx : 2;
      this.roastDate = bean.roastDate;
      this.openDate = bean.openDate;
      this.stockText = '' + bean.stock;
      this.notes = bean.notes;
      this.tags = parseTags(bean.flavorTags);
    } catch (err) {
      console.error('load bean failed');
    }
  }

  private processOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    PROCESS_OPTIONS.forEach((item: string) => {
      options.push({ value: item });
    });
    return options;
  }

  private roastOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    ROAST_OPTIONS.forEach((item: string) => {
      options.push({ value: item });
    });
    return options;
  }

  private onToggleTag(tag: string): void {
    this.tags = toggleTag(this.tags, tag);
  }

  private addCustomTag(): void {
    const value: string = this.customTag.trim();
    if (value.length === 0) {
      return;
    }
    if (this.tags.indexOf(value) < 0) {
      const next: string[] = this.tags.slice();
      next.push(value);
      this.tags = next;
    }
    this.customTag = '';
  }

  private async save(): Promise<void> {
    if (this.name.trim().length === 0) {
      promptAction.showToast({ message: '请输入豆子名称' });
      return;
    }
    this.saving = true;
    try {
      const bean: Bean = {
        id: this.beanId,
        name: this.name.trim(),
        origin: this.origin.trim(),
        process: PROCESS_OPTIONS[this.processIndex],
        roastLevel: ROAST_OPTIONS[this.roastIndex],
        flavorTags: stringifyTags(this.tags),
        roastDate: this.roastDate.trim(),
        openDate: this.openDate.trim(),
        stock: toInt(this.stockText, 0),
        notes: this.notes,
        createdAt: Date.now()
      };
      if (this.beanId > 0) {
        await this.db.updateBean(bean);
      } else {
        await this.db.insertBean(bean);
      }
      promptAction.showToast({ message: '已保存' });
      router.back();
    } catch (err) {
      promptAction.showToast({ message: '保存失败' });
    }
    this.saving = false;
  }

  private async doDelete(): Promise<void> {
    try {
      await this.db.deleteBean(this.beanId);
      promptAction.showToast({ message: '已删除' });
      router.back();
    } catch (err) {
      promptAction.showToast({ message: '删除失败' });
    }
  }

  @Builder
  fieldLabel(text: string) {
    Text(text)
      .fontSize(13)
      .fontWeight(FontWeight.Medium)
      .fontColor($r('app.color.text_secondary'))
      .width('100%')
  }

  build() {
    Column() {
      Row() {
        Text('‹ 返回')
          .fontSize(15)
          .fontColor($r('app.color.text_on_dark'))
          .onClick(() => {
            router.back();
          })
        Text(this.beanId > 0 ? '编辑豆子' : '新建豆子')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_on_dark'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text(this.saving ? '保存中' : '保存')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.accent'))
          .onClick(() => {
            this.save();
          })
      }
      .width('100%')
      .height(52)
      .padding({ left: 16, right: 16 })
      .backgroundColor($r('app.color.brand_primary'))

      Scroll() {
        Column({ space: 16 }) {
          Column({ space: 8 }) {
            this.fieldLabel('豆子名称')
            TextInput({ text: this.name, placeholder: '如：埃塞俄比亚 耶加雪菲' })
              .fontSize(14)
              .height(44)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(10)
              .onChange((value: string) => {
                this.name = value;
              })
          }
          .width('100%')

          Column({ space: 8 }) {
            this.fieldLabel('产地 / 庄园')
            TextInput({ text: this.origin, placeholder: '如：埃塞俄比亚 耶加雪菲' })
              .fontSize(14)
              .height(44)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(10)
              .onChange((value: string) => {
                this.origin = value;
              })
          }
          .width('100%')

          Row({ space: 12 }) {
            Column({ space: 8 }) {
              this.fieldLabel('处理法')
              Select(this.processOptions())
                .selected(this.processIndex)
                .value(PROCESS_OPTIONS[this.processIndex])
                .font({ size: 14 })
                .fontColor($r('app.color.text_primary'))
                .backgroundColor($r('app.color.surface'))
                .width('100%')
                .onSelect((index: number) => {
                  this.processIndex = index;
                })
            }
            .layoutWeight(1)

            Column({ space: 8 }) {
              this.fieldLabel('烘焙度')
              Select(this.roastOptions())
                .selected(this.roastIndex)
                .value(ROAST_OPTIONS[this.roastIndex])
                .font({ size: 14 })
                .fontColor($r('app.color.text_primary'))
                .backgroundColor($r('app.color.surface'))
                .width('100%')
                .onSelect((index: number) => {
                  this.roastIndex = index;
                })
            }
            .layoutWeight(1)
          }
          .width('100%')

          Column({ space: 8 }) {
            this.fieldLabel('烘焙日期（YYYY-MM-DD）')
            Row({ space: 8 }) {
              TextInput({ text: this.roastDate, placeholder: '2026-01-01' })
                .fontSize(14)
                .height(44)
                .layoutWeight(1)
                .backgroundColor($r('app.color.surface'))
                .borderRadius(10)
                .onChange((value: string) => {
                  this.roastDate = value;
                })
              Button('今天')
                .fontSize(13)
                .height(44)
                .fontColor($r('app.color.brand_primary'))
                .backgroundColor($r('app.color.accent_soft'))
                .onClick(() => {
                  this.roastDate = todayStr();
                })
            }
            .width('100%')
          }
          .width('100%')

          Column({ space: 8 }) {
            this.fieldLabel('开封日期（可留空表示未开封）')
            Row({ space: 8 }) {
              TextInput({ text: this.openDate, placeholder: '留空 = 未开封' })
                .fontSize(14)
                .height(44)
                .layoutWeight(1)
                .backgroundColor($r('app.color.surface'))
                .borderRadius(10)
                .onChange((value: string) => {
                  this.openDate = value;
                })
              Button('今天')
                .fontSize(13)
                .height(44)
                .fontColor($r('app.color.brand_primary'))
                .backgroundColor($r('app.color.accent_soft'))
                .onClick(() => {
                  this.openDate = todayStr();
                })
              Button('清空')
                .fontSize(13)
                .height(44)
                .fontColor($r('app.color.text_secondary'))
                .backgroundColor($r('app.color.surface'))
                .onClick(() => {
                  this.openDate = '';
                })
            }
            .width('100%')
          }
          .width('100%')

          Column({ space: 8 }) {
            this.fieldLabel('库存（克）')
            TextInput({ text: this.stockText, placeholder: '200' })
              .type(InputType.Number)
              .fontSize(14)
              .height(44)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(10)
              .onChange((value: string) => {
                this.stockText = value;
              })
          }
          .width('100%')

          Column({ space: 8 }) {
            this.fieldLabel('风味标签')
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(FLAVOR_TAG_OPTIONS, (tag: string) => {
                Text(tag)
                  .fontSize(13)
                  .fontColor(this.tags.indexOf(tag) >= 0 ? $r('app.color.brand_deep') : $r('app.color.text_secondary'))
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .margin({ right: 8, bottom: 8 })
                  .borderRadius(14)
                  .backgroundColor(this.tags.indexOf(tag) >= 0 ? $r('app.color.accent') : $r('app.color.surface'))
                  .border({ width: 1, color: $r('app.color.divider') })
                  .onClick(() => {
                    this.onToggleTag(tag);
                  })
              }, (tag: string) => tag)
            }
            .width('100%')

            Row({ space: 8 }) {
              TextInput({ text: this.customTag, placeholder: '自定义风味标签' })
                .fontSize(13)
                .height(40)
                .layoutWeight(1)
                .backgroundColor($r('app.color.surface'))
                .borderRadius(10)
                .onChange((value: string) => {
                  this.customTag = value;
                })
              Button('添加')
                .fontSize(13)
                .height(40)
                .fontColor($r('app.color.brand_primary'))
                .backgroundColor($r('app.color.accent_soft'))
                .onClick(() => {
                  this.addCustomTag();
                })
            }
            .width('100%')

            if (this.tags.length > 0) {
              Text('已选：' + this.tags.join('、'))
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .width('100%')
            }
          }
          .width('100%')

          Column({ space: 8 }) {
            this.fieldLabel('备注')
            TextArea({ text: this.notes, placeholder: '烘焙商、处理批次、冲煮建议…' })
              .fontSize(14)
              .height(96)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(10)
              .onChange((value: string) => {
                this.notes = value;
              })
          }
          .width('100%')

          if (this.beanId > 0) {
            if (this.showConfirmDelete) {
              Row({ space: 12 }) {
                Text('确认删除这支豆子？')
                  .fontSize(13)
                  .fontColor($r('app.color.text_primary'))
                  .layoutWeight(1)
                Button('取消')
                  .fontSize(13)
                  .backgroundColor($r('app.color.surface'))
                  .fontColor($r('app.color.text_secondary'))
                  .onClick(() => {
                    this.showConfirmDelete = false;
                  })
                Button('删除')
                  .fontSize(13)
                  .backgroundColor($r('app.color.danger'))
                  .onClick(() => {
                    this.doDelete();
                  })
              }
              .width('100%')
              .padding(12)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(10)
            } else {
              Button('删除这支豆子')
                .fontSize(14)
                .width('100%')
                .height(44)
                .fontColor($r('app.color.danger'))
                .backgroundColor($r('app.color.surface'))
                .borderRadius(10)
                .onClick(() => {
                  this.showConfirmDelete = true;
                })
            }
          }
        }
        .width('100%')
        .padding(18)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
