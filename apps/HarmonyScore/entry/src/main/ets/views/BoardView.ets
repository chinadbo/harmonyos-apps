import promptAction from '@ohos.promptAction';
import pasteboard from '@ohos.pasteboard';
import { GameSession } from '../model/GameSession';
import { SessionPlayer } from '../model/SessionPlayer';
import { RoundLog } from '../model/RoundLog';
import { ScoreEntry } from '../model/ScoreEntry';
import { ScoreTemplate } from '../model/Template';
import { TEMPLATES } from '../data/TemplateData';
import { STATUS_LABELS } from '../model/Enums';
import { SessionDao } from '../db/SessionDao';
import { RoundDao } from '../db/RoundDao';
import { Settings } from '../service/Settings';
import { VibratorService } from '../service/VibratorService';
import { rankOf } from '../util/RankUtil';
import { parseIntSafe, signed } from '../util/TextUtil';
import { EmptyState } from '../components/EmptyState';
import { RankRow } from '../components/RankRow';

@Component
export struct BoardView {
  @Link @Watch("onRefresh") refreshTick: number;
  @Link tabIndex: number;
  @State session: GameSession | null = null;
  @State players: SessionPlayer[] = [];
  @State rounds: RoundLog[] = [];
  @State allEntries: ScoreEntry[] = [];
  @State draft: Record<string, string> = {};
  @State winSel: Record<string, number> = {};
  @State settled: boolean = false;
  @State settleText: string = "";
  // 初始占位为 TEMPLATES[0]，load 时会按 templateId 查找并替换为实际模板
  @State tpl: ScoreTemplate = TEMPLATES[0];
  @State showRanks: boolean = true;
  private step: number = 1;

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
      console.error('BoardView showToast failed: ' + JSON.stringify(e));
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

  async load(): Promise<void> {
    try {
      let id: number = await Settings.getNumber('active_session', 0);
      if (id === 0) {
        const running: GameSession[] = await SessionDao.queryRunning();
        if (running.length > 0) {
          id = running[0].id;
        }
      }
      if (id === 0) {
        this.session = null;
        this.players = [];
        this.rounds = [];
        this.allEntries = [];
        this.settled = false;
        this.settleText = '';
        return;
      }
      const s: GameSession | null = await SessionDao.queryById(id);
      if (s === null) {
        return;
      }
      const prevId: number = this.session === null ? 0 : this.session.id;
      const pl: SessionPlayer[] = await SessionDao.playersOf(id);
      const rd: RoundLog[] = await RoundDao.roundsOf(id);
      const es: ScoreEntry[] = await RoundDao.entriesOfSession(id);
      this.session = s;
      this.players = pl;
      this.rounds = rd;
      this.allEntries = es;
      const t: ScoreTemplate | null = this.findTemplate(s.templateId);
      if (t !== null) {
        this.tpl = t;
      } else {
        const custom: ScoreTemplate | null = this.findTemplate('custom');
        this.tpl = custom === null ? TEMPLATES[TEMPLATES.length - 1] : custom;
      }
      this.showRanks = await Settings.getBoolean('show_rank', true);
      this.step = await Settings.getNumber('step', 1);
      if (prevId !== id) {
        this.draft = {};
        this.winSel = {};
      }
      if (s.status === 1) {
        this.settled = true;
        this.settleText = this.buildSettleText();
      } else {
        this.settled = false;
        this.settleText = '';
      }
    } catch (e) {
      console.error('BoardView load failed: ' + JSON.stringify(e));
      this.toast('加载对局失败');
    }
  }

  private buildSettleText(): string {
    const s: GameSession | null = this.session;
    if (s === null) {
      return '';
    }
    const vals: number[] = [];
    for (let i: number = 0; i < this.players.length; i++) {
      vals.push(this.players[i].total);
    }
    const ranks: number[] = rankOf(vals, this.tpl.direction === 1);
    let text: string = '🏆 ' + s.name + ' 结算\n';
    for (let i: number = 0; i < this.players.length; i++) {
      text += ranks[i] + '. ' + this.players[i].name + ' — ' + this.players[i].total + ' 分\n';
    }
    text += '\n共 ' + s.roundsDone + ' 回合';
    return text;
  }

  private setDraft(pid: number, v: string): void {
    const m: Record<string, string> = {};
    const keys: string[] = Object.keys(this.draft);
    for (let i: number = 0; i < keys.length; i++) {
      m[keys[i]] = this.draft[keys[i]];
    }
    m[String(pid)] = v;
    this.draft = m;
  }

  private setWinSel(pid: number, v: number): void {
    const m: Record<string, number> = {};
    const keys: string[] = Object.keys(this.winSel);
    for (let i: number = 0; i < keys.length; i++) {
      m[keys[i]] = this.winSel[keys[i]];
    }
    m[String(pid)] = v;
    this.winSel = m;
  }

  private draftText(pid: number): string {
    const v: string | undefined = this.draft[String(pid)];
    return v === undefined ? '' : v;
  }

  private winSelOf(pid: number): number {
    const v: number | undefined = this.winSel[String(pid)];
    return v === undefined ? 0 : v;
  }

  private hasWinSel(pid: number): boolean {
    return this.winSel[String(pid)] !== undefined;
  }

  private adjustScore(pid: number, delta: number): void {
    const cur: number = parseIntSafe(this.draftText(pid) === '' ? '0' : this.draftText(pid), 0);
    this.setDraft(pid, String(cur + delta));
  }

  private async submitRound(): Promise<void> {
    const s: GameSession | null = this.session;
    if (s === null) {
      return;
    }
    try {
      const mode: number = this.tpl.mode;
      const entries: ScoreEntry[] = [];
      if (mode === 1) {
        let hasWinner: boolean = false;
        for (let i: number = 0; i < this.players.length; i++) {
          const p: SessionPlayer = this.players[i];
          if (p.active !== 1) {
            continue;
          }
          const key: string = String(p.playerId);
          const sel: number | undefined = this.winSel[key];
          if (sel === undefined) {
            continue;
          }
          const isWin: number = sel === 1 ? 1 : 0;
          if (isWin === 1) {
            hasWinner = true;
          }
          entries.push(new ScoreEntry(0, 0, s.id, p.playerId, p.name, isWin, isWin, ''));
        }
        if (entries.length === 0 || !hasWinner) {
          this.toast('请先录入本轮分数');
          return;
        }
      } else {
        let hasNonZero: boolean = false;
        for (let i: number = 0; i < this.players.length; i++) {
          const p: SessionPlayer = this.players[i];
          if (p.active !== 1) {
            continue;
          }
          const key: string = String(p.playerId);
          const dv: string | undefined = this.draft[key];
          const raw: string = dv === undefined || dv === '' ? '0' : dv;
          const score: number = parseIntSafe(raw, 0);
          if (score !== 0) {
            hasNonZero = true;
          }
          entries.push(new ScoreEntry(0, 0, s.id, p.playerId, p.name, score, 0, ''));
        }
        if (entries.length === 0 || !hasNonZero) {
          this.toast('请先录入本轮分数');
          return;
        }
      }
      const rid: number = await RoundDao.commitRound(s.id, entries, this.tpl.direction === 1);
      if (rid > 0) {
        this.draft = {};
        this.winSel = {};
        await VibratorService.tap();
        await this.load();
      } else {
        this.toast('记分失败');
      }
    } catch (e) {
      console.error('BoardView submitRound failed: ' + JSON.stringify(e));
      this.toast('记分失败');
    }
  }

  private undoRound(): void {
    const s: GameSession | null = this.session;
    if (s === null) {
      return;
    }
    AlertDialog.show({
      title: '撤销上一回合',
      message: '确定撤销最近一回合吗？该回合的分数将被移除。',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '撤销',
        fontColor: '#E5484D',
        action: () => {
          this.doUndo();
        }
      }
    });
  }

  private async doUndo(): Promise<void> {
    const s: GameSession | null = this.session;
    if (s === null) {
      return;
    }
    try {
      const r: number = await RoundDao.undoLastRound(s.id);
      if (r > 0) {
        this.toast('已撤销');
        await this.load();
      } else if (r === 0) {
        this.toast('没有可撤销的回合');
      } else {
        this.toast('撤销失败');
      }
    } catch (e) {
      console.error('BoardView doUndo failed: ' + JSON.stringify(e));
      this.toast('撤销失败');
    }
  }

  private finishGame(): void {
    const s: GameSession | null = this.session;
    if (s === null) {
      return;
    }
    AlertDialog.show({
      title: '结束对局',
      message: '确定结束本场对局并结算吗？结束后不能再记分。',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '结束对局',
        fontColor: '#E5484D',
        action: () => {
          this.doFinish();
        }
      }
    });
  }

  private async doFinish(): Promise<void> {
    const s: GameSession | null = this.session;
    if (s === null) {
      return;
    }
    try {
      await SessionDao.finishSession(s.id);
      await this.load();
      this.settled = true;
      if (this.settleText === '') {
        this.settleText = this.buildSettleText();
      }
    } catch (e) {
      console.error('BoardView doFinish failed: ' + JSON.stringify(e));
      this.toast('结束对局失败');
    }
  }

  private async copySettle(): Promise<void> {
    try {
      await pasteboard.getSystemPasteboard().setData(
        pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.settleText));
      this.toast('已复制');
    } catch (e) {
      console.error('BoardView copySettle failed: ' + JSON.stringify(e));
      this.toast('复制失败');
    }
  }

  private ranks(): number[] {
    const vals: number[] = [];
    for (let i: number = 0; i < this.players.length; i++) {
      vals.push(this.players[i].total);
    }
    return rankOf(vals, this.tpl.direction === 1);
  }

  private rankAt(idx: number): number {
    const r: number[] = this.ranks();
    if (idx < 0 || idx >= r.length) {
      return 4;
    }
    return r[idx];
  }

  private rankColor(r: number): string {
    if (r === 1) {
      return '#F5A623';
    }
    if (r === 2) {
      return '#9AA3AD';
    }
    if (r === 3) {
      return '#C98556';
    }
    return '#B8BFC7';
  }

  private liveWins(pid: number): number {
    let n: number = 0;
    for (let i: number = 0; i < this.allEntries.length; i++) {
      const e: ScoreEntry = this.allEntries[i];
      if (e.playerId === pid && e.isWin === 1) {
        n++;
      }
    }
    return n;
  }

  private playerSmallText(p: SessionPlayer): string {
    if (this.tpl.mode === 1) {
      return '胜 ' + this.liveWins(p.playerId);
    }
    const v: string | undefined = this.draft[String(p.playerId)];
    if (v === undefined || v === '') {
      return '本轮 —';
    }
    return '本轮 ' + signed(parseIntSafe(v, 0));
  }

  private gridHeight(): number {
    const rows: number = Math.ceil(this.players.length / 2);
    if (rows <= 0) {
      return 0;
    }
    return rows * 112 + (rows - 1) * 10;
  }

  private recentRounds(): RoundLog[] {
    if (this.rounds.length <= 10) {
      return this.rounds;
    }
    return this.rounds.slice(0, 10);
  }

  private entryMapFor(roundId: number): string {
    let out: string = '';
    for (let i: number = 0; i < this.allEntries.length; i++) {
      const e: ScoreEntry = this.allEntries[i];
      if (e.roundId !== roundId) {
        continue;
      }
      const part: string = e.name + ' ' + e.score;
      out = out === '' ? part : out + ' | ' + part;
    }
    return out;
  }

  private sName(): string {
    return this.session === null ? '' : this.session.name;
  }

  private sStatus(): number {
    return this.session === null ? 0 : this.session.status;
  }

  private sRoundsDone(): number {
    return this.session === null ? 0 : this.session.roundsDone;
  }

  private winnerName(): string {
    if (this.players.length === 0) {
      return '';
    }
    const r: number[] = this.ranks();
    for (let i: number = 0; i < this.players.length; i++) {
      if (r[i] === 1) {
        return this.players[i].name;
      }
    }
    return this.players[0].name;
  }

  @Builder
  emptyView() {
    Column() {
      EmptyState({ icon: '📊', text: '还没有对局', hint: '去大厅选个桌游开始' })
      Button('去大厅')
        .height(42)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .backgroundColor('#3B6FB6')
        .padding({ left: 28, right: 28 })
        .onClick(() => {
          this.tabIndex = 0;
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  mainView() {
    Scroll() {
      Column() {
        Row({ space: 10 }) {
          Text(this.tpl.emoji)
            .fontSize(24)
          Column({ space: 2 }) {
            Text(this.sName())
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(STATUS_LABELS[this.sStatus()] + ' · 第 ' + this.sRoundsDone() + ' 回合')
              .fontSize(12)
              .fontColor('#7A828C')
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Button('重置')
            .fontSize(12)
            .height(30)
            .fontColor('#7A828C')
            .backgroundColor('#ECEFF3')
            .onClick(() => {
              this.draft = {};
              this.winSel = {};
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        if (this.players.length > 0) {
          Grid() {
            ForEach(this.players, (p: SessionPlayer, idx: number) => {
              GridItem() {
                Column({ space: 4 }) {
                  Row({ space: 6 }) {
                    if (this.showRanks) {
                      Text(String(this.rankAt(idx)))
                        .width(22)
                        .height(22)
                        .borderRadius(11)
                        .textAlign(TextAlign.Center)
                        .fontSize(11)
                        .fontColor('#FFFFFF')
                        .backgroundColor(this.rankColor(this.rankAt(idx)))
                    }
                    Text(p.name)
                      .fontSize(15)
                      .fontColor('#1B1F24')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .layoutWeight(1)
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)

                  Text(String(p.total))
                    .fontSize(30)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.rankAt(idx) === 1 && this.sStatus() === 0 ? '#3B6FB6' : '#1B1F24')
                  Text(this.playerSmallText(p))
                    .fontSize(11)
                    .fontColor('#7A828C')
                }
                .width('100%')
                .height('100%')
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .alignItems(HorizontalAlign.Start)
                .justifyContent(FlexAlign.Center)
              }
            }, (p: SessionPlayer) => 'p_' + p.id)
          }
          .columnsTemplate('1fr 1fr')
          .rowsGap(10)
          .columnsGap(10)
          .width('100%')
          .height(this.gridHeight())
          .scrollBar(BarState.Off)
          .margin({ top: 12 })
        }

        if (this.sStatus() === 0) {
          Column() {
            ForEach(this.players, (p: SessionPlayer) => {
              Row({ space: 4 }) {
                Text(p.name)
                  .fontSize(14)
                  .fontColor('#1B1F24')
                  .width(80)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                if (this.tpl.mode === 0) {
                  Button('-')
                    .width(36)
                    .height(36)
                    .fontSize(16)
                    .padding(0)
                    .fontColor('#3B6FB6')
                    .backgroundColor('#ECEFF3')
                    .onClick(() => {
                      this.adjustScore(p.playerId, -this.step);
                    })
                  TextInput({ text: this.draftText(p.playerId) })
                    .width(88)
                    .height(36)
                    .fontSize(14)
                    .textAlign(TextAlign.Center)
                    .type(InputType.Number)
                    .inputFilter(new RegExp('^-?[0-9]*$'))
                    .backgroundColor('#F5F6F8')
                    .borderRadius(8)
                    .padding({ left: 4, right: 4 })
                    .onChange((v: string) => {
                      this.setDraft(p.playerId, v);
                    })
                  Button('+')
                    .width(36)
                    .height(36)
                    .fontSize(16)
                    .padding(0)
                    .fontColor('#3B6FB6')
                    .backgroundColor('#ECEFF3')
                    .onClick(() => {
                      this.adjustScore(p.playerId, this.step);
                    })
                  Button('+1')
                    .height(36)
                    .fontSize(12)
                    .padding({ left: 8, right: 8 })
                    .fontColor('#3B6FB6')
                    .backgroundColor('#ECEFF3')
                    .onClick(() => {
                      this.adjustScore(p.playerId, 1);
                    })
                } else {
                  Text('胜')
                    .fontSize(13)
                    .fontColor(this.winSelOf(p.playerId) === 1 && this.hasWinSel(p.playerId) ? '#FFFFFF' : '#7A828C')
                    .backgroundColor(this.winSelOf(p.playerId) === 1 && this.hasWinSel(p.playerId) ? '#2E9E6B' : '#ECEFF3')
                    .borderRadius(16)
                    .padding({ top: 6, bottom: 6, left: 16, right: 16 })
                    .onClick(() => {
                      this.setWinSel(p.playerId, 1);
                    })
                  Text('负')
                    .fontSize(13)
                    .fontColor(this.hasWinSel(p.playerId) && this.winSelOf(p.playerId) === 0 ? '#FFFFFF' : '#7A828C')
                    .backgroundColor(this.hasWinSel(p.playerId) && this.winSelOf(p.playerId) === 0 ? '#E5484D' : '#ECEFF3')
                    .borderRadius(16)
                    .padding({ top: 6, bottom: 6, left: 16, right: 16 })
                    .onClick(() => {
                      this.setWinSel(p.playerId, 0);
                    })
                }
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .margin({ bottom: 10 })
            }, (p: SessionPlayer) => 'row_' + p.id)

            Button('记下本轮')
              .width('100%')
              .height(44)
              .fontSize(15)
              .fontColor('#FFFFFF')
              .backgroundColor('#3B6FB6')
              .onClick(() => {
                this.submitRound();
              })
            if (this.rounds.length > 0) {
              Button('撤销上一回合')
                .width('100%')
                .height(40)
                .fontSize(14)
                .fontColor('#3B6FB6')
                .backgroundColor('#ECEFF3')
                .margin({ top: 8 })
                .onClick(() => {
                  this.undoRound();
                })
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ top: 12 })
        }

        if (this.rounds.length > 0) {
          Text('回合历史')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
            .margin({ top: 16, bottom: 8 })

          Column() {
            ForEach(this.recentRounds(), (r: RoundLog) => {
              Column({ space: 3 }) {
                Row({ space: 8 }) {
                  Text('第 ' + r.roundNo + ' 回合')
                    .fontSize(13)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1B1F24')
                  Text(r.time)
                    .fontSize(11)
                    .fontColor('#9AA3AD')
                }
                .alignItems(VerticalAlign.Center)
                Text(this.entryMapFor(r.id))
                  .fontSize(12)
                  .fontColor('#7A828C')
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({ top: 6, bottom: 6 })
            }, (r: RoundLog) => 'r_' + r.id)
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
        }

        if (this.sStatus() === 0) {
          Button('结束对局')
            .width('100%')
            .height(44)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .backgroundColor('#E5484D')
            .margin({ top: 16 })
            .onClick(() => {
              this.finishGame();
            })
        }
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
  }

  @Builder
  settleOverlay() {
    Column() {
      Column({ space: 8 }) {
        Text('🏆')
          .fontSize(40)
        Text('冠军 ' + this.winnerName())
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
        Text('总回合 ' + this.sRoundsDone())
          .fontSize(12)
          .fontColor('#7A828C')

        Scroll() {
          Column() {
            ForEach(this.players, (p: SessionPlayer, idx: number) => {
              RankRow({
                rank: this.rankAt(idx),
                name: p.name,
                value: p.total + ' 分',
                sub: this.tpl.mode === 1 ? '胜 ' + this.liveWins(p.playerId) + ' 场' : '',
                highlight: this.rankAt(idx) === 1
              })
            }, (p: SessionPlayer) => 'sr_' + p.id)
          }
          .width('100%')
        }
        .width('100%')
        .constraintSize({ maxHeight: 280 })
        .scrollBar(BarState.Off)

        Button('复制结算文案')
          .width('100%')
          .height(42)
          .fontSize(14)
          .fontColor('#3B6FB6')
          .backgroundColor('#ECEFF3')
          .onClick(() => {
            this.copySettle();
          })
        Button('返回大厅')
          .width('100%')
          .height(42)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#3B6FB6')
          .onClick(() => {
            this.settled = false;
            this.tabIndex = 0;
          })
      }
      .width('86%')
      .padding(18)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Stack() {
      if (this.session === null) {
        this.emptyView()
      } else {
        this.mainView()
      }

      if (this.settled && this.session !== null) {
        this.settleOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
