import promptAction from '@ohos.promptAction';
import { ChoreDao } from '../db/ChoreDao';
import { Chore, FREQ_OPTIONS, FreqOption, frequencyLabel, frequencyShort } from '../model/Chore';
import { CATEGORIES, categoryColor, importMissingPresets } from '../data/PresetChores';
import { EmptyView } from '../components/EmptyView';

@Component
export struct ChoreView {
  @Prop @Watch('onActiveChange') active: boolean = false;

  @State loading: boolean = true;
  @State chores: Chore[] = [];
  @State importing: boolean = false;

  private dao: ChoreDao = new ChoreDao();
  private editingChore: Chore | null = null;

  private editDialog: CustomDialogController = new CustomDialogController({
    builder: ChoreEditDialog({
      getChore: (): Chore | null => this.editingChore,
      onSave: (c: Chore): void => {
        this.saveChore(c);
      },
      onDelete: (c: Chore): void => {
        this.confirmDelete(c);
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    if (this.active) {
      this.load();
    }
  }

  onActiveChange(propName: string): void {
    if (this.active) {
      this.load();
    }
  }

  private async load(): Promise<void> {
    try {
      this.chores = await this.dao.queryAll();
    } catch (err) {
      console.error('ChoreView load failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '家务库加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private choresOf(category: string): Chore[] {
    const list: Chore[] = [];
    for (let i = 0; i < this.chores.length; i++) {
      if (this.chores[i].category === category) {
        list.push(this.chores[i]);
      }
    }
    return list;
  }

  private activeTotal(): number {
    let cnt: number = 0;
    for (let i = 0; i < this.chores.length; i++) {
      if (this.chores[i].active) {
        cnt++;
      }
    }
    return cnt;
  }

  private openAdd(): void {
    this.editingChore = null;
    this.editDialog.open();
  }

  private openEdit(chore: Chore): void {
    this.editingChore = chore;
    this.editDialog.open();
  }

  private async saveChore(c: Chore): Promise<void> {
    try {
      if (c.id > 0) {
        await this.dao.update(c);
      } else {
        await this.dao.insert(c);
      }
      promptAction.showToast({ message: c.id > 0 ? '已保存修改' : '已添加到家务库' });
      await this.load();
    } catch (err) {
      console.error('saveChore failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存失败，请重试' });
    }
  }

  private confirmDelete(c: Chore): void {
    AlertDialog.show({
      title: '删除家务',
      message: '确定删除「' + c.title + '」吗？该家务的历史打卡记录也会一并清除。',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E86A5E',
        action: () => {
          this.deleteChore(c.id);
        }
      }
    });
  }

  private async deleteChore(id: number): Promise<void> {
    try {
      await this.dao.delete(id);
      promptAction.showToast({ message: '已删除' });
      await this.load();
    } catch (err) {
      console.error('deleteChore failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '删除失败，请重试' });
    }
  }

  private async toggleActive(c: Chore, isOn: boolean): Promise<void> {
    try {
      await this.dao.setActive(c.id, isOn);
      await this.load();
    } catch (err) {
      console.error('toggleActive failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '状态更新失败' });
    }
  }

  private async importPresets(): Promise<void> {
    if (this.importing) {
      return;
    }
    this.importing = true;
    try {
      const added: number = await importMissingPresets();
      if (added > 0) {
        promptAction.showToast({ message: '已导入 ' + added.toString() + ' 项预置家务' });
      } else {
        promptAction.showToast({ message: '预置家务已全部导入' });
      }
      await this.load();
    } catch (err) {
      console.error('importPresets failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '导入失败，请重试' });
    } finally {
      this.importing = false;
    }
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Row() {
          Column({ space: 3 }) {
            Text('家务库')
              .fontSize(23)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2A2E')
            Text('共 ' + this.chores.length.toString() + ' 项 · 启用 ' + this.activeTotal().toString() + ' 项')
              .fontSize(12)
              .fontColor('#7C8B8F')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Text('导入预置')
            .fontSize(12)
            .fontColor('#2E9B8A')
            .padding({ left: 10, right: 10, top: 7, bottom: 7 })
            .backgroundColor('#E7F4F1')
            .borderRadius(12)
            .margin({ right: 8 })
            .onClick(() => {
              this.importPresets();
            })

          Text('＋ 新建')
            .fontSize(12)
            .fontColor(Color.White)
            .padding({ left: 12, right: 12, top: 7, bottom: 7 })
            .backgroundColor('#2E9B8A')
            .borderRadius(12)
            .onClick(() => {
              this.openAdd();
            })
        }
        .width('100%')

        if (this.loading) {
          Column({ space: 10 }) {
            LoadingProgress()
              .width(36)
              .height(36)
              .color('#2E9B8A')
            Text('正在加载家务库…')
              .fontSize(12)
              .fontColor('#8A979B')
          }
          .width('100%')
          .padding({ top: 60 })
        } else if (this.chores.length === 0) {
          EmptyView({
            icon: '🧹',
            title: '家务库还是空的',
            subtitle: '一键导入 20+ 项常见家务，或自定义添加你家专属的家务',
            actionText: '导入预置家务',
            onAction: () => {
              this.importPresets();
            }
          })
        } else {
          ForEach(CATEGORIES, (category: string) => {
            if (this.choresOf(category).length > 0) {
              Column({ space: 8 }) {
                Row({ space: 6 }) {
                  Circle()
                    .width(8)
                    .height(8)
                    .fill(categoryColor(category))
                  Text(category)
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1F2A2E')
                  Text(this.choresOf(category).length.toString() + ' 项')
                    .fontSize(11)
                    .fontColor('#9AA8AB')
                }
                .width('100%')
                .padding({ left: 4 })

                ForEach(this.choresOf(category), (chore: Chore) => {
                  Row({ space: 10 }) {
                    Stack({ alignContent: Alignment.Center }) {
                      Text(chore.icon)
                        .fontSize(20)
                    }
                    .width(42)
                    .height(42)
                    .backgroundColor('#F0F6F5')
                    .borderRadius(13)

                    Column({ space: 3 }) {
                      Text(chore.title)
                        .fontSize(15)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(chore.active ? '#1F2A2E' : '#9AA8AB')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Row({ space: 6 }) {
                        Text(frequencyShort(chore.frequency))
                          .fontSize(10)
                          .fontColor(categoryColor(category))
                          .backgroundColor('#F1F6F5')
                          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                          .borderRadius(8)
                        Text(frequencyLabel(chore))
                          .fontSize(11)
                          .fontColor('#8A979B')
                        if (!chore.active) {
                          Text('已停用')
                            .fontSize(10)
                            .fontColor('#B7791F')
                            .backgroundColor('#FFF4E0')
                            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                            .borderRadius(8)
                        }
                      }
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)

                    Toggle({ type: ToggleType.Switch, isOn: chore.active })
                      .selectedColor('#2E9B8A')
                      .onChange((isOn: boolean) => {
                        if (isOn !== chore.active) {
                          this.toggleActive(chore, isOn);
                        }
                      })
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor(Color.White)
                  .borderRadius(16)
                  .opacity(chore.active ? 1 : 0.78)
                  .shadow({ radius: 8, color: '#120E2A2A', offsetY: 2 })
                  .onClick(() => {
                    this.openEdit(chore);
                  })
                }, (chore: Chore): string => chore.id.toString() + '|' + chore.title + '|' + chore.icon + '|' +
                  chore.frequency + '|' + chore.times.toString() + '|' + chore.perDays.toString() + '|' +
                  chore.category + '|' + (chore.active ? '1' : '0'))
              }
              .width('100%')
            }
          }, (category: string): string => 'cat_' + category)
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F7F6')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}

@CustomDialog
struct ChoreEditDialog {
  controller?: CustomDialogController;
  getChore: () => Chore | null = () => null;
  onSave: (chore: Chore) => void = () => {};
  onDelete: (chore: Chore) => void = () => {};

  @State title: string = '';
  @State icon: string = '🧹';
  @State category: string = '清洁';
  @State frequency: string = 'daily';
  @State timesText: string = '1';
  @State perDaysText: string = '7';
  @State active: boolean = true;
  @State editingId: number = 0;
  @State createdAt: number = 0;
  @State errorMsg: string = '';

  aboutToAppear(): void {
    const c: Chore | null = this.getChore();
    this.errorMsg = '';
    if (c !== null) {
      this.title = c.title;
      this.icon = c.icon;
      this.category = c.category;
      this.frequency = c.frequency;
      this.timesText = c.times.toString();
      this.perDaysText = (c.perDays > 0 ? c.perDays : 7).toString();
      this.active = c.active;
      this.editingId = c.id;
      this.createdAt = c.createdAt;
    } else {
      this.title = '';
      this.icon = '🧹';
      this.category = '清洁';
      this.frequency = 'daily';
      this.timesText = '1';
      this.perDaysText = '7';
      this.active = true;
      this.editingId = 0;
      this.createdAt = 0;
    }
  }

  private timesLabel(): string {
    if (this.frequency === 'weekly') {
      return '每周次数';
    }
    if (this.frequency === 'monthly') {
      return '每月次数';
    }
    return '每天次数';
  }

  private hintText(): string {
    if (this.frequency === 'daily') {
      return '每天都会生成该家务的任务';
    }
    if (this.frequency === 'weekly') {
      return '每周次数会均匀分散到周一至周日（例如每周 3 次 → 周一、周四、周日）';
    }
    if (this.frequency === 'monthly') {
      return '每月次数会均匀分散到 30 天周期内，周期从创建当天开始计算';
    }
    return '从创建当天起，每 N 天执行一次（可设置周期内执行次数）';
  }

  private adjustTimes(delta: number): void {
    let v: number = parseInt(this.timesText, 10);
    if (Number.isNaN(v)) {
      v = 1;
    }
    const maxTimes: number = this.frequency === 'weekly' ? 7 : (this.frequency === 'monthly' ? 30 : 10);
    v = Math.min(maxTimes, Math.max(1, v + delta));
    this.timesText = v.toString();
    this.errorMsg = '';
  }

  private buildChore(): Chore | null {
    const t: string = this.title.trim();
    if (t === '') {
      this.errorMsg = '请填写家务名称';
      return null;
    }
    let times: number = parseInt(this.timesText, 10);
    if (Number.isNaN(times) || times < 1) {
      times = 1;
    }
    let perDays: number = parseInt(this.perDaysText, 10);
    if (Number.isNaN(perDays) || perDays < 1) {
      perDays = 1;
    }
    if (perDays > 365) {
      perDays = 365;
    }
    if (this.frequency === 'daily') {
      times = Math.min(10, times);
      perDays = 1;
    } else if (this.frequency === 'weekly') {
      times = Math.min(7, times);
      perDays = 7;
    } else if (this.frequency === 'monthly') {
      times = Math.min(30, times);
      perDays = 30;
    } else {
      perDays = Math.min(365, perDays);
      times = 1;
    }
    const c: Chore = new Chore();
    c.id = this.editingId;
    c.title = t;
    c.icon = this.icon.trim() === '' ? '🧹' : this.icon.trim();
    c.frequency = this.frequency;
    c.times = times;
    c.perDays = perDays;
    c.category = this.category;
    c.active = this.active;
    c.createdAt = this.createdAt > 0 ? this.createdAt : Date.now();
    return c;
  }

  build() {
    Column({ space: 12 }) {
      Text(this.editingId > 0 ? '编辑家务' : '新增家务')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2A2E')

      Row({ space: 10 }) {
        TextInput({ text: this.icon, placeholder: '图标' })
          .width(70)
          .height(44)
          .fontSize(18)
          .textAlign(TextAlign.Center)
          .backgroundColor('#F3F6F6')
          .borderRadius(12)
          .maxLength(4)
          .onChange((value: string) => {
            this.icon = value;
          })
        TextInput({ text: this.title, placeholder: '家务名称，如：洗碗' })
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#F3F6F6')
          .borderRadius(12)
          .maxLength(20)
          .onChange((value: string) => {
            this.title = value;
            if (value.trim() !== '') {
              this.errorMsg = '';
            }
          })
      }
      .width('100%')

      Column({ space: 6 }) {
        Text('分类')
          .fontSize(12)
          .fontColor('#5B6B6F')
          .width('100%')
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(CATEGORIES, (cat: string) => {
            Text(cat)
              .fontSize(12)
              .fontColor(this.category === cat ? '#FFFFFF' : '#5B6B6F')
              .padding({ left: 12, right: 12, top: 7, bottom: 7 })
              .margin({ right: 8, bottom: 6 })
              .backgroundColor(this.category === cat ? categoryColor(cat) : '#F1F5F4')
              .borderRadius(12)
              .onClick(() => {
                this.category = cat;
              })
          }, (cat: string): string => 'cat_' + cat)
        }
        .width('100%')
      }
      .width('100%')

      Column({ space: 6 }) {
        Text('频率')
          .fontSize(12)
          .fontColor('#5B6B6F')
          .width('100%')
        Row({ space: 8 }) {
          ForEach(FREQ_OPTIONS, (opt: FreqOption) => {
            Text(opt.label)
              .fontSize(12)
              .fontColor(this.frequency === opt.value ? '#FFFFFF' : '#5B6B6F')
              .padding({ left: 12, right: 12, top: 7, bottom: 7 })
              .backgroundColor(this.frequency === opt.value ? '#2E9B8A' : '#F1F5F4')
              .borderRadius(12)
              .onClick(() => {
                this.frequency = opt.value;
                this.errorMsg = '';
              })
          }, (opt: FreqOption): string => 'freq_' + opt.value)
        }
        .width('100%')
        Text(this.hintText())
          .fontSize(10)
          .fontColor('#9AA8AB')
          .lineHeight(15)
          .width('100%')
      }
      .width('100%')

      if (this.frequency === 'custom') {
        Row({ space: 10 }) {
          Text('间隔天数')
            .fontSize(13)
            .fontColor('#5B6B6F')
            .layoutWeight(1)
          TextInput({ text: this.perDaysText, placeholder: 'N' })
            .type(InputType.Number)
            .width(84)
            .height(40)
            .textAlign(TextAlign.Center)
            .backgroundColor('#F3F6F6')
            .borderRadius(12)
            .maxLength(3)
            .onChange((value: string) => {
              this.perDaysText = value;
            })
          Text('天 / 次')
            .fontSize(12)
            .fontColor('#8A979B')
        }
        .width('100%')
      } else {
        Row({ space: 10 }) {
          Text(this.timesLabel())
            .fontSize(13)
            .fontColor('#5B6B6F')
            .layoutWeight(1)
          Stack({ alignContent: Alignment.Center }) {
            Text('−')
              .fontSize(16)
              .fontColor('#2E9B8A')
          }
          .width(36)
          .height(36)
          .backgroundColor('#E7F4F1')
          .borderRadius(18)
          .onClick(() => {
            this.adjustTimes(-1);
          })

          Text(this.timesText)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2A2E')
            .width(30)
            .textAlign(TextAlign.Center)

          Stack({ alignContent: Alignment.Center }) {
            Text('＋')
              .fontSize(14)
              .fontColor('#2E9B8A')
          }
          .width(36)
          .height(36)
          .backgroundColor('#E7F4F1')
          .borderRadius(18)
          .onClick(() => {
            this.adjustTimes(1);
          })
        }
        .width('100%')
      }

      Row() {
        Column({ space: 2 }) {
          Text('启用该家务')
            .fontSize(13)
            .fontColor('#1F2A2E')
          Text('停用后不会出现在排班与今日待办中')
            .fontSize(10)
            .fontColor('#9AA8AB')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.active })
          .selectedColor('#2E9B8A')
          .onChange((isOn: boolean) => {
            this.active = isOn;
          })
      }
      .width('100%')

      if (this.errorMsg !== '') {
        Text(this.errorMsg)
          .fontSize(12)
          .fontColor('#E86A5E')
          .width('100%')
      }

      Row({ space: 10 }) {
        if (this.editingId > 0) {
          Button('删除')
            .height(42)
            .fontSize(14)
            .fontColor('#E86A5E')
            .backgroundColor('#FDEDEB')
            .padding({ left: 16, right: 16 })
            .onClick(() => {
              const c: Chore | null = this.getChore();
              this.controller?.close();
              if (c !== null) {
                this.onDelete(c);
              }
            })
        }
        Button('取消')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#5B6B6F')
          .backgroundColor('#EEF2F2')
          .onClick(() => {
            this.controller?.close();
          })
        Button('保存')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#2E9B8A')
          .onClick(() => {
            const c: Chore | null = this.buildChore();
            if (c === null) {
              return;
            }
            this.onSave(c);
            this.controller?.close();
          })
      }
      .width('100%')
      .margin({ top: 2 })
    }
    .width('90%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(22)
  }
}
