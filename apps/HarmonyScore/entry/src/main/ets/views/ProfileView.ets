import promptAction from '@ohos.promptAction';
import pasteboard from '@ohos.pasteboard';
import util from '@ohos.util';
import common from '@ohos.app.ability.common';
import relationalStore from '@ohos.data.relationalStore';
import { Player } from '../model/Player';
import { GameSession } from '../model/GameSession';
import { ScoreTemplate } from '../model/Template';
import { TEMPLATES } from '../data/TemplateData';
import { STEP_OPTIONS, STATUS_LABELS } from '../model/Enums';
import { PlayerDao } from '../db/PlayerDao';
import { SessionDao } from '../db/SessionDao';
import { DbHelper } from '../db/DbHelper';
import { Settings } from '../service/Settings';
import { playerNameValid } from '../util/TextUtil';

interface PrivacySection {
  title: string;
  content: string;
}

interface PrivacyDoc {
  title: string;
  updatedAt: string;
  sections: PrivacySection[];
}

const DEFAULT_PRIVACY: string =
  'HarmonyScore 隐私声明\n\n' +
  '一、数据存储范围\n本应用仅在本机沙箱内保存您主动录入的玩家名、对局、回合与得分数据，存储介质为应用私有数据库 score.db 与本机 preferences 配置文件。\n\n' +
  '二、不联网、不上传\n本应用不申请网络权限，不连接任何服务器，不向任何第三方上传、共享或出售您的数据。\n\n' +
  '三、无第三方 SDK 与账号体系\n本应用未集成任何第三方 SDK，无需注册或登录账号。\n\n' +
  '四、卸载即清除\n全部数据随应用卸载自动清除，也可在「我的」页面使用「清空数据」随时删除。\n\n' +
  '五、使用声明\n本应用为记分工具，不提供任何游戏规则裁决或赌博功能。';

@Component
export struct ProfileView {
  @Link @Watch("onRefresh") refreshTick: number;
  @Link tabIndex: number;
  @State players: Player[] = [];
  @State newName: string = '';
  @State step: number = 1;
  @State vibrateOn: boolean = true;
  @State showRank: boolean = true;
  @State showPrivacyDialog: boolean = false;
  @State privacyText: string = '';

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private toast(msg: string): void {
    try {
      promptAction.showToast({ message: msg });
    } catch (e) {
      console.error('ProfileView showToast failed: ' + JSON.stringify(e));
    }
  }

  async load(): Promise<void> {
    try {
      const list: Player[] = await PlayerDao.queryAll();
      this.players = list;
      this.step = await Settings.getNumber('step', 1);
      this.vibrateOn = await Settings.getBoolean('vibrate_on', true);
      this.showRank = await Settings.getBoolean('show_rank', true);
    } catch (e) {
      console.error('ProfileView load failed: ' + JSON.stringify(e));
      this.toast('加载失败');
    }
  }

  private existingNames(): string[] {
    const res: string[] = [];
    for (let i: number = 0; i < this.players.length; i++) {
      res.push(this.players[i].name);
    }
    return res;
  }

  private async addPlayer(): Promise<void> {
    try {
      if (!playerNameValid(this.newName, this.existingNames())) {
        this.toast('名字需 2-12 字且不重名');
        return;
      }
      const id: number = await PlayerDao.insertPlayer(this.newName.trim());
      if (id > 0) {
        this.newName = '';
        await this.load();
      } else {
        this.toast('添加失败');
      }
    } catch (e) {
      console.error('ProfileView addPlayer failed: ' + JSON.stringify(e));
      this.toast('添加失败');
    }
  }

  private delPlayer(name: string): void {
    AlertDialog.show({
      title: '删除玩家',
      message: '确定删除玩家「' + name + '」吗？历史对局记录仍会保留。',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.doDelPlayer(name);
        }
      }
    });
  }

  private async doDelPlayer(name: string): Promise<void> {
    try {
      await PlayerDao.deleteByName(name);
      this.toast('已删除');
      await this.load();
    } catch (e) {
      console.error('ProfileView doDelPlayer failed: ' + JSON.stringify(e));
      this.toast('删除失败');
    }
  }

  private tplName(id: string): string {
    for (let i: number = 0; i < TEMPLATES.length; i++) {
      const tpl: ScoreTemplate = TEMPLATES[i];
      if (tpl.id === id) {
        return tpl.name;
      }
    }
    return id;
  }

  private async exportData(): Promise<void> {
    try {
      const recent: GameSession[] = await SessionDao.queryRecent(20);
      let md: string = '# HarmonyScore 数据导出\n\n## 玩家\n';
      if (this.players.length === 0) {
        md += '- 暂无玩家\n';
      }
      for (let i: number = 0; i < this.players.length; i++) {
        md += '- ' + this.players[i].name + '\n';
      }
      md += '\n## 最近对局\n| 对局 | 模板 | 回合 | 状态 |\n|---|---|---|---|\n';
      for (let i: number = 0; i < recent.length; i++) {
        const s: GameSession = recent[i];
        const st: string = s.status >= 0 && s.status < STATUS_LABELS.length ?
          STATUS_LABELS[s.status] : String(s.status);
        md += '| ' + s.name + ' | ' + this.tplName(s.templateId) + ' | ' +
          s.roundsDone + ' | ' + st + ' |\n';
      }
      await pasteboard.getSystemPasteboard().setData(
        pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, md));
      this.toast('已复制到剪贴板');
    } catch (e) {
      console.error('ProfileView exportData failed: ' + JSON.stringify(e));
      this.toast('导出失败');
    }
  }

  private async loadPrivacy(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      const bytes: Uint8Array = await ctx.resourceManager.getRawFileContent('privacy_statement.json');
      const decoder: util.TextDecoder = util.TextDecoder.create('utf-8', { ignoreBOM: true });
      const raw: string = decoder.decodeWithStream(bytes);
      const doc: PrivacyDoc = JSON.parse(raw) as PrivacyDoc;
      let text: string = doc.title + '\n更新日期：' + doc.updatedAt + '\n\n';
      const sections: PrivacySection[] = doc.sections === undefined ? [] : doc.sections;
      for (let i: number = 0; i < sections.length; i++) {
        const sec: PrivacySection = sections[i];
        text += sec.title + '\n' + sec.content;
        if (i < sections.length - 1) {
          text += '\n\n';
        }
      }
      this.privacyText = sections.length === 0 ? DEFAULT_PRIVACY : text;
    } catch (e) {
      console.error('ProfileView loadPrivacy failed: ' + JSON.stringify(e));
      this.privacyText = DEFAULT_PRIVACY;
    }
  }

  private async openPrivacy(): Promise<void> {
    await this.loadPrivacy();
    this.showPrivacyDialog = true;
  }

  private clearAll(): void {
    AlertDialog.show({
      title: '清空数据',
      message: '将删除本机全部玩家、对局、回合与得分记录，且不可恢复。确定继续吗？',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '清空',
        fontColor: '#E5484D',
        action: () => {
          this.doClear();
        }
      }
    });
  }

  private async doClear(): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      await store.executeSql('DELETE FROM score_entry');
      await store.executeSql('DELETE FROM round_log');
      await store.executeSql('DELETE FROM session_player');
      await store.executeSql('DELETE FROM game_session');
      await store.executeSql('DELETE FROM player');
      this.toast('已清空');
      this.refreshTick++;
      await this.load();
    } catch (e) {
      console.error('ProfileView doClear failed: ' + JSON.stringify(e));
      this.toast('清空失败');
    }
  }

  private async saveStep(v: number): Promise<void> {
    try {
      await Settings.setNumber('step', v);
    } catch (e) {
      console.error('ProfileView saveStep failed: ' + JSON.stringify(e));
      this.toast('保存失败');
    }
  }

  private async saveVibrate(v: boolean): Promise<void> {
    try {
      await Settings.setBoolean('vibrate_on', v);
    } catch (e) {
      console.error('ProfileView saveVibrate failed: ' + JSON.stringify(e));
      this.toast('保存失败');
    }
  }

  private async saveShowRank(v: boolean): Promise<void> {
    try {
      await Settings.setBoolean('show_rank', v);
    } catch (e) {
      console.error('ProfileView saveShowRank failed: ' + JSON.stringify(e));
      this.toast('保存失败');
    }
  }

  @Builder
  privacyOverlay() {
    Column() {
      Scroll() {
        Column({ space: 12 }) {
          Text('隐私声明')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
          Text(this.privacyText)
            .fontSize(13)
            .fontColor('#1B1F24')
            .lineHeight(21)
            .width('100%')
          Button('关闭')
            .width('100%')
            .height(42)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor('#3B6FB6')
            .onClick(() => {
              this.showPrivacyDialog = false;
            })
        }
        .width('100%')
        .padding(16)
        .alignItems(HorizontalAlign.Start)
      }
      .width('88%')
      .constraintSize({ maxHeight: '70%' })
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Stack() {
      Scroll() {
        Column() {
          Text('我的')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')

          Column({ space: 8 }) {
            Text('玩家管理')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .width('100%')

            if (this.players.length > 0) {
              ForEach(this.players, (p: Player) => {
                Row() {
                  Text(p.name)
                    .fontSize(15)
                    .fontColor('#1B1F24')
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Button('删除')
                    .fontSize(12)
                    .height(28)
                    .fontColor('#E5484D')
                    .backgroundColor('#ECEFF3')
                    .onClick(() => {
                      this.delPlayer(p.name);
                    })
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
              }, (p: Player) => String(p.id))
            } else {
              Text('还没有玩家')
                .fontSize(12)
                .fontColor('#9AA3AD')
                .width('100%')
            }

            Row({ space: 8 }) {
              TextInput({ placeholder: '玩家名', text: this.newName })
                .layoutWeight(1)
                .height(40)
                .fontSize(14)
                .backgroundColor('#F5F6F8')
                .borderRadius(8)
                .onChange((v: string) => {
                  this.newName = v;
                })
              Button('添加')
                .height(40)
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor('#3B6FB6')
                .onClick(() => {
                  this.addPlayer();
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ top: 12 })
          .alignItems(HorizontalAlign.Start)

          Column({ space: 12 }) {
            Text('偏好设置')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .width('100%')

            Row() {
              Text('默认步长')
                .fontSize(14)
                .fontColor('#1B1F24')
                .layoutWeight(1)
              Row({ space: 8 }) {
                ForEach(STEP_OPTIONS, (v: number) => {
                  Text(String(v))
                    .fontSize(13)
                    .fontColor(this.step === v ? '#FFFFFF' : '#7A828C')
                    .backgroundColor(this.step === v ? '#3B6FB6' : '#ECEFF3')
                    .borderRadius(15)
                    .padding({ top: 6, bottom: 6, left: 14, right: 14 })
                    .onClick(() => {
                      this.step = v;
                      this.saveStep(v);
                    })
                }, (v: number) => 'step_' + v)
              }
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            Row() {
              Text('记分振动')
                .fontSize(14)
                .fontColor('#1B1F24')
                .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.vibrateOn })
                .selectedColor('#3B6FB6')
                .onChange((v: boolean) => {
                  this.vibrateOn = v;
                  this.saveVibrate(v);
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            Row() {
              Text('显示排名徽章')
                .fontSize(14)
                .fontColor('#1B1F24')
                .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.showRank })
                .selectedColor('#3B6FB6')
                .onChange((v: boolean) => {
                  this.showRank = v;
                  this.saveShowRank(v);
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ top: 12 })
          .alignItems(HorizontalAlign.Start)

          Button('导出数据')
            .width('100%')
            .height(44)
            .fontSize(15)
            .fontColor('#3B6FB6')
            .backgroundColor('#FFFFFF')
            .margin({ top: 12 })
            .onClick(() => {
              this.exportData();
            })
          Button('隐私声明')
            .width('100%')
            .height(44)
            .fontSize(15)
            .fontColor('#3B6FB6')
            .backgroundColor('#FFFFFF')
            .margin({ top: 10 })
            .onClick(() => {
              this.openPrivacy();
            })
          Button('清空数据')
            .width('100%')
            .height(44)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .backgroundColor('#E5484D')
            .margin({ top: 10 })
            .onClick(() => {
              this.clearAll();
            })

          Row().height(16)
        }
        .width('100%')
        .padding(16)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      if (this.showPrivacyDialog) {
        this.privacyOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
