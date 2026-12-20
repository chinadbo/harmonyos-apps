import promptAction from '@ohos.promptAction';
import { GameSession } from '../model/GameSession';
import { SessionPlayer } from '../model/SessionPlayer';
import { ScoreTemplate } from '../model/Template';
import { TEMPLATES } from '../data/TemplateData';
import { MODE_LABELS, DIRECTION_LABELS, CATEGORY_COLORS } from '../model/Enums';
import { SessionDao } from '../db/SessionDao';
import { StatsDao } from '../db/StatsDao';
import { PlayerDao } from '../db/PlayerDao';
import { Settings } from '../service/Settings';
import { todayStr, weekdayCn } from '../util/DateUtil';
import { playerNameValid } from '../util/TextUtil';
import { StatCard } from '../components/StatCard';
import { EmptyState } from '../components/EmptyState';

const MAX_PLAYERS: number = 20;

@Component
export struct HallView {
  @Link @Watch("onRefresh") refreshTick: number;
  @Link tabIndex: number;
  @State sessions: GameSession[] = [];
  @State recent: GameSession[] = [];
  @State totalSessions: number = 0;
  @State runningCount: number = 0;
  @State pickTemplate: ScoreTemplate | null = null;
  @State playersSel: string[] = [];
  @State allPlayers: string[] = [];
  @State newName: string = '';
  @State pendingTplId: string = '';
  @State playerCounts: Record<string, number> = {};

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
      console.error('HallView showToast failed: ' + JSON.stringify(e));
    }
  }

  private findTemplate(id: string): ScoreTemplate | null {
    for (let i: number = 0; i < TEMPLATES.length; i++) {
      if (TEMPLATES[i].id === id) {
        return TEMPLATES[i];
      }
    }
    return null;
  }

  private emojiOf(templateId: string): string {
    const tpl: ScoreTemplate | null = this.findTemplate(templateId);
    return tpl === null ? '🎲' : tpl.emoji;
  }

  private tplNameOf(templateId: string): string {
    const tpl: ScoreTemplate | null = this.findTemplate(templateId);
    return tpl === null ? '自定义' : tpl.name;
  }

  private catColor(category: string): string {
    const c: string | undefined = CATEGORY_COLORS[category];
    return c === undefined ? '#7A828C' : c;
  }

  private playerCountOf(sessionId: number): number {
    const c: number | undefined = this.playerCounts[String(sessionId)];
    return c === undefined ? 0 : c;
  }

  private dateLine(): string {
    const today: string = todayStr();
    return today + ' ' + weekdayCn(today);
  }

  private gridHeight(): number {
    const rows: number = Math.ceil(TEMPLATES.length / 3);
    return rows * 92 + (rows - 1) * 8;
  }

  async load(): Promise<void> {
    try {
      const running: GameSession[] = await SessionDao.queryRunning();
      const recentList: GameSession[] = await SessionDao.queryRecent(5);
      const total: number = await StatsDao.countSessions();
      const names: string[] = await PlayerDao.names();
      const pending: string = await Settings.getString('pending_template', '');
      const counts: Record<string, number> = {};
      for (let i: number = 0; i < running.length; i++) {
        const ps: SessionPlayer[] = await SessionDao.playersOf(running[i].id);
        counts[String(running[i].id)] = ps.length;
      }
      this.sessions = running;
      this.recent = recentList;
      this.totalSessions = total;
      this.runningCount = running.length;
      this.allPlayers = names;
      this.playerCounts = counts;
      if (pending !== '') {
        const tpl: ScoreTemplate | null = this.findTemplate(pending);
        if (tpl !== null) {
          this.pickTemplate = tpl;
          this.playersSel = [];
          this.pendingTplId = tpl.id;
          await Settings.setString('pending_template', '');
        }
      }
    } catch (e) {
      console.error('HallView load failed: ' + JSON.stringify(e));
    }
  }

  private async openSession(id: number): Promise<void> {
    try {
      await Settings.setNumber('active_session', id);
      this.tabIndex = 2;
    } catch (e) {
      console.error('HallView openSession failed: ' + JSON.stringify(e));
      this.toast('打开对局失败');
    }
  }

  private unselectedPlayers(): string[] {
    return this.allPlayers.filter((n: string) => this.playersSel.indexOf(n) < 0);
  }

  private togglePlayer(name: string): void {
    if (this.playersSel.indexOf(name) >= 0) {
      this.playersSel = this.playersSel.filter((n: string) => n !== name);
    } else {
      if (this.playersSel.length >= MAX_PLAYERS) {
        this.toast('最多选择 ' + MAX_PLAYERS + ' 位玩家');
        return;
      }
      this.playersSel = this.playersSel.concat([name]);
    }
  }

  private addPlayer(): void {
    const raw: string = this.newName.trim();
    if (raw === '') {
      this.toast('请输入玩家名');
      return;
    }
    if (!playerNameValid(raw, this.allPlayers)) {
      this.toast('玩家名需 2-12 字且不能重名');
      return;
    }
    if (this.playersSel.length >= MAX_PLAYERS) {
      this.toast('最多选择 ' + MAX_PLAYERS + ' 位玩家');
      return;
    }
    this.allPlayers = this.allPlayers.concat([raw]);
    this.playersSel = this.playersSel.concat([raw]);
    this.newName = '';
  }

  private pickEmoji(): string {
    return this.pickTemplate === null ? '' : this.pickTemplate.emoji;
  }

  private pickName(): string {
    return this.pickTemplate === null ? '' : this.pickTemplate.name;
  }

  private pickSummary(): string {
    return this.pickTemplate === null ? '' : this.pickTemplate.summary;
  }

  private pickMeta(): string {
    const tpl: ScoreTemplate | null = this.pickTemplate;
    if (tpl === null) {
      return '';
    }
    return tpl.minPlayers + '-' + tpl.maxPlayers + ' 人 · ' +
      MODE_LABELS[tpl.mode] + ' · ' + DIRECTION_LABELS[tpl.direction];
  }

  private async startSession(): Promise<void> {
    const tpl: ScoreTemplate | null = this.pickTemplate;
    if (tpl === null) {
      return;
    }
    const minP: number = Math.max(tpl.minPlayers, 2);
    const maxP: number = tpl.maxPlayers;
    if (this.playersSel.length < minP || this.playersSel.length > maxP) {
      this.toast('人数需在 ' + minP + '-' + maxP + ' 之间');
      return;
    }
    try {
      const id: number = await SessionDao.createSession(tpl, this.playersSel);
      if (id > 0) {
        await Settings.setNumber('active_session', id);
        this.pickTemplate = null;
        this.tabIndex = 2;
        // 以程序方式切 Tab 不一定触发 Tabs.onChange，需要显式刷新
        this.refreshTick++;
      } else {
        this.toast('开局失败');
      }
    } catch (e) {
      console.error('HallView startSession failed: ' + JSON.stringify(e));
      this.toast('开局失败');
    }
  }

  @Builder
  sectionTitle(title: string) {
    Text(title)
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
      .fontColor('#1B1F24')
      .width('100%')
      .margin({ top: 16, bottom: 8 })
  }

  @Builder
  pickOverlay() {
    Column() {
      Scroll() {
        Column({ space: 10 }) {
          Text(this.pickEmoji())
            .fontSize(40)
          Text(this.pickName())
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
          Text(this.pickMeta())
            .fontSize(12)
            .fontColor('#7A828C')
          Text(this.pickSummary())
            .fontSize(13)
            .fontColor('#7A828C')
            .width('100%')
            .textAlign(TextAlign.Center)

          Text('选择玩家')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
            .margin({ top: 4 })

          if (this.playersSel.length > 0) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.playersSel, (name: string) => {
                Text(name)
                  .fontSize(13)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#3B6FB6')
                  .borderRadius(14)
                  .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                  .margin({ right: 6, bottom: 6 })
                  .onClick(() => {
                    this.togglePlayer(name);
                  })
              }, (name: string) => 'sel_' + name)
            }
            .width('100%')
          }

          if (this.unselectedPlayers().length > 0) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.unselectedPlayers(), (name: string) => {
                Text(name)
                  .fontSize(13)
                  .fontColor('#3B6FB6')
                  .backgroundColor('#ECEFF3')
                  .borderRadius(14)
                  .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                  .margin({ right: 6, bottom: 6 })
                  .onClick(() => {
                    this.togglePlayer(name);
                  })
              }, (name: string) => 'unsel_' + name)
            }
            .width('100%')
          }

          Row({ space: 8 }) {
            TextInput({ placeholder: '新玩家名', text: this.newName })
              .layoutWeight(1)
              .height(40)
              .fontSize(14)
              .onChange((v: string) => {
                this.newName = v;
              })
            Button('添加')
              .height(40)
              .fontSize(14)
              .backgroundColor('#3B6FB6')
              .onClick(() => {
                this.addPlayer();
              })
          }
          .width('100%')

          Row({ space: 10 }) {
            Button('取消')
              .layoutWeight(1)
              .height(42)
              .fontSize(14)
              .fontColor('#1B1F24')
              .backgroundColor('#ECEFF3')
              .onClick(() => {
                this.pickTemplate = null;
              })
            Button('开始对局')
              .layoutWeight(1)
              .height(42)
              .fontSize(14)
              .backgroundColor('#3B6FB6')
              .onClick(() => {
                this.startSession();
              })
          }
          .width('100%')
          .margin({ top: 6 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding(16)
      }
      .width('88%')
      .constraintSize({ maxHeight: '86%' })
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
          Text('桌游计分板')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
          Text(this.dateLine())
            .fontSize(12)
            .fontColor('#7A828C')
            .width('100%')
            .margin({ top: 4 })

          Row({ space: 10 }) {
            StatCard({ label: '累计对局', value: String(this.totalSessions) })
            StatCard({ label: '进行中', value: String(this.runningCount), accent: '#F5A623' })
          }
          .width('100%')
          .margin({ top: 12 })

          this.sectionTitle('进行中的对局')
          if (this.sessions.length > 0) {
            ForEach(this.sessions, (s: GameSession) => {
              Row({ space: 10 }) {
                Text(this.emojiOf(s.templateId))
                  .fontSize(26)
                Column({ space: 2 }) {
                  Text(s.name)
                    .fontSize(15)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1B1F24')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(this.playerCountOf(s.id) + ' 人 · 第 ' + (s.roundsDone + 1) + ' 回合')
                    .fontSize(12)
                    .fontColor('#7A828C')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                Button('继续记分')
                  .fontSize(12)
                  .height(32)
                  .backgroundColor('#3B6FB6')
                  .onClick(() => {
                    this.openSession(s.id);
                  })
              }
              .width('100%')
              .padding(14)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .margin({ bottom: 10 })
            }, (s: GameSession) => String(s.id))
          } else {
            EmptyState({ icon: '🎯', text: '还没有进行中的对局', hint: '从下方选个桌游开始记分' })
          }

          this.sectionTitle('快速开局')
          Grid() {
            ForEach(TEMPLATES, (tpl: ScoreTemplate) => {
              GridItem() {
                Column({ space: 4 }) {
                  Text(tpl.emoji)
                    .fontSize(26)
                  Text(tpl.name)
                    .fontSize(12)
                    .fontColor('#1B1F24')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Row({ space: 4 }) {
                    Row()
                      .width(6)
                      .height(6)
                      .borderRadius(3)
                      .backgroundColor(this.catColor(tpl.category))
                    Text(tpl.category)
                      .fontSize(10)
                      .fontColor('#7A828C')
                  }
                  .alignItems(VerticalAlign.Center)
                }
                .width('100%')
                .height('100%')
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .padding(8)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .onClick(() => {
                  this.pickTemplate = tpl;
                  this.playersSel = [];
                })
              }
            }, (tpl: ScoreTemplate) => tpl.id)
          }
          .columnsTemplate('1fr 1fr 1fr')
          .rowsGap(8)
          .columnsGap(8)
          .width('100%')
          .height(this.gridHeight())
          .scrollBar(BarState.Off)

          this.sectionTitle('最近对局')
          if (this.recent.length > 0) {
            ForEach(this.recent, (s: GameSession) => {
              Row({ space: 10 }) {
                Text(this.emojiOf(s.templateId))
                  .fontSize(24)
                Column({ space: 2 }) {
                  Text(s.name)
                    .fontSize(15)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1B1F24')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(s.endedAt)
                    .fontSize(12)
                    .fontColor('#7A828C')
                  Text(this.tplNameOf(s.templateId) + ' · ' + s.roundsDone + ' 回合')
                    .fontSize(12)
                    .fontColor('#9AA3AD')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding(14)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .margin({ bottom: 10 })
              .onClick(() => {
                this.openSession(s.id);
              })
            }, (s: GameSession) => 'recent_' + s.id)
          } else {
            EmptyState({ icon: '📜', text: '暂无已结束的对局', hint: '完成第一局后会显示在这里' })
          }
          Row().height(12)
        }
        .width('100%')
        .padding(16)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      if (this.pickTemplate !== null) {
        this.pickOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
