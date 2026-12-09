import { Database } from '../model/Database';
import { BrewSessionView, scoreArrayOf } from '../model/BrewSession';
import { BrewStep } from '../model/BrewStep';
import { parseTags } from '../model/Bean';
import { FlavorWheel } from '../components/FlavorWheel';
import { formatDateTime, mmss } from '../utils/Format';

@Component
export struct HistoryPage {
  private db: Database = Database.getInstance();

  @State sessions: BrewSessionView[] = [];
  @State expandedId: number = -1;
  @State expandedSteps: BrewStep[] = [];
  @State confirmDeleteId: number = -1;
  @State loading: boolean = false;
  @StorageProp('brewRefreshTick') @Watch('onRefresh') refreshTick: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private async load(): Promise<void> {
    this.loading = true;
    try {
      this.sessions = await this.db.getSessionViews();
    } catch (err) {
      this.sessions = [];
    }
    this.loading = false;
  }

  private async toggleExpand(sessionId: number): Promise<void> {
    if (this.expandedId === sessionId) {
      this.expandedId = -1;
      this.expandedSteps = [];
      return;
    }
    this.expandedId = sessionId;
    this.confirmDeleteId = -1;
    try {
      this.expandedSteps = await this.db.getStepsBySession(sessionId);
    } catch (err) {
      this.expandedSteps = [];
    }
  }

  private async doDelete(sessionId: number): Promise<void> {
    try {
      await this.db.deleteSession(sessionId);
      if (this.expandedId === sessionId) {
        this.expandedId = -1;
        this.expandedSteps = [];
      }
      this.confirmDeleteId = -1;
      await this.load();
    } catch (err) {
      console.error('delete session failed');
    }
  }

  @Builder
  scoreChip(label: string, value: number) {
    Column({ space: 2 }) {
      Text('' + value)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.brand_primary'))
      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .padding({ top: 6, bottom: 6 })
  }

  @Builder
  expandedDetail(session: BrewSessionView) {
    Column({ space: 12 }) {
      Row() {
        FlavorWheel({ scores: scoreArrayOf(session), size: 200 })
        Column({ space: 4 }) {
          this.scoreChip('酸度', session.scoreAcid)
          this.scoreChip('甜感', session.scoreSweet)
          this.scoreChip('苦感', session.scoreBitter)
        }
        .layoutWeight(1)
      }
      .width('100%')

      Row({ space: 4 }) {
        this.scoreChip('醇厚度', session.scoreBody)
        this.scoreChip('余韵', session.scoreAftertaste)
        this.scoreChip('综合', session.scoreOverall)
      }
      .width('100%')
      .padding({ left: 8, right: 8 })
      .backgroundColor($r('app.color.surface_alt'))
      .borderRadius(10)

      if (parseTags(session.flavorTags).length > 0) {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(parseTags(session.flavorTags), (tag: string) => {
            Text(tag)
              .fontSize(11)
              .fontColor($r('app.color.brand_deep'))
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .margin({ right: 6, bottom: 6 })
              .backgroundColor($r('app.color.accent_soft'))
              .borderRadius(10)
          }, (tag: string) => 'h_tag_' + session.id + '_' + tag)
        }
        .width('100%')
      }

      if (session.notes.length > 0) {
        Text('笔记：' + session.notes)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
      }

      if (this.expandedSteps.length > 0) {
        Column({ space: 6 }) {
          Text('注水步骤')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.brand_primary'))
            .width('100%')
          ForEach(this.expandedSteps, (step: BrewStep) => {
            Row() {
              Text(step.seq + '. ' + step.label)
                .fontSize(12)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)
              Text(step.waterAmount > 0 ? (step.waterAmount + 'g') : '—')
                .fontSize(11)
                .fontColor($r('app.color.text_secondary'))
                .width(52)
                .textAlign(TextAlign.End)
              Text(mmss(step.durationSec))
                .fontSize(11)
                .fontColor($r('app.color.text_secondary'))
                .width(52)
                .textAlign(TextAlign.End)
            }
            .width('100%')
          }, (step: BrewStep) => 'h_step_' + step.id)
        }
        .width('100%')
      }

      if (this.confirmDeleteId === session.id) {
        Row({ space: 12 }) {
          Text('确认删除这条记录？')
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
          Button('取消')
            .fontSize(12)
            .backgroundColor($r('app.color.surface_alt'))
            .fontColor($r('app.color.text_secondary'))
            .onClick(() => {
              this.confirmDeleteId = -1;
            })
          Button('删除')
            .fontSize(12)
            .backgroundColor($r('app.color.danger'))
            .onClick(() => {
              this.doDelete(session.id);
            })
        }
        .width('100%')
      } else {
        Text('删除记录')
          .fontSize(12)
          .fontColor($r('app.color.danger'))
          .padding({ top: 4, bottom: 4 })
          .onClick(() => {
            this.confirmDeleteId = session.id;
          })
      }
    }
    .width('100%')
    .padding({ top: 10 })
  }

  build() {
    Column() {
      Column({ space: 4 }) {
        Text('冲煮历史')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Text('共 ' + this.sessions.length + ' 条冲煮记录 · 点击查看风味详情')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 12 })

      if (this.sessions.length === 0 && !this.loading) {
        Column({ space: 10 }) {
          Text('还没有冲煮记录')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
          Text('去「冲煮」页选择豆子与器具，完成一次计时冲煮吧。')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .padding(24)
      } else {
        List({ space: 12 }) {
          ForEach(this.sessions, (session: BrewSessionView) => {
            ListItem() {
              Column({ space: 8 }) {
                Column({ space: 8 }) {
                Row() {
                  Text(formatDateTime(session.brewDate))
                    .fontSize(12)
                    .fontColor($r('app.color.text_secondary'))
                    .layoutWeight(1)
                  Text(session.method)
                    .fontSize(11)
                    .fontColor($r('app.color.brand_deep'))
                    .padding({ left: 10, right: 10, top: 3, bottom: 3 })
                    .backgroundColor($r('app.color.accent_soft'))
                    .borderRadius(9)
                  Text(session.scoreOverall + '分')
                    .fontSize(15)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.brand_primary'))
                    .margin({ left: 10 })
                }
                .width('100%')

                Text(session.beanName + ' · ' + session.dose + 'g / ' + session.water + 'g · ' + session.ratio)
                  .fontSize(13)
                  .fontColor($r('app.color.text_primary'))
                  .width('100%')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Row() {
                  Text(session.grind)
                    .fontSize(11)
                    .fontColor($r('app.color.text_secondary'))
                    .layoutWeight(1)
                  Text(session.temp + '℃')
                    .fontSize(11)
                    .fontColor($r('app.color.text_secondary'))
                  Text(this.expandedId === session.id ? '  收起' : '  详情')
                    .fontSize(11)
                    .fontColor($r('app.color.brand_primary'))
                }
                .width('100%')
                }
                .width('100%')
                .onClick(() => {
                  this.toggleExpand(session.id);
                })

                if (this.expandedId === session.id) {
                  this.expandedDetail(session)
                }
              }
              .width('100%')
              .padding(14)
              .backgroundColor($r('app.color.surface'))
              .borderRadius(16)
            }
          }, (session: BrewSessionView) => 'sess_' + session.id + '_' + this.expandedId)
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: 18, right: 18, bottom: 24 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
