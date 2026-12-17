import promptAction from '@ohos.promptAction';
import util from '@ohos.util';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';
import { Settings } from '../service/Settings';
import { DbHelper } from '../db/DbHelper';
import { PropertyDao } from '../db/PropertyDao';
import { RoomDao } from '../db/RoomDao';
import { LeaseDao } from '../db/LeaseDao';
import { BillDao } from '../db/BillDao';
import { MeterDao } from '../db/MeterDao';
import { RepairDao } from '../db/RepairDao';
import { parseNum } from '../util/MoneyUtil';

const KEY_PRICE_WATER: string = 'priceWater';
const KEY_PRICE_ELEC: string = 'priceElec';
const KEY_PRICE_GAS: string = 'priceGas';

const DEFAULT_PRIVACY: string =
  '隐私声明\n\n' +
  '1. 本应用为完全本地化的个人租房管理工具，不收集、不上传任何个人数据。\n' +
  '2. 全部房源、房间、租约、账单、抄表记录、维修工单及设置数据仅存储于当前设备本地沙箱内。\n' +
  '3. 未集成任何第三方 SDK、统计、广告或推送服务。\n' +
  '4. 不申请任何特殊权限，无相册、位置、网络、通讯录等权限采集行为。\n' +
  '5. 卸载应用即清除设备本地沙箱内的全部数据，不保留任何副本。';

@Component
export struct ProfileView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State priceWater: string = '';
  @State priceElec: string = '';
  @State priceGas: string = '';
  @State countProperty: number = 0;
  @State countRoom: number = 0;
  @State countLease: number = 0;
  @State countBill: number = 0;
  @State countMeter: number = 0;
  @State countRepair: number = 0;
  @State showPrivacy: boolean = false;
  @State privacyText: string = '';

  onRefresh(): void {
    this.load();
  }

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.priceWater = '' + Settings.getPriceWater();
      this.priceElec = '' + Settings.getPriceElec();
      this.priceGas = '' + Settings.getPriceGas();
      this.countProperty = (await PropertyDao.queryAll()).length;
      this.countRoom = (await RoomDao.queryAll()).length;
      this.countLease = (await LeaseDao.queryAll()).length;
      this.countBill = (await BillDao.queryAll()).length;
      this.countMeter = (await MeterDao.queryAll()).length;
      this.countRepair = (await RepairDao.queryAll()).length;
    } catch (e) {
      const err = e as BusinessError;
      console.error('ProfileView.load failed. code=' + err.code + ', message=' + err.message);
      promptAction.showToast({ message: '数据加载失败' });
    }
  }

  private async savePrices(): Promise<void> {
    try {
      await Settings.setNumber(KEY_PRICE_WATER, parseNum(this.priceWater, Settings.getPriceWater()));
      await Settings.setNumber(KEY_PRICE_ELEC, parseNum(this.priceElec, Settings.getPriceElec()));
      await Settings.setNumber(KEY_PRICE_GAS, parseNum(this.priceGas, Settings.getPriceGas()));
      promptAction.showToast({ message: '单价已保存' });
    } catch (e) {
      const err = e as BusinessError;
      console.error('ProfileView.savePrices failed. code=' + err.code + ', message=' + err.message);
      promptAction.showToast({ message: '保存单价失败' });
    }
  }

  private async openPrivacy(): Promise<void> {
    let text = DEFAULT_PRIVACY;
    try {
      const ctx = getContext(this) as common.UIAbilityContext;
      const bytes = await ctx.resourceManager.getRawFileContent('privacy_statement.json');
      const decoder = util.TextDecoder.create('utf-8');
      text = decoder.decodeToString(bytes);
    } catch (e) {
      const err = e as BusinessError;
      console.error('ProfileView.openPrivacy failed. code=' + err.code + ', message=' + err.message);
      text = DEFAULT_PRIVACY;
    }
    this.privacyText = text;
    this.showPrivacy = true;
  }

  private requestClear(): void {
    AlertDialog.show({
      title: '清空数据',
      message: '此操作将删除全部房源、房间、租约、账单、抄表与工单，且不可恢复。确定继续吗？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '继续',
        action: () => {
          this.secondConfirmClear();
        }
      }
    });
  }

  private secondConfirmClear(): void {
    AlertDialog.show({
      title: '再次确认',
      message: '请再次确认：所有数据将被永久删除，无法找回！',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确认清空',
        action: () => {
          this.doClear();
        }
      }
    });
  }

  private async doClear(): Promise<void> {
    try {
      const store = DbHelper.getInstance().getStore();
      await store.executeSql('DELETE FROM bill');
      await store.executeSql('DELETE FROM meter');
      await store.executeSql('DELETE FROM repair');
      await store.executeSql('DELETE FROM lease');
      await store.executeSql('DELETE FROM room');
      await store.executeSql('DELETE FROM property');
      promptAction.showToast({ message: '数据已清空' });
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err = e as BusinessError;
      console.error('ProfileView.doClear failed. code=' + err.code + ', message=' + err.message);
      promptAction.showToast({ message: '清空数据失败' });
    }
  }

  @Builder
  statRow(label: string, value: number) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#7A828C')
        .layoutWeight(1)
      Text('' + value)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1B1F24')
    }
    .width('100%')
    .padding({ top: 7, bottom: 7 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  privacyOverlay() {
    Column() {
      Column({ space: 12 }) {
        Text('隐私声明')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')
        Scroll() {
          Text(this.privacyText)
            .fontSize(13)
            .fontColor('#1B1F24')
            .lineHeight(21)
            .width('100%')
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
        Button('知道了')
          .width('100%')
          .backgroundColor('#3B6FB6')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.showPrivacy = false;
          })
      }
      .width('90%')
      .height('70%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 10 }) {
          Text('我的')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')

          Column({ space: 10 }) {
            Text('能耗单价')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .width('100%')
            Row({ space: 8 }) {
              Text('水费')
                .fontSize(14)
                .fontColor('#1B1F24')
                .width(56)
              TextInput({ placeholder: '0', text: this.priceWater })
                .layoutWeight(1)
                .type(InputType.Number)
                .onChange((v: string) => {
                  this.priceWater = v;
                })
              Text('元')
                .fontSize(12)
                .fontColor('#7A828C')
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            Row({ space: 8 }) {
              Text('电费')
                .fontSize(14)
                .fontColor('#1B1F24')
                .width(56)
              TextInput({ placeholder: '0', text: this.priceElec })
                .layoutWeight(1)
                .type(InputType.Number)
                .onChange((v: string) => {
                  this.priceElec = v;
                })
              Text('元')
                .fontSize(12)
                .fontColor('#7A828C')
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            Row({ space: 8 }) {
              Text('燃气')
                .fontSize(14)
                .fontColor('#1B1F24')
                .width(56)
              TextInput({ placeholder: '0', text: this.priceGas })
                .layoutWeight(1)
                .type(InputType.Number)
                .onChange((v: string) => {
                  this.priceGas = v;
                })
              Text('元')
                .fontSize(12)
                .fontColor('#7A828C')
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            Button('保存单价')
              .fontSize(14)
              .width('100%')
              .backgroundColor('#3B6FB6')
              .fontColor('#FFFFFF')
              .onClick(() => {
                this.savePrices();
              })
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .alignItems(HorizontalAlign.Start)

          Column({ space: 2 }) {
            Text('数据统计')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .width('100%')
              .margin({ bottom: 4 })
            this.statRow('房源', this.countProperty)
            Row().width('100%').height(1).backgroundColor('#F0F2F5')
            this.statRow('房间', this.countRoom)
            Row().width('100%').height(1).backgroundColor('#F0F2F5')
            this.statRow('租约', this.countLease)
            Row().width('100%').height(1).backgroundColor('#F0F2F5')
            this.statRow('账单', this.countBill)
            Row().width('100%').height(1).backgroundColor('#F0F2F5')
            this.statRow('抄表记录', this.countMeter)
            Row().width('100%').height(1).backgroundColor('#F0F2F5')
            this.statRow('维修工单', this.countRepair)
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .alignItems(HorizontalAlign.Start)

          Column({ space: 4 }) {
            Row() {
              Text('隐私声明')
                .fontSize(15)
                .fontColor('#1B1F24')
                .layoutWeight(1)
              Text('›')
                .fontSize(18)
                .fontColor('#9AA3AD')
            }
            .width('100%')
            .padding({ top: 4, bottom: 4 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.openPrivacy();
            })
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)

          Button('清空所有数据')
            .fontSize(14)
            .width('100%')
            .backgroundColor('#FCE8E8')
            .fontColor('#E5484D')
            .onClick(() => {
              this.requestClear();
            })

          Text('HarmonyRent 租房管家 v1.0.0')
            .fontSize(12)
            .fontColor('#9AA3AD')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 4 })
        }
        .width('100%')
        .padding(14)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F6F8')
      .align(Alignment.Top)

      if (this.showPrivacy) {
        this.privacyOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }
}
