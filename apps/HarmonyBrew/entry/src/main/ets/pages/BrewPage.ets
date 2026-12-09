import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { Database } from '../model/Database';
import { Bean } from '../model/Bean';
import { BrewStepPlan, totalWaterOf, totalDurationOf, cloneStepPlans } from '../model/BrewStep';
import { BrewTemplate, findTemplate, METHOD_OPTIONS } from '../service/BrewTemplates';
import { Prefs, PREF_KEYS } from '../service/Prefs';
import { BrewStepEditor } from '../components/BrewStepEditor';
import { calcRatio } from '../model/BrewSession';
import { clamp, toInt, mmss } from '../utils/Format';

interface TimerParams {
  beanId: number;
  beanName: string;
  method: string;
  dose: number;
  water: number;
  temp: number;
  grind: string;
  steps: BrewStepPlan[];
}

@Component
export struct BrewPage {
  private db: Database = Database.getInstance();
  private prefs: Prefs = Prefs.getInstance();
  private initialized: boolean = false;

  @State beans: Bean[] = [];
  @State beanIndex: number = 0;
  @State methodIndex: number = 0;
  @State method: string = 'V60';
  @State dose: number = 15;
  @State water: number = 250;
  @State temp: number = 92;
  @State grind: string = '';
  @State doseText: string = '15';
  @State waterText: string = '250';
  @State tempText: string = '92';
  @State steps: BrewStepPlan[] = [];
  @State showEditor: boolean = false;

  private prefDose: number = 0;
  private prefRatio: number = 0;
  private prefTemp: number = 0;

  @StorageProp('brewRefreshTick') @Watch('onRefresh') refreshTick: number = 0;

  aboutToAppear(): void {
    if (!this.initialized) {
      this.initialized = true;
      this.init();
    }
  }

  onRefresh(): void {
    this.reloadBeans();
  }

  private async init(): Promise<void> {
    try {
      this.prefDose = await this.prefs.getNumber(PREF_KEYS.DEFAULT_DOSE, 0);
      this.prefRatio = await this.prefs.getNumber(PREF_KEYS.DEFAULT_RATIO, 0);
      this.prefTemp = await this.prefs.getNumber(PREF_KEYS.DEFAULT_TEMP, 0);
      const defaultMethod: string = await this.prefs.getString(PREF_KEYS.DEFAULT_METHOD, 'V60');
      const idx: number = METHOD_OPTIONS.indexOf(defaultMethod);
      this.methodIndex = idx >= 0 ? idx : 0;
      this.applyTemplate(METHOD_OPTIONS[this.methodIndex]);
    } catch (err) {
      this.applyTemplate('V60');
    }
    await this.reloadBeans();
  }

  private async reloadBeans(): Promise<void> {
    try {
      this.beans = await this.db.getAllBeans();
      if (this.beanIndex >= this.beans.length) {
        this.beanIndex = 0;
      }
    } catch (err) {
      this.beans = [];
    }
  }

  private rescaleSteps(source: BrewStepPlan[], oldWater: number, newWater: number): BrewStepPlan[] {
    const cloned: BrewStepPlan[] = cloneStepPlans(source);
    if (oldWater <= 0 || newWater <= 0) {
      return cloned;
    }
    const factor: number = newWater / oldWater;
    let sum: number = 0;
    let lastWaterIndex: number = -1;
    cloned.forEach((item: BrewStepPlan) => {
      if (item.waterAmount > 0) {
        item.waterAmount = Math.round(item.waterAmount * factor);
        sum += item.waterAmount;
        lastWaterIndex = item.seq - 1;
      }
    });
    if (lastWaterIndex >= 0) {
      const diff: number = newWater - sum;
      const adjusted: number = cloned[lastWaterIndex].waterAmount + diff;
      cloned[lastWaterIndex].waterAmount = adjusted > 0 ? adjusted : 0;
    }
    return cloned;
  }

  private applyTemplate(method: string): void {
    const tpl: BrewTemplate = findTemplate(method);
    this.method = tpl.method;
    const dose: number = this.prefDose > 0 ? this.prefDose : tpl.dose;
    const temp: number = this.prefTemp > 0 ? this.prefTemp : tpl.temp;
    const ratio: number = this.prefRatio > 0 ? this.prefRatio : (tpl.water / tpl.dose);
    const water: number = Math.round(dose * ratio);

    this.dose = dose;
    this.temp = temp;
    this.grind = tpl.grind;
    this.water = water;
    this.doseText = '' + dose;
    this.tempText = '' + temp;
    this.waterText = '' + water;
    this.steps = this.rescaleSteps(tpl.steps, tpl.water, water);
  }

  private selectMethod(index: number): void {
    this.methodIndex = index;
    this.showEditor = false;
    this.applyTemplate(METHOD_OPTIONS[index]);
  }

  private beanOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.beans.forEach((item: Bean) => {
      options.push({ value: item.name });
    });
    return options;
  }

  private ratioText(): string {
    return calcRatio(this.dose, this.water);
  }

  private startBrew(): void {
    if (this.beans.length === 0) {
      promptAction.showToast({ message: '请先在豆子库添加咖啡豆' });
      return;
    }
    if (this.steps.length === 0) {
      promptAction.showToast({ message: '注水方案不能为空' });
      return;
    }
    if (this.dose <= 0 || this.water <= 0) {
      promptAction.showToast({ message: '粉量与水量需大于 0' });
      return;
    }
    const bean: Bean = this.beans[clamp(this.beanIndex, 0, this.beans.length - 1)];
    const params: TimerParams = {
      beanId: bean.id,
      beanName: bean.name,
      method: this.method,
      dose: this.dose,
      water: this.water,
      temp: this.temp,
      grind: this.grind,
      steps: this.steps
    };
    router.pushUrl({ url: 'pages/TimerPage', params: params });
  }

  @Builder
  sectionTitle(title: string) {
    Text(title)
      .fontSize(14)
      .fontWeight(FontWeight.Bold)
      .fontColor($r('app.color.brand_primary'))
      .width('100%')
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Column({ space: 4 }) {
          Text('冲煮向导')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('选择豆子与器具，一键套用参数并开始计时')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        // 选豆
        Column({ space: 8 }) {
          this.sectionTitle('选择咖啡豆')
          if (this.beans.length === 0) {
            Row({ space: 8 }) {
              Text('豆子库为空，请先添加一支豆子')
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
                .layoutWeight(1)
              Button('去添加')
                .fontSize(13)
                .fontColor($r('app.color.brand_primary'))
                .backgroundColor($r('app.color.accent'))
                .onClick(() => {
                  router.pushUrl({ url: 'pages/BeanDetailPage', params: { beanId: 0 } });
                })
            }
            .width('100%')
          } else {
            Select(this.beanOptions())
              .selected(this.beanIndex)
              .value(this.beans[this.beanIndex].name)
              .font({ size: 14 })
              .fontColor($r('app.color.text_primary'))
              .backgroundColor($r('app.color.surface'))
              .width('100%')
              .onSelect((index: number) => {
                this.beanIndex = index;
              })
            Text((this.beans[this.beanIndex].origin.length > 0 ? this.beans[this.beanIndex].origin : '产地未知') +
              ' · ' + this.beans[this.beanIndex].process + ' · ' + this.beans[this.beanIndex].roastLevel)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .width('100%')
          }
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)

        // 器具模板
        Column({ space: 10 }) {
          this.sectionTitle('器具模板')
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(METHOD_OPTIONS, (name: string, index: number) => {
              Text(name)
                .fontSize(14)
                .fontColor(this.methodIndex === index ? $r('app.color.brand_deep') : $r('app.color.text_secondary'))
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .margin({ right: 8, bottom: 8 })
                .borderRadius(18)
                .backgroundColor(this.methodIndex === index ? $r('app.color.accent') : $r('app.color.surface_alt'))
                .border({ width: 1, color: $r('app.color.divider') })
                .onClick(() => {
                  this.selectMethod(index);
                })
            }, (name: string) => name)
          }
          .width('100%')
          Text(findTemplate(this.method).subtitle)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)

        // 参数
        Column({ space: 10 }) {
          this.sectionTitle('参数设置')
          Row({ space: 10 }) {
            Column({ space: 4 }) {
              Text('粉量 (g)').fontSize(11).fontColor($r('app.color.text_secondary'))
              TextInput({ text: this.doseText })
                .type(InputType.Number)
                .fontSize(14)
                .height(40)
                .backgroundColor($r('app.color.surface_alt'))
                .borderRadius(8)
                .onChange((value: string) => {
                  this.doseText = value;
                  this.dose = toInt(value, this.dose);
                })
            }
            .layoutWeight(1)
            Column({ space: 4 }) {
              Text('水量 (g)').fontSize(11).fontColor($r('app.color.text_secondary'))
              TextInput({ text: this.waterText })
                .type(InputType.Number)
                .fontSize(14)
                .height(40)
                .backgroundColor($r('app.color.surface_alt'))
                .borderRadius(8)
                .onChange((value: string) => {
                  this.waterText = value;
                  this.water = toInt(value, this.water);
                })
            }
            .layoutWeight(1)
            Column({ space: 4 }) {
              Text('水温 (℃)').fontSize(11).fontColor($r('app.color.text_secondary'))
              TextInput({ text: this.tempText })
                .type(InputType.Number)
                .fontSize(14)
                .height(40)
                .backgroundColor($r('app.color.surface_alt'))
                .borderRadius(8)
                .onChange((value: string) => {
                  this.tempText = value;
                  this.temp = toInt(value, this.temp);
                })
            }
            .layoutWeight(1)
          }
          .width('100%')

          Row() {
            Text('粉水比 ' + this.ratioText())
              .fontSize(13)
              .fontColor($r('app.color.brand_primary'))
              .layoutWeight(1)
            Text('研磨度：' + this.grind)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)

        // 注水方案
        Column({ space: 10 }) {
          Row() {
            Text('注水方案')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.brand_primary'))
              .layoutWeight(1)
            Text(this.showEditor ? '完成' : '自定义')
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .onClick(() => {
                this.showEditor = !this.showEditor;
              })
          }
          .width('100%')

          if (this.showEditor) {
            BrewStepEditor({ steps: $steps })
          } else {
            ForEach(this.steps, (item: BrewStepPlan, index: number) => {
              Row() {
                Text('' + (index + 1))
                  .fontSize(12)
                  .fontColor($r('app.color.text_on_dark'))
                  .width(22)
                  .height(22)
                  .textAlign(TextAlign.Center)
                  .borderRadius(11)
                  .backgroundColor($r('app.color.brand_primary'))
                Text(item.label)
                  .fontSize(13)
                  .fontColor($r('app.color.text_primary'))
                  .margin({ left: 10 })
                  .layoutWeight(1)
                Text(item.waterAmount > 0 ? (item.waterAmount + 'g') : '—')
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .width(56)
                  .textAlign(TextAlign.End)
                Text(mmss(item.durationSec))
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .width(56)
                  .textAlign(TextAlign.End)
              }
              .width('100%')
              .padding({ top: 6, bottom: 6 })
            }, (item: BrewStepPlan, index: number) => 'preview_' + index + '_' + item.label + '_' + item.waterAmount + '_' + item.durationSec)

            Row() {
              Text('总注水 ' + totalWaterOf(this.steps) + 'g')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .layoutWeight(1)
              Text('总时长 ' + mmss(totalDurationOf(this.steps)))
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
            }
            .width('100%')
          }
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)

        Button('开始冲煮计时')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.brand_deep'))
          .backgroundColor($r('app.color.accent'))
          .width('100%')
          .height(52)
          .borderRadius(26)
          .onClick(() => {
            this.startBrew();
          })

        Blank().height(12)
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .backgroundColor($r('app.color.bg_page'))
  }
}
