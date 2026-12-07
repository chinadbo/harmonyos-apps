import { Script, displayTitle } from '../model/ScriptModel';
import { ScriptSplitter } from '../core/ScriptSplitter';
import { SpeedAnalyzer } from '../core/SpeedAnalyzer';
import { FormatUtils } from '../core/FormatUtils';

/**
 * 稿件列表卡片：标题 + 两行预览 + 字数/句数/更新时间，右侧编辑入口。
 * 点击内容区域进入提词器，点击“编辑”进入稿件编辑页。
 */
@Component
export struct ScriptCard {
  @Prop @Watch('computeStats') script: Script = {
    id: '',
    title: '',
    content: '',
    note: '',
    updatedAt: 0
  };
  @State charCount: number = 0;
  @State sentenceCount: number = 0;

  onOpen: () => void = () => {};
  onEdit: () => void = () => {};

  aboutToAppear(): void {
    this.computeStats();
  }

  computeStats(): void {
    this.charCount = SpeedAnalyzer.countChars(this.script.content);
    this.sentenceCount = ScriptSplitter.split(this.script.content).length;
  }

  build() {
    Row({ space: 10 }) {
      Column({ space: 8 }) {
        Row({ space: 8 }) {
          Text(displayTitle(this.script))
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          Text(`${this.sentenceCount} 句`)
            .fontSize(10)
            .fontColor($r('app.color.accent'))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor($r('app.color.accent_dim'))
            .borderRadius(9)
        }
        .width('100%')

        Text(ScriptSplitter.preview(this.script.content, 72))
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .lineHeight(19)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        if (this.script.note.length > 0) {
          Text(`备注 · ${this.script.note}`)
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
        }

        Row({ space: 6 }) {
          Text(`${this.charCount} 字`)
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
          Text('·')
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
          Text(FormatUtils.relativeTime(this.script.updatedAt))
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .onClick(() => {
        this.onOpen();
      })

      Text('编辑')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .borderRadius(12)
        .backgroundColor($r('app.color.bg_surface'))
        .onClick(() => {
          this.onEdit();
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.bg_card'))
    .borderRadius(16)
    .border({ width: 1, color: $r('app.color.border_subtle') })
    .alignItems(VerticalAlign.Top)
  }
}
