import { Database } from '../model/Database';
import { Prefs, PREF_KEYS } from '../service/Prefs';
import { METHOD_OPTIONS } from '../service/BrewTemplates';
import { toInt } from '../utils/Format';

const PRIVACY_LINES: string[] = [
  'HarmonyBrew 是一款离线手冲咖啡冲煮助手。',
  '1. 豆子档案、冲煮记录、注水步骤与风味评分仅保存在本机关系型数据库（RDB）中，Preferences 仅保存你的默认参数偏好。',
  '2. 应用仅申请 ohos.permission.VIBRATE（震动）权限，用于多段计时到点提醒。',
  '3. 应用完全离线运行，不发起网络请求，不包含广告或第三方统计，不收集任何个人信息。',
  '4. 你可以在应用内随时删除豆子与冲煮记录，相关注水步骤会一并清除；卸载应用将删除全部本地数据。'
];

@Component
export struct SettingsPage {
  private db: Database = Database.getInstance();
  private prefs: Prefs = Prefs.getInstance();

  @State vibration: boolean = true;
  @State methodIndex: number = 0;
  @State doseText: string = '0';
  @State ratioText: string = '0';
  @State tempText: string = '0';
  @State beanCount: number = 0;
  @State sessionCount: number = 0;
  @State showPrivacy: boolean = false;
  @State showAbout: boolean = false;
  @StorageProp('brewRefreshTick') @Watch('onRefresh') refreshTick: number = 0;

  aboutToAppear(): void {
    this.loadPrefs();
    this.loadCounts();
  }

  onRefresh(): void {
    this.loadCounts();
  }

  private async loadPrefs(): Promise<void> {
    try {
      this.vibration = await this.prefs.getBool(PREF_KEYS.VIBRATION, true);
      const method: string = await this.prefs.getString(PREF_KEYS.DEFAULT_METHOD, 'V60');
      const idx: number = METHOD_OPTIONS.indexOf(method);
      this.methodIndex = idx >= 0 ? idx : 0;
      const dose: number = await this.prefs.getNumber(PREF_KEYS.DEFAULT_DOSE, 0);
      const ratio: number = await this.prefs.getNumber(PREF_KEYS.DEFAULT_RATIO, 0);
      const temp: number = await this.prefs.getNumber(PREF_KEYS.DEFAULT_TEMP, 0);
      this.doseText = '' + dose;
      this.ratioText = '' + ratio;
      this.tempText = '' + temp;
    } catch (err) {
      console.error('load prefs failed');
    }
  }

  private async loadCounts(): Promise<void> {
    try {
      this.beanCount = await this.db.getBeanCount();
      this.sessionCount = await this.db.getSessionCount();
    } catch (err) {
      this.beanCount = 0;
      this.sessionCount = 0;
    }
  }

  private methodOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    METHOD_OPTIONS.forEach((item: string) => {
      options.push({ value: item });
    });
    return options;
  }

  private saveVibration(value: boolean): void {
    this.vibration = value;
    this.prefs.setBool(PREF_KEYS.VIBRATION, value);
  }

  private saveMethod(index: number): void {
    this.methodIndex = index;
    this.prefs.setString(PREF_KEYS.DEFAULT_METHOD, METHOD_OPTIONS[index]);
  }

  private saveDose(value: string): void {
    this.doseText = value;
    this.prefs.setNumber(PREF_KEYS.DEFAULT_DOSE, Math.max(0, toInt(value, 0)));
  }

  private saveRatio(value: string): void {
    this.ratioText = value;
    this.prefs.setNumber(PREF_KEYS.DEFAULT_RATIO, Math.max(0, toInt(value, 0)));
  }

  private saveTemp(value: string): void {
    this.tempText = value;
    this.prefs.setNumber(PREF_KEYS.DEFAULT_TEMP, Math.max(0, toInt(value, 0)));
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
          Text('设置')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('偏好参数 · 数据概览 · 隐私声明')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        // 冲煮偏好
        Column({ space: 14 }) {
          this.sectionTitle('冲煮偏好')

          Row() {
            Column({ space: 2 }) {
              Text('计时段震动提醒')
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
              Text('多段注水到点、冲煮完成时震动')
                .fontSize(11)
                .fontColor($r('app.color.text_secondary'))
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.vibration })
              .selectedColor($r('app.color.accent'))
              .onChange((isOn: boolean) => {
                this.saveVibration(isOn);
              })
          }
          .width('100%')

          Divider().color($r('app.color.divider')).strokeWidth(1)

          Column({ space: 6 }) {
            Text('默认器具模板')
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .width('100%')
            Select(this.methodOptions())
              .selected(this.methodIndex)
              .value(METHOD_OPTIONS[this.methodIndex])
              .font({ size: 14 })
              .fontColor($r('app.color.text_primary'))
              .backgroundColor($r('app.color.surface_alt'))
              .width('100%')
              .onSelect((index: number) => {
                this.saveMethod(index);
              })
          }
          .width('100%')

          Row({ space: 10 }) {
            Column({ space: 4 }) {
              Text('默认粉量 (g)').fontSize(11).fontColor($r('app.color.text_secondary'))
              TextInput({ text: this.doseText })
                .type(InputType.Number)
                .fontSize(14)
                .height(40)
                .backgroundColor($r('app.color.surface_alt'))
                .borderRadius(8)
                .onChange((value: string) => {
                  this.saveDose(value);
                })
            }
            .layoutWeight(1)
            Column({ space: 4 }) {
              Text('默认粉水比 1:x').fontSize(11).fontColor($r('app.color.text_secondary'))
              TextInput({ text: this.ratioText })
                .type(InputType.Number)
                .fontSize(14)
                .height(40)
                .backgroundColor($r('app.color.surface_alt'))
                .borderRadius(8)
                .onChange((value: string) => {
                  this.saveRatio(value);
                })
            }
            .layoutWeight(1)
            Column({ space: 4 }) {
              Text('默认水温 (℃)').fontSize(11).fontColor($r('app.color.text_secondary'))
              TextInput({ text: this.tempText })
                .type(InputType.Number)
                .fontSize(14)
                .height(40)
                .backgroundColor($r('app.color.surface_alt'))
                .borderRadius(8)
                .onChange((value: string) => {
                  this.saveTemp(value);
                })
            }
            .layoutWeight(1)
          }
          .width('100%')

          Text('提示：粉量 / 比例 / 水温填 0 表示跟随所选器具模板的推荐值。')
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)

        // 数据概览
        Column({ space: 12 }) {
          this.sectionTitle('数据概览')
          Row({ space: 10 }) {
            Column({ space: 2 }) {
              Text('' + this.beanCount)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.brand_primary'))
              Text('咖啡豆')
                .fontSize(11)
                .fontColor($r('app.color.text_secondary'))
            }
            .layoutWeight(1)
            .padding(10)
            .backgroundColor($r('app.color.surface_alt'))
            .borderRadius(12)
            Column({ space: 2 }) {
              Text('' + this.sessionCount)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.brand_primary'))
              Text('冲煮记录')
                .fontSize(11)
                .fontColor($r('app.color.text_secondary'))
            }
            .layoutWeight(1)
            .padding(10)
            .backgroundColor($r('app.color.surface_alt'))
            .borderRadius(12)
          }
          .width('100%')
          Text('所有数据均存储在本机，卸载应用后将全部清除。')
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)

        // 隐私与关于
        Column({ space: 12 }) {
          this.sectionTitle('隐私与关于')

          Row() {
            Text('隐私声明')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)
            Text(this.showPrivacy ? '收起' : '查看')
              .fontSize(13)
              .fontColor($r('app.color.brand_primary'))
          }
          .width('100%')
          .onClick(() => {
            this.showPrivacy = !this.showPrivacy;
          })

          if (this.showPrivacy) {
            Column({ space: 8 }) {
              ForEach(PRIVACY_LINES, (line: string, index: number) => {
                Text(line)
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                  .lineHeight(19)
                  .width('100%')
              }, (line: string, index: number) => 'priv_' + index)
            }
            .width('100%')
            .padding(12)
            .backgroundColor($r('app.color.surface_alt'))
            .borderRadius(10)
          }

          Divider().color($r('app.color.divider')).strokeWidth(1)

          Row() {
            Text('关于 HarmonyBrew')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)
            Text(this.showAbout ? '收起' : '查看')
              .fontSize(13)
              .fontColor($r('app.color.brand_primary'))
          }
          .width('100%')
          .onClick(() => {
            this.showAbout = !this.showAbout;
          })

          if (this.showAbout) {
            Column({ space: 6 }) {
              Text('HarmonyBrew · 手冲咖啡冲煮助手')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Text('版本 1.0.0')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
              Text('豆子库、冲煮向导、多段注水计时、风味轮评分与统计趋势，帮助你沉淀每一支豆子的最佳冲煮参数。')
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .lineHeight(19)
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(12)
            .backgroundColor($r('app.color.surface_alt'))
            .borderRadius(10)
          }
        }
        .width('100%')
        .padding(14)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)

        Blank().height(16)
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
