import promptAction from '@ohos.promptAction';
import { ScoreTemplate, TEMPLATE_ALL, TEMPLATE_CATS } from '../model/Template';
import { TEMPLATES } from '../data/TemplateData';
import { MODE_LABELS, DIRECTION_LABELS, CATEGORY_COLORS } from '../model/Enums';
import { Settings } from '../service/Settings';
import { containsAny } from '../util/TextUtil';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';

@Component
export struct TemplateView {
  @Link @Watch("onRefresh") refreshTick: number;
  @Link tabIndex: number;
  @State query: string = '';
  @State selCat: string = '全部';
  @State detailId: string = '';

  // 模板为静态数据，切换 Tab 无需重新加载
  onRefresh(): void {
  }

  private toast(msg: string): void {
    try {
      promptAction.showToast({ message: msg });
    } catch (e) {
      console.error('TemplateView showToast failed: ' + JSON.stringify(e));
    }
  }

  private catList(): string[] {
    return [TEMPLATE_ALL].concat(TEMPLATE_CATS);
  }

  private catColor(category: string): string {
    const c: string | undefined = CATEGORY_COLORS[category];
    return c === undefined ? '#7A828C' : c;
  }

  private modeLabel(tpl: ScoreTemplate): string {
    if (tpl.mode === 1) {
      return MODE_LABELS[tpl.mode] + ' · ' + DIRECTION_LABELS[tpl.direction];
    }
    return MODE_LABELS[tpl.mode];
  }

  private displayList(): ScoreTemplate[] {
    const res: ScoreTemplate[] = [];
    const q: string = this.query.trim();
    for (let i: number = 0; i < TEMPLATES.length; i++) {
      const tpl: ScoreTemplate = TEMPLATES[i];
      if (this.selCat !== TEMPLATE_ALL && tpl.category !== this.selCat) {
        continue;
      }
      if (q !== '' && !containsAny(
        tpl.name + ' ' + tpl.category + ' ' + tpl.summary + ' ' + tpl.tips, [q])) {
        continue;
      }
      res.push(tpl);
    }
    return res;
  }

  private detailTpl(): ScoreTemplate | null {
    for (let i: number = 0; i < TEMPLATES.length; i++) {
      if (TEMPLATES[i].id === this.detailId) {
        return TEMPLATES[i];
      }
    }
    return null;
  }

  private detailEmoji(): string {
    const tpl: ScoreTemplate | null = this.detailTpl();
    return tpl === null ? '🎲' : tpl.emoji;
  }

  private detailName(): string {
    const tpl: ScoreTemplate | null = this.detailTpl();
    return tpl === null ? '' : tpl.name;
  }

  private detailCategory(): string {
    const tpl: ScoreTemplate | null = this.detailTpl();
    return tpl === null ? '' : tpl.category;
  }

  private detailSummary(): string {
    const tpl: ScoreTemplate | null = this.detailTpl();
    return tpl === null ? '' : tpl.summary;
  }

  private detailMeta(): string {
    const tpl: ScoreTemplate | null = this.detailTpl();
    if (tpl === null) {
      return '';
    }
    return tpl.minPlayers + '-' + tpl.maxPlayers + ' 人 · ' + this.modeLabel(tpl);
  }

  private detailTargetScore(): number {
    const tpl: ScoreTemplate | null = this.detailTpl();
    return tpl === null ? 0 : tpl.targetScore;
  }

  private detailRules(): string[] {
    const tpl: ScoreTemplate | null = this.detailTpl();
    return tpl === null ? [] : tpl.rules;
  }

  private detailTips(): string {
    const tpl: ScoreTemplate | null = this.detailTpl();
    return tpl === null ? '' : tpl.tips;
  }

  private async useTemplate(): Promise<void> {
    const tpl: ScoreTemplate | null = this.detailTpl();
    if (tpl === null) {
      return;
    }
    try {
      await Settings.setString('pending_template', tpl.id);
      this.detailId = '';
      this.tabIndex = 0;
    } catch (e) {
      console.error('TemplateView useTemplate failed: ' + JSON.stringify(e));
      this.toast('操作失败');
    }
  }

  @Builder
  detailOverlay() {
    Column() {
      Scroll() {
        Column({ space: 8 }) {
          Text(this.detailEmoji())
            .fontSize(44)
          Text(this.detailName())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
          Row({ space: 8 }) {
            TagChip({
              text: this.detailCategory(),
              bgColor: this.catColor(this.detailCategory())
            })
            Text(this.detailMeta())
              .fontSize(12)
              .fontColor('#7A828C')
          }
          .alignItems(VerticalAlign.Center)

          if (this.detailTargetScore() > 0) {
            Text('目标分 ' + this.detailTargetScore())
              .fontSize(13)
              .fontColor('#F5A623')
              .fontWeight(FontWeight.Bold)
          }

          Text(this.detailSummary())
            .fontSize(13)
            .fontColor('#7A828C')
            .width('100%')
            .textAlign(TextAlign.Center)

          Divider()
            .color('#ECEFF3')
            .margin({ top: 4, bottom: 4 })

          Text('计分说明')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')

          ForEach(this.detailRules(), (rule: string, idx: number) => {
            Row({ space: 8 }) {
              Text((idx + 1) + '.')
                .fontSize(13)
                .fontColor('#3B6FB6')
                .fontWeight(FontWeight.Bold)
              Text(rule)
                .fontSize(13)
                .fontColor('#1B1F24')
                .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
          }, (rule: string, idx: number) => this.detailId + '_rule_' + idx)

          if (this.detailTips() !== '') {
            Text(this.detailTips())
              .fontSize(12)
              .fontColor('#8A6100')
              .backgroundColor('#FFF8E6')
              .borderRadius(8)
              .padding(10)
              .width('100%')
              .margin({ top: 4 })
          }

          Row({ space: 10 }) {
            Button('关闭')
              .layoutWeight(1)
              .height(42)
              .fontSize(14)
              .fontColor('#1B1F24')
              .backgroundColor('#ECEFF3')
              .onClick(() => {
                this.detailId = '';
              })
            Button('用此模板开局')
              .layoutWeight(1)
              .height(42)
              .fontSize(14)
              .backgroundColor('#3B6FB6')
              .onClick(() => {
                this.useTemplate();
              })
          }
          .width('100%')
          .margin({ top: 8 })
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
          Text('桌游模板')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')

          TextInput({ placeholder: '搜桌游名，如 卡坦', text: this.query })
            .height(42)
            .fontSize(14)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ top: 12, bottom: 12 })
            .onChange((v: string) => {
              this.query = v;
            })

          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.catList(), (cat: string) => {
                Text(cat)
                  .fontSize(13)
                  .fontColor(this.selCat === cat ? '#FFFFFF' : '#7A828C')
                  .backgroundColor(this.selCat === cat ? '#3B6FB6' : '#ECEFF3')
                  .borderRadius(16)
                  .padding({ top: 6, bottom: 6, left: 14, right: 14 })
                  .onClick(() => {
                    this.selCat = cat;
                  })
              }, (cat: string) => cat)
            }
          }
          .width('100%')
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .margin({ bottom: 12 })

          if (this.displayList().length === 0) {
            EmptyState({ icon: '🔍', text: '没有找到匹配的模板', hint: '换个关键词或分类试试' })
          } else {
            ForEach(this.displayList(), (tpl: ScoreTemplate) => {
              Row({ space: 12 }) {
                Text(tpl.emoji)
                  .fontSize(32)
                Column({ space: 4 }) {
                  Row({ space: 6 }) {
                    Text(tpl.name)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#1B1F24')
                    TagChip({
                      text: tpl.category,
                      bgColor: this.catColor(tpl.category)
                    })
                    Text(this.modeLabel(tpl))
                      .fontSize(11)
                      .fontColor('#7A828C')
                  }
                  .alignItems(VerticalAlign.Center)
                  Text(tpl.minPlayers + '-' + tpl.maxPlayers + ' 人')
                    .fontSize(12)
                    .fontColor('#7A828C')
                  Text(tpl.summary)
                    .fontSize(12)
                    .fontColor('#7A828C')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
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
                this.detailId = tpl.id;
              })
            }, (tpl: ScoreTemplate) => tpl.id)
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

      if (this.detailId !== '' && this.detailTpl() !== null) {
        this.detailOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
