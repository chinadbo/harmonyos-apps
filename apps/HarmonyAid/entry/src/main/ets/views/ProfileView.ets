import promptAction from '@ohos.promptAction';
import pasteboard from '@ohos.pasteboard';
import util from '@ohos.util';
import common from '@ohos.app.ability.common';
import { Contact } from '../model/Contact';
import { KitItem } from '../model/KitItem';
import { DrillLog } from '../model/DrillLog';
import { CPR_TARGET_LABELS } from '../model/Enums';
import { ContactDao } from '../db/ContactDao';
import { KitDao } from '../db/KitDao';
import { DrillDao } from '../db/DrillDao';
import { DbHelper } from '../db/DbHelper';
import { Settings } from '../service/Settings';
import { formatDuration } from '../util/DateUtil';
import { phoneValid } from '../util/TextUtil';

interface PrivacySection {
  title: string;
  content: string;
}

interface PrivacyDoc {
  title: string;
  version: string;
  updatedAt: string;
  summary: string;
  sections: PrivacySection[];
  disclaimer: string;
}

const DEFAULT_PRIVACY: string =
  'HarmonyAid 隐私声明\n\n' +
  '本应用所有数据（家庭急救卡、紧急联系人、急救箱物品、CPR 演练记录、场景收藏）仅保存在设备本地沙箱内，' +
  '不联网、不上传、不留存于任何服务器，不集成任何第三方 SDK，卸载应用即全部清除。\n\n' +
  '本应用仅申请振动权限用于 CPR 节拍提示，不申请网络、位置、通讯录、相册、存储等权限。\n\n' +
  '免责声明：本应用仅提供通用急救知识参考，不能替代专业医疗救治。';

@Component
export struct ProfileView {
  @Link @Watch('onRefresh') refreshTick: number;
  @Link tabIndex: number;

  @State cardName: string = '';
  @State cardBlood: string = '';
  @State cardAllergy: string = '';
  @State cardChronic: string = '';
  @State cardMed: string = '';
  @State cardNote: string = '';
  @State contacts: Contact[] = [];
  @State showAddContact: boolean = false;
  @State cName: string = '';
  @State cRelation: string = '';
  @State cPhone: string = '';
  @State bpmDefault: number = 110;
  @State vibrateOn: boolean = true;
  @State depthTipOn: boolean = true;
  @State showPrivacy: boolean = false;
  @State privacyText: string = '';
  @State privacyJson: string = '';

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      this.cardName = Settings.getString('card_name', '');
      this.cardBlood = Settings.getString('card_blood', '');
      this.cardAllergy = Settings.getString('card_allergy', '');
      this.cardChronic = Settings.getString('card_chronic', '');
      this.cardMed = Settings.getString('card_med', '');
      this.cardNote = Settings.getString('card_note', '');
      this.bpmDefault = Settings.getNumber('default_bpm', 110);
      this.vibrateOn = Settings.getBoolean('vibrate_on', true);
      this.depthTipOn = Settings.getBoolean('depth_tip', true);
      const dao: ContactDao = new ContactDao();
      this.contacts = await dao.queryAll();
    } catch (err) {
      console.error('[ProfileView] load: ' + JSON.stringify(err));
      promptAction.showToast({ message: '加载数据失败' });
    }
    await this.loadPrivacy();
  }

  private async loadPrivacy(): Promise<void> {
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      const raw: Uint8Array = await context.resourceManager.getRawFileContent('privacy_statement.json');
      const decoder: util.TextDecoder = util.TextDecoder.create('utf-8');
      const json: string = decoder.decodeToString(raw);
      this.privacyJson = json;
      const doc: PrivacyDoc = JSON.parse(json) as PrivacyDoc;
      const lines: string[] = [];
      lines.push(doc.title);
      lines.push(doc.summary);
      for (let i: number = 0; i < doc.sections.length; i++) {
        const sec: PrivacySection = doc.sections[i];
        lines.push(sec.title + '\n' + sec.content);
      }
      lines.push(doc.disclaimer);
      this.privacyText = lines.join('\n\n');
    } catch (err) {
      console.error('[ProfileView] loadPrivacy: ' + JSON.stringify(err));
      this.privacyText = DEFAULT_PRIVACY;
    }
  }

  async saveCard(): Promise<void> {
    try {
      await Settings.setString('card_name', this.cardName);
      await Settings.setString('card_blood', this.cardBlood);
      await Settings.setString('card_allergy', this.cardAllergy);
      await Settings.setString('card_chronic', this.cardChronic);
      await Settings.setString('card_med', this.cardMed);
      await Settings.setString('card_note', this.cardNote);
      promptAction.showToast({ message: '急救卡已保存' });
    } catch (err) {
      console.error('[ProfileView] saveCard: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存失败' });
    }
  }

  private openAddContact(): void {
    this.cName = '';
    this.cRelation = '';
    this.cPhone = '';
    this.showAddContact = true;
  }

  private closeAddContact(): void {
    this.showAddContact = false;
  }

  async saveContact(): Promise<void> {
    try {
      const name: string = this.cName.trim();
      if (name === '') {
        promptAction.showToast({ message: '请填写联系人姓名' });
        return;
      }
      const phone: string = this.cPhone.trim();
      if (!phoneValid(phone)) {
        promptAction.showToast({ message: '请输入正确的电话号码' });
        return;
      }
      const dao: ContactDao = new ContactDao();
      const primaryFlag: number = this.contacts.length === 0 ? 1 : 0;
      const contact: Contact = new Contact(0, name, this.cRelation.trim(), phone, primaryFlag);
      await dao.insertContact(contact);
      promptAction.showToast({ message: '已添加联系人' });
      this.closeAddContact();
      await this.load();
    } catch (err) {
      console.error('[ProfileView] saveContact: ' + JSON.stringify(err));
      promptAction.showToast({ message: '添加失败' });
    }
  }

  async setPrimary(id: number): Promise<void> {
    try {
      const dao: ContactDao = new ContactDao();
      await dao.setPrimary(id);
      promptAction.showToast({ message: '已设为主联系人' });
      await this.load();
    } catch (err) {
      console.error('[ProfileView] setPrimary: ' + JSON.stringify(err));
      promptAction.showToast({ message: '设置失败' });
    }
  }

  confirmDeleteContact(c: Contact): void {
    AlertDialog.show({
      title: '删除联系人',
      message: '确定删除「' + c.name + '」吗？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.deleteContact(c.id);
        }
      }
    });
  }

  async deleteContact(id: number): Promise<void> {
    try {
      const dao: ContactDao = new ContactDao();
      await dao.deleteContact(id);
      promptAction.showToast({ message: '已删除联系人' });
      await this.load();
    } catch (err) {
      console.error('[ProfileView] deleteContact: ' + JSON.stringify(err));
      promptAction.showToast({ message: '删除失败' });
    }
  }

  private async changeBpmDefault(delta: number): Promise<void> {
    const next: number = this.bpmDefault + delta;
    if (next < 100 || next > 120) {
      return;
    }
    try {
      this.bpmDefault = next;
      await Settings.setNumber('default_bpm', next);
    } catch (err) {
      console.error('[ProfileView] changeBpmDefault: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存失败' });
    }
  }

  private async saveVibrate(v: boolean): Promise<void> {
    try {
      this.vibrateOn = v;
      await Settings.setBoolean('vibrate_on', v);
    } catch (err) {
      console.error('[ProfileView] saveVibrate: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存失败' });
    }
  }

  private async saveDepthTip(v: boolean): Promise<void> {
    try {
      this.depthTipOn = v;
      await Settings.setBoolean('depth_tip', v);
    } catch (err) {
      console.error('[ProfileView] saveDepthTip: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存失败' });
    }
  }

  private targetLabel(target: number): string {
    if (target >= 0 && target < CPR_TARGET_LABELS.length) {
      return CPR_TARGET_LABELS[target];
    }
    return '成人';
  }

  async exportData(): Promise<void> {
    try {
      const kitDao: KitDao = new KitDao();
      const drillDao: DrillDao = new DrillDao();
      const contactDao: ContactDao = new ContactDao();
      const kitItems: KitItem[] = await kitDao.queryAll();
      const logs: DrillLog[] = await drillDao.queryAll();
      const contactList: Contact[] = await contactDao.queryAll();

      const lines: string[] = [];
      lines.push('# HarmonyAid 数据导出');
      lines.push('');
      lines.push('## 急救箱');
      lines.push('| 名称 | 数量 | 单位 | 有效期 | 存放位置 | 已补齐 |');
      lines.push('| --- | --- | --- | --- | --- | --- |');
      for (let i: number = 0; i < kitItems.length; i++) {
        const it: KitItem = kitItems[i];
        const exp: string = it.expireDate !== '' ? it.expireDate : '-';
        const loc: string = it.location !== '' ? it.location : '-';
        lines.push('| ' + it.name + ' | ' + it.quantity + ' | ' + it.unit + ' | ' + exp + ' | ' +
          loc + ' | ' + (it.checked === 1 ? '是' : '否') + ' |');
      }
      lines.push('');
      lines.push('## 演练记录');
      lines.push('| 日期 | 时间 | 对象 | 时长 | 按压数 | 循环 | BPM |');
      lines.push('| --- | --- | --- | --- | --- | --- | --- |');
      for (let i: number = 0; i < logs.length; i++) {
        const log: DrillLog = logs[i];
        lines.push('| ' + log.date + ' | ' + log.time + ' | ' + this.targetLabel(log.target) + ' | ' +
          formatDuration(log.durationSec) + ' | ' + log.pressCount + ' | ' + log.cycles + ' | ' +
          log.bpm + ' |');
      }
      lines.push('');
      lines.push('## 紧急联系人');
      lines.push('| 姓名 | 关系 | 电话 | 主联系人 |');
      lines.push('| --- | --- | --- | --- |');
      for (let i: number = 0; i < contactList.length; i++) {
        const c: Contact = contactList[i];
        lines.push('| ' + c.name + ' | ' + c.relation + ' | ' + c.phone + ' | ' +
          (c.primaryFlag === 1 ? '是' : '否') + ' |');
      }

      const md: string = lines.join('\n');
      const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, md);
      await pasteboard.getSystemPasteboard().setData(data);
      promptAction.showToast({ message: '已复制到剪贴板' });
    } catch (err) {
      console.error('[ProfileView] exportData: ' + JSON.stringify(err));
      promptAction.showToast({ message: '导出失败' });
    }
  }

  confirmClearData(): void {
    AlertDialog.show({
      title: '清空数据',
      message: '将删除全部收藏、急救箱物品、演练记录与紧急联系人，操作不可恢复，是否继续？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确认清空',
        action: () => {
          this.clearAllData();
        }
      }
    });
  }

  async clearAllData(): Promise<void> {
    try {
      await DbHelper.getInstance().clearAll();
      promptAction.showToast({ message: '已清空数据' });
      this.refreshTick++;
      await this.load();
    } catch (err) {
      console.error('[ProfileView] clearAllData: ' + JSON.stringify(err));
      promptAction.showToast({ message: '清空失败' });
    }
  }

  @Builder
  contactForm() {
    Column({ space: 10 }) {
      Text('添加紧急联系人')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1B1F24')
        .width('100%')

      TextInput({ placeholder: '姓名', text: this.cName })
        .height(42)
        .fontSize(14)
        .backgroundColor('#F5F6F8')
        .borderRadius(8)
        .onChange((value: string) => {
          this.cName = value;
        })

      TextInput({ placeholder: '关系，如 配偶 / 父母 / 邻居', text: this.cRelation })
        .height(42)
        .fontSize(14)
        .backgroundColor('#F5F6F8')
        .borderRadius(8)
        .onChange((value: string) => {
          this.cRelation = value;
        })

      TextInput({ placeholder: '电话号码', text: this.cPhone })
        .height(42)
        .fontSize(14)
        .backgroundColor('#F5F6F8')
        .borderRadius(8)
        .onChange((value: string) => {
          this.cPhone = value;
        })

      Row({ space: 10 }) {
        Button('取消')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#7A828C')
          .backgroundColor('#ECEFF3')
          .borderRadius(21)
          .onClick(() => {
            this.closeAddContact();
          })
        Button('保存')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#3B6FB6')
          .borderRadius(21)
          .onClick(() => {
            this.saveContact();
          })
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .width('90%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .alignItems(HorizontalAlign.Start)
    .onClick((event: ClickEvent) => {
      event.stopPropagation();
    })
  }

  @Builder
  privacyDialog() {
    Column({ space: 12 }) {
      Text('隐私声明')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1B1F24')
        .width('100%')

      Scroll() {
        Text(this.privacyText)
          .fontSize(13)
          .fontColor('#1B1F24')
          .lineHeight(20)
          .width('100%')
      }
      .width('100%')
      .constraintSize({ maxHeight: 360 })
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

      Button('关闭')
        .width('100%')
        .height(42)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .backgroundColor('#3B6FB6')
        .borderRadius(21)
        .onClick(() => {
          this.showPrivacy = false;
        })
    }
    .width('90%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .alignItems(HorizontalAlign.Start)
    .onClick((event: ClickEvent) => {
      event.stopPropagation();
    })
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 12 }) {
          Row() {
            Text('我的')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .layoutWeight(1)
            Text('👤')
              .fontSize(26)
          }
          .width('100%')
          .margin({ top: 16 })
          .alignItems(VerticalAlign.Center)

          Text('家庭急救卡')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')

          Column({ space: 8 }) {
            TextInput({ placeholder: '姓名', text: this.cardName })
              .height(42)
              .fontSize(14)
              .backgroundColor('#F5F6F8')
              .borderRadius(8)
              .onChange((value: string) => {
                this.cardName = value;
              })
            TextInput({ placeholder: '血型，如 A / O / AB / 不详', text: this.cardBlood })
              .height(42)
              .fontSize(14)
              .backgroundColor('#F5F6F8')
              .borderRadius(8)
              .onChange((value: string) => {
                this.cardBlood = value;
              })
            TextInput({ placeholder: '过敏史（药物/食物）', text: this.cardAllergy })
              .height(42)
              .fontSize(14)
              .backgroundColor('#F5F6F8')
              .borderRadius(8)
              .onChange((value: string) => {
                this.cardAllergy = value;
              })
            TextInput({ placeholder: '慢性病（如高血压/糖尿病）', text: this.cardChronic })
              .height(42)
              .fontSize(14)
              .backgroundColor('#F5F6F8')
              .borderRadius(8)
              .onChange((value: string) => {
                this.cardChronic = value;
              })
            TextInput({ placeholder: '长期用药', text: this.cardMed })
              .height(42)
              .fontSize(14)
              .backgroundColor('#F5F6F8')
              .borderRadius(8)
              .onChange((value: string) => {
                this.cardMed = value;
              })
            TextInput({ placeholder: '备注', text: this.cardNote })
              .height(42)
              .fontSize(14)
              .backgroundColor('#F5F6F8')
              .borderRadius(8)
              .onChange((value: string) => {
                this.cardNote = value;
              })
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)

          Button('保存急救卡')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor('#3B6FB6')
            .borderRadius(22)
            .onClick(() => {
              this.saveCard();
            })

          Text('紧急联系人')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
            .margin({ top: 4 })

          if (this.contacts.length === 0) {
            Text('还没有紧急联系人')
              .fontSize(13)
              .fontColor('#7A828C')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 10, bottom: 10 })
          } else {
            ForEach(this.contacts, (c: Contact) => {
              Row({ space: 8 }) {
                Column({ space: 4 }) {
                  Row({ space: 6 }) {
                    Text(c.name)
                      .fontSize(15)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#1B1F24')
                    if (c.primaryFlag === 1) {
                      Text('主')
                        .fontSize(11)
                        .fontColor('#FFFFFF')
                        .backgroundColor('#E5484D')
                        .padding({ top: 2, bottom: 2, left: 7, right: 7 })
                        .borderRadius(8)
                    }
                  }
                  .alignItems(VerticalAlign.Center)

                  Text(c.relation + ' · ' + c.phone)
                    .fontSize(12)
                    .fontColor('#7A828C')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                if (c.primaryFlag !== 1) {
                  Text('设为主')
                    .fontSize(12)
                    .fontColor('#3B6FB6')
                    .padding({ top: 4, bottom: 4, left: 6, right: 6 })
                    .onClick(() => {
                      this.setPrimary(c.id);
                    })
                }
                Text('删除')
                  .fontSize(12)
                  .fontColor('#E5484D')
                  .padding({ top: 4, bottom: 4, left: 6, right: 6 })
                  .onClick(() => {
                    this.confirmDeleteContact(c);
                  })
              }
              .width('100%')
              .padding({ top: 12, bottom: 12, left: 14, right: 14 })
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .alignItems(VerticalAlign.Center)
            }, (c: Contact) => 'contact-' + c.id)
          }

          Button('+ 添加联系人')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontColor('#3B6FB6')
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .onClick(() => {
              this.openAddContact();
            })

          Text('偏好设置')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
            .margin({ top: 4 })

          Column({ space: 4 }) {
            Row({ space: 12 }) {
              Text('默认 BPM')
                .fontSize(14)
                .fontColor('#1B1F24')
                .layoutWeight(1)
              Text('-')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.bpmDefault <= 100 ? '#C5CBD2' : '#3B6FB6')
                .width(36)
                .height(36)
                .textAlign(TextAlign.Center)
                .onClick(() => {
                  this.changeBpmDefault(-5);
                })
              Text('' + this.bpmDefault)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1B1F24')
                .width(44)
                .textAlign(TextAlign.Center)
              Text('+')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.bpmDefault >= 120 ? '#C5CBD2' : '#3B6FB6')
                .width(36)
                .height(36)
                .textAlign(TextAlign.Center)
                .onClick(() => {
                  this.changeBpmDefault(5);
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            Row() {
              Text('按压节拍振动')
                .fontSize(14)
                .fontColor('#1B1F24')
                .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.vibrateOn })
                .selectedColor('#3B6FB6')
                .onChange((isOn: boolean) => {
                  this.saveVibrate(isOn);
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .padding({ top: 6, bottom: 6 })

            Row() {
              Text('按压深度提示')
                .fontSize(14)
                .fontColor('#1B1F24')
                .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.depthTipOn })
                .selectedColor('#3B6FB6')
                .onChange((isOn: boolean) => {
                  this.saveDepthTip(isOn);
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .padding({ top: 6, bottom: 6 })
          }
          .width('100%')
          .padding({ top: 8, bottom: 8, left: 14, right: 14 })
          .backgroundColor('#FFFFFF')
          .borderRadius(12)

          Button('导出数据')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontColor('#3B6FB6')
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .onClick(() => {
              this.exportData();
            })

          Button('隐私声明')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontColor('#3B6FB6')
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .onClick(() => {
              this.showPrivacy = true;
            })

          Button('清空数据')
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontColor('#E5484D')
            .backgroundColor('#FDECEC')
            .borderRadius(22)
            .onClick(() => {
              this.confirmClearData();
            })

          Text('本应用数据仅保存在本机，不联网、不上传')
            .fontSize(11)
            .fontColor('#9AA3AD')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 4, bottom: 8 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

      if (this.showAddContact) {
        Column() {
          this.contactForm()
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.45)')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.closeAddContact();
        })
      }

      if (this.showPrivacy) {
        Column() {
          this.privacyDialog()
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.45)')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.showPrivacy = false;
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
