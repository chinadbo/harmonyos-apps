import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { AppStore } from '../store/AppStore';
import { Script, createScript, updateScript } from '../model/ScriptModel';
import { Practice } from '../model/PracticeModel';
import { ScriptSplitter } from '../core/ScriptSplitter';
import { SpeedAnalyzer } from '../core/SpeedAnalyzer';
import { AudioService } from '../service/AudioService';

interface ScriptEditParam {
  scriptId?: string;
}

const PREVIEW_LIMIT: number = 6;

@Entry
@Component
struct ScriptEdit {
  @State title: string = '';
  @State content: string = '';
  @State note: string = '';
  @State sentences: string[] = [];
  @State charCount: number = 0;
  @State ready: boolean = false;
  @State saving: boolean = false;

  private scriptId: string = '';
  private original: Script | null = null;

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    await AppStore.getInstance().init(getContext(this));
    const raw: Object = router.getParams();
    if (raw !== undefined && raw !== null) {
      const params: ScriptEditParam = raw as ScriptEditParam;
      if (params.scriptId !== undefined) {
        this.scriptId = params.scriptId;
      }
    }
    if (this.scriptId.length > 0) {
      const script: Script | null = AppStore.getInstance().getScriptById(this.scriptId);
      if (script !== null) {
        this.original = script;
        this.title = script.title;
        this.content = script.content;
        this.note = script.note;
      }
    }
    this.refreshPreview();
    this.ready = true;
  }

  private refreshPreview(): void {
    this.sentences = ScriptSplitter.split(this.content);
    this.charCount = SpeedAnalyzer.countChars(this.content);
  }

  private async save(): Promise<void> {
    if (this.saving) {
      return;
    }
    const title: string = this.title.trim();
    const content: string = this.content.trim();
    if (title.length === 0) {
      this.toast('请先填写稿件标题');
      return;
    }
    if (content.length === 0) {
      this.toast('正文不能为空');
      return;
    }

    this.saving = true;
    try {
      let script: Script;
      if (this.original !== null) {
        script = updateScript(this.original, title, content, this.note);
      } else {
        script = createScript(title, content, this.note);
      }
      await AppStore.getInstance().saveScript(script);
      this.toast(this.original !== null ? '修改已保存' : '稿件已创建');
      router.back();
    } catch (err) {
      console.error(`[HarmonySpeak] save script failed: ${JSON.stringify(err)}`);
      this.toast('保存失败，请重试');
    } finally {
      this.saving = false;
    }
  }

  private confirmDelete(): void {
    if (this.original === null) {
      return;
    }
    AlertDialog.show({
      title: '删除稿件',
      message: '稿件及其全部练习记录会被删除，相关录音文件也会一并清理，且无法恢复。',
      autoCancel: true,
      primaryButton: {
        value: '取消'
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.doDelete();
        }
      }
    });
  }

  private async doDelete(): Promise<void> {
    if (this.original === null) {
      return;
    }
    const store: AppStore = AppStore.getInstance();
    const related: Practice[] = store.getPracticesByScript(this.original.id);
    for (let i = 0; i < related.length; i++) {
      AudioService.deleteFile(related[i].audioPath);
    }
    await store.deleteScript(this.original.id);
    this.toast('稿件已删除');
    router.back();
  }

  private toast(message: string): void {
    try {
      promptAction.showToast({ message: message });
    } catch (err) {
      console.error(`[HarmonySpeak] showToast failed: ${JSON.stringify(err)}`);
    }
  }

  build() {
    Column() {
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(28)
          .fontColor($r('app.color.text_primary'))
          .width(32)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            router.back();
          })

        Text(this.original !== null ? '编辑稿件' : '新建稿件')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        if (this.original !== null) {
          Text('删除')
            .fontSize(13)
            .fontColor($r('app.color.danger'))
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .onClick(() => {
              this.confirmDelete();
            })
        }

        Text(this.saving ? '保存中' : '保存')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#0F1117')
          .padding({ left: 16, right: 16, top: 7, bottom: 7 })
          .backgroundColor($r('app.color.accent'))
          .borderRadius(16)
          .onClick(() => {
            this.save();
          })
      }
      .width('100%')
      .padding({ left: 14, right: 16, top: 14, bottom: 10 })
      .alignItems(VerticalAlign.Center)

      if (!this.ready) {
        Column() {
          LoadingProgress()
            .width(28)
            .height(28)
            .color($r('app.color.accent'))
          Text('正在载入…')
            .fontSize(12)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 16 }) {
            TextInput({ text: this.title, placeholder: '给稿件起个标题' })
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .placeholderColor($r('app.color.text_tertiary'))
              .caretColor($r('app.color.accent'))
              .backgroundColor($r('app.color.bg_card'))
              .border({ width: 1, color: $r('app.color.border_subtle') })
              .borderRadius(12)
              .height(48)
              .padding({ left: 14, right: 14 })
              .onChange((value: string) => {
                this.title = value;
              })

            Column({ space: 8 }) {
              Row() {
                Text('正文')
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
                Blank()
                Text(`${this.sentences.length} 句 · ${this.charCount} 字`)
                  .fontSize(11)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .width('100%')

              TextArea({ text: this.content, placeholder: '粘贴或输入演讲正文，句号、问号、分号与换行会自动分句' })
                .fontSize(15)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .caretColor($r('app.color.accent'))
                .backgroundColor($r('app.color.bg_card'))
                .border({ width: 1, color: $r('app.color.border_subtle') })
                .borderRadius(12)
                .height(300)
                .padding(14)
                .onChange((value: string) => {
                  this.content = value;
                  this.refreshPreview();
                })
            }
            .width('100%')

            TextInput({ text: this.note, placeholder: '备注（可选）：目标时长、语气提醒…' })
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .placeholderColor($r('app.color.text_tertiary'))
              .caretColor($r('app.color.accent'))
              .backgroundColor($r('app.color.bg_card'))
              .border({ width: 1, color: $r('app.color.border_subtle') })
              .borderRadius(12)
              .height(46)
              .padding({ left: 14, right: 14 })
              .onChange((value: string) => {
                this.note = value;
              })

            Column({ space: 10 }) {
              Row() {
                Text('分句预览')
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Blank()
                Text('保存后逐句提词')
                  .fontSize(11)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .width('100%')

              if (this.sentences.length === 0) {
                Text('输入正文后，这里会显示按标点切分出的句子')
                  .fontSize(12)
                  .fontColor($r('app.color.text_tertiary'))
              } else {
                ForEach(this.sentences.slice(0, PREVIEW_LIMIT), (sentence: string, index: number) => {
                  Row({ space: 8 }) {
                    Text(`${index + 1}`)
                      .fontSize(10)
                      .fontColor($r('app.color.accent'))
                      .width(18)
                      .textAlign(TextAlign.End)
                    Text(sentence)
                      .fontSize(12)
                      .lineHeight(18)
                      .fontColor($r('app.color.text_secondary'))
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .layoutWeight(1)
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Top)
                }, (sentence: string, index: number) => `${index}_${sentence}`)

                if (this.sentences.length > PREVIEW_LIMIT) {
                  Text(`…… 共 ${this.sentences.length} 句，其余将在提词器中显示`)
                    .fontSize(11)
                    .fontColor($r('app.color.text_tertiary'))
                    .width('100%')
                }
              }
            }
            .width('100%')
            .padding(14)
            .backgroundColor($r('app.color.bg_surface'))
            .borderRadius(14)
            .border({ width: 1, color: $r('app.color.border_subtle') })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 8, bottom: 28 })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
