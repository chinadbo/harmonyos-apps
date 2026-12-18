import promptAction from '@ohos.promptAction';
import { SCENES } from '../data/SceneData';
import {
  AidScene,
  AidStep,
  CATEGORY_ALL,
  CATEGORY_LIST,
  SEVERITY_LABELS,
  SEVERITY_COLORS,
  CATEGORY_COLORS
} from '../model/Scene';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';
import { containsAny } from '../util/TextUtil';
import { todayStr } from '../util/DateUtil';
import { FavoriteDao } from '../db/FavoriteDao';

function categoryColor(cat: string): string {
  const c: string | undefined = CATEGORY_COLORS[cat];
  return c === undefined ? '#7A828C' : c;
}

@Component
export struct SceneView {
  @Link @Watch('onRefresh') refreshTick: number;
  @Link tabIndex: number;

  @State query: string = '';
  @State selCategory: string = CATEGORY_ALL;
  @State favMap: Record<string, boolean> = {};
  @State detailId: string = '';

  private detailSceneObj: AidScene | null = null;

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      const dao: FavoriteDao = new FavoriteDao();
      this.favMap = await dao.querySceneIds();
    } catch (err) {
      console.error('[SceneView] load: ' + JSON.stringify(err));
      promptAction.showToast({ message: '加载收藏失败' });
    }
  }

  private categories(): string[] {
    const list: string[] = [CATEGORY_ALL];
    for (let i: number = 0; i < CATEGORY_LIST.length; i++) {
      list.push(CATEGORY_LIST[i]);
    }
    return list;
  }

  displayScenes(): AidScene[] {
    const q: string = this.query.trim();
    const out: AidScene[] = [];
    for (let i: number = 0; i < SCENES.length; i++) {
      const s: AidScene = SCENES[i];
      if (this.selCategory !== CATEGORY_ALL && s.category !== this.selCategory) {
        continue;
      }
      if (q !== '') {
        const blob: string = s.name + ' ' + s.keywords.join(' ') + ' ' + s.symptoms.join(' ') + ' ' + s.category;
        if (!containsAny(blob, [q])) {
          continue;
        }
      }
      out.push(s);
    }
    return out;
  }

  openDetail(scene: AidScene): void {
    this.detailSceneObj = scene;
    this.detailId = scene.id;
  }

  private closeDetail(): void {
    this.detailId = '';
    this.detailSceneObj = null;
  }

  async toggleFav(sceneId: string): Promise<void> {
    try {
      const dao: FavoriteDao = new FavoriteDao();
      const isFav: boolean = this.favMap[sceneId] === true;
      const next: Record<string, boolean> = {};
      const keys: string[] = Object.keys(this.favMap);
      if (isFav) {
        await dao.deleteFavorite(sceneId);
        for (let i: number = 0; i < keys.length; i++) {
          if (keys[i] !== sceneId) {
            next[keys[i]] = true;
          }
        }
        this.favMap = next;
        promptAction.showToast({ message: '已取消收藏' });
      } else {
        await dao.insertFavorite(sceneId, todayStr());
        for (let i: number = 0; i < keys.length; i++) {
          next[keys[i]] = true;
        }
        next[sceneId] = true;
        this.favMap = next;
        promptAction.showToast({ message: '已收藏' });
      }
    } catch (err) {
      console.error('[SceneView] toggleFav: ' + JSON.stringify(err));
      promptAction.showToast({ message: '收藏操作失败' });
    }
  }

  @Builder
  sceneDetail(scene: AidScene) {
    Column() {
      Row() {
        Text(scene.emoji)
          .fontSize(34)
        Column({ space: 4 }) {
          Text(scene.name)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
          Row({ space: 6 }) {
            TagChip({
              text: SEVERITY_LABELS[scene.severity],
              bgColor: SEVERITY_COLORS[scene.severity],
              fgColor: '#FFFFFF'
            })
            Text(scene.category)
              .fontSize(11)
              .fontColor(categoryColor(scene.category))
          }
          .alignItems(VerticalAlign.Center)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 10 })

        Text('✕')
          .fontSize(18)
          .fontColor('#7A828C')
          .padding(8)
          .onClick(() => {
            this.closeDetail();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 12 })
      .alignItems(VerticalAlign.Center)
      .border({ width: { bottom: 1 }, color: '#ECEFF3' })

      Scroll() {
        Column({ space: 14 }) {
          Text(scene.summary)
            .fontSize(14)
            .fontColor('#7A828C')
            .width('100%')

          Text('识别信号')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')

          Column({ space: 6 }) {
            ForEach(scene.symptoms, (s: string, idx: number) => {
              Row({ space: 8 }) {
                Text('•')
                  .fontSize(14)
                  .fontColor('#3B6FB6')
                Text(s)
                  .fontSize(14)
                  .fontColor('#1B1F24')
                  .layoutWeight(1)
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
            }, (s: string, idx: number) => scene.id + '-sym-' + idx)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          Text('分步操作')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')

          Column({ space: 12 }) {
            ForEach(scene.steps, (step: AidStep, idx: number) => {
              Column({ space: 6 }) {
                Row({ space: 8 }) {
                  Text('' + (idx + 1))
                    .fontSize(12)
                    .fontColor('#FFFFFF')
                    .backgroundColor('#3B6FB6')
                    .width(22)
                    .height(22)
                    .borderRadius(11)
                    .textAlign(TextAlign.Center)
                  Text(step.title)
                    .fontSize(15)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1B1F24')
                    .layoutWeight(1)
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                Text(step.detail)
                  .fontSize(13)
                  .fontColor('#1B1F24')
                  .lineHeight(20)
                  .width('100%')

                if (step.warn !== '') {
                  Text('⚠️ 禁忌：' + step.warn)
                    .fontSize(13)
                    .fontColor('#8A5A00')
                    .backgroundColor('#FFF4DB')
                    .padding(8)
                    .borderRadius(8)
                    .width('100%')
                }
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
            }, (step: AidStep, idx: number) => scene.id + '-step-' + idx)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          Column({ space: 6 }) {
            Text('❌ 千万别做')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#B3261E')
            ForEach(scene.taboos, (t: string, idx: number) => {
              Text('· ' + t)
                .fontSize(13)
                .fontColor('#B3261E')
                .width('100%')
            }, (t: string, idx: number) => scene.id + '-taboo-' + idx)
          }
          .width('100%')
          .padding(10)
          .backgroundColor('#FDECEC')
          .borderRadius(8)
          .alignItems(HorizontalAlign.Start)

          Column({ space: 6 }) {
            Text('📞 何时呼救')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B5C94')
            Text(scene.callNote)
              .fontSize(13)
              .fontColor('#2B5C94')
              .lineHeight(20)
              .width('100%')
          }
          .width('100%')
          .padding(10)
          .backgroundColor('#EAF2FB')
          .borderRadius(8)
          .alignItems(HorizontalAlign.Start)

          Row({ space: 12 }) {
            Button(this.favMap[scene.id] === true ? '★ 已收藏' : '☆ 收藏')
              .layoutWeight(1)
              .height(44)
              .fontSize(14)
              .fontColor('#3B6FB6')
              .backgroundColor('#EAF2FB')
              .borderRadius(10)
              .onClick(() => {
                this.toggleFav(scene.id);
              })
            Button('关闭')
              .layoutWeight(1)
              .height(44)
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('#3B6FB6')
              .borderRadius(10)
              .onClick(() => {
                this.closeDetail();
              })
          }
          .width('100%')
          .margin({ top: 6 })

          if (scene.id === 'cpr' || scene.id === 'choking') {
            Button('❤️ 打开 CPR 节拍器')
              .width('100%')
              .height(44)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .backgroundColor('#E5484D')
              .borderRadius(10)
              .onClick(() => {
                this.detailId = '';
                this.detailSceneObj = null;
                this.tabIndex = 2;
              })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Text('急救场景')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .layoutWeight(1)
          Text('📖')
            .fontSize(26)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 8 })
        .alignItems(VerticalAlign.Center)

        Row() {
          TextInput({ placeholder: '搜症状/场景，如 噎住', text: this.query })
            .width('100%')
            .height(44)
            .fontSize(14)
            .backgroundColor('#FFFFFF')
            .borderRadius(22)
            .padding({ left: 16, right: 16 })
            .onChange((value: string) => {
              this.query = value;
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })

        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.categories(), (cat: string) => {
              Text(cat)
                .fontSize(13)
                .fontColor(this.selCategory === cat ? '#FFFFFF' : '#7A828C')
                .backgroundColor(this.selCategory === cat ? '#3B6FB6' : '#FFFFFF')
                .padding({ top: 7, bottom: 7, left: 14, right: 14 })
                .borderRadius(16)
                .onClick(() => {
                  this.selCategory = cat;
                })
            }, (cat: string) => cat)
          }
          .padding({ left: 16, right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .height(44)
        .margin({ top: 10 })

        Scroll() {
          Column({ space: 10 }) {
            if (this.displayScenes().length === 0) {
              EmptyState({ icon: '🔍', text: '未找到相关场景', hint: '试试其他分类或关键词' })
            } else {
              ForEach(this.displayScenes(), (scene: AidScene) => {
                Row({ space: 12 }) {
                  Text(scene.emoji)
                    .fontSize(26)
                  Column({ space: 5 }) {
                    Row({ space: 8 }) {
                      Text(scene.name)
                        .fontSize(15)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#1B1F24')
                        .layoutWeight(1)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      TagChip({
                        text: SEVERITY_LABELS[scene.severity],
                        bgColor: SEVERITY_COLORS[scene.severity],
                        fgColor: '#FFFFFF'
                      })
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)

                    Row({ space: 6 }) {
                      Text(scene.category)
                        .fontSize(11)
                        .fontColor(categoryColor(scene.category))
                      Text(scene.summary)
                        .fontSize(12)
                        .fontColor('#7A828C')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .layoutWeight(1)
                    }
                    .width('100%')
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)

                  Text(this.favMap[scene.id] === true ? '★' : '☆')
                    .fontSize(22)
                    .fontColor(this.favMap[scene.id] === true ? '#F5A623' : '#9AA3AD')
                    .padding(6)
                    .onClick(() => {
                      this.toggleFav(scene.id);
                    })
                }
                .width('100%')
                .padding(12)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.openDetail(scene);
                })
              }, (scene: AidScene) => scene.id)
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 24 })
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')

      if (this.detailId !== '' && this.detailSceneObj !== null) {
        Column() {
          this.sceneDetail(this.detailSceneObj as AidScene)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#FFFFFF')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
