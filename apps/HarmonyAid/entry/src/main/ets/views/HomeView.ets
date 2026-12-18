import pasteboard from '@ohos.pasteboard';
import promptAction from '@ohos.promptAction';
import { SCENES } from '../data/SceneData';
import {
  AidScene,
  AidStep,
  SEVERITY_COLORS,
  SEVERITY_LABELS,
  CATEGORY_COLORS
} from '../model/Scene';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';
import { containsAny } from '../util/TextUtil';
import { todayStr, weekdayCn } from '../util/DateUtil';
import { Settings } from '../service/Settings';
import { FavoriteDao } from '../db/FavoriteDao';

export interface EmergencyItem {
  num: string;
  name: string;
  color: string;
}

export const EMERGENCY_LIST: EmergencyItem[] = [
  { num: '120', name: '急救', color: '#E5484D' },
  { num: '119', name: '火警', color: '#F5A623' },
  { num: '110', name: '报警', color: '#3B6FB6' },
  { num: '122', name: '事故', color: '#2E9E6B' }
];

function categoryColor(cat: string): string {
  const c: string | undefined = CATEGORY_COLORS[cat];
  return c === undefined ? '#7A828C' : c;
}

@Component
export struct HomeView {
  @Link @Watch('onRefresh') refreshTick: number;
  @Link tabIndex: number;

  @State query: string = '';
  @State recentIds: string[] = [];
  @State cardSummary: string = '';
  @State detailId: string = '';
  @State favMap: Record<string, boolean> = {};

  private detailSceneObj: AidScene | null = null;

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      this.recentIds = Settings.getRecents();
      const name: string = Settings.getString('card_name', '');
      const blood: string = Settings.getString('card_blood', '');
      const allergy: string = Settings.getString('card_allergy', '');
      const parts: string[] = [];
      if (name !== '') {
        parts.push('姓名 ' + name);
      }
      if (blood !== '') {
        parts.push('血型 ' + blood);
      }
      if (allergy !== '') {
        parts.push('过敏 ' + allergy);
      }
      this.cardSummary = parts.join(' · ');
      const dao: FavoriteDao = new FavoriteDao();
      this.favMap = await dao.querySceneIds();
    } catch (err) {
      console.error('[HomeView] load: ' + JSON.stringify(err));
      promptAction.showToast({ message: '加载数据失败' });
    }
  }

  private sceneById(id: string): AidScene | null {
    for (let i: number = 0; i < SCENES.length; i++) {
      if (SCENES[i].id === id) {
        return SCENES[i];
      }
    }
    return null;
  }

  searchResults(): AidScene[] {
    const q: string = this.query.trim();
    const out: AidScene[] = [];
    if (q === '') {
      return out;
    }
    for (let i: number = 0; i < SCENES.length; i++) {
      const s: AidScene = SCENES[i];
      const blob: string = s.name + ' ' + s.keywords.join(' ') + ' ' + s.symptoms.join(' ') + ' ' + s.category;
      if (containsAny(blob, [q])) {
        out.push(s);
      }
    }
    return out;
  }

  private gridScenes(): AidScene[] {
    const arr: AidScene[] = SCENES.slice();
    arr.sort((a: AidScene, b: AidScene) => a.severity - b.severity);
    return arr.slice(0, 12);
  }

  private recentScenes(): AidScene[] {
    const out: AidScene[] = [];
    for (let i: number = 0; i < this.recentIds.length; i++) {
      const s: AidScene | null = this.sceneById(this.recentIds[i]);
      if (s !== null) {
        out.push(s);
      }
    }
    return out;
  }

  callPhone(num: string): void {
    AlertDialog.show({
      title: '拨打 ' + num,
      message: '将复制 ' + num + ' 到剪贴板，请手动拨打',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '复制',
        action: () => {
          this.copyNumber(num);
        }
      }
    });
  }

  async copyNumber(num: string): Promise<void> {
    try {
      const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, num);
      await pasteboard.getSystemPasteboard().setData(data);
      promptAction.showToast({ message: '已复制 ' + num });
    } catch (err) {
      console.error('[HomeView] copyNumber: ' + JSON.stringify(err));
      promptAction.showToast({ message: '复制失败' });
    }
  }

  async openDetail(scene: AidScene): Promise<void> {
    this.detailSceneObj = scene;
    this.detailId = scene.id;
    try {
      await Settings.addRecent(scene.id);
      this.recentIds = Settings.getRecents();
    } catch (err) {
      console.error('[HomeView] openDetail: ' + JSON.stringify(err));
      promptAction.showToast({ message: '记录最近查看失败' });
    }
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
      console.error('[HomeView] toggleFav: ' + JSON.stringify(err));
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
      Scroll() {
        Column({ space: 16 }) {
          Row() {
            Column({ space: 4 }) {
              Text('急救指南')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1B1F24')
              Text(todayStr() + ' ' + weekdayCn(todayStr()))
                .fontSize(12)
                .fontColor('#7A828C')
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Text('🚑')
              .fontSize(28)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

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

          Row({ space: 8 }) {
            ForEach(EMERGENCY_LIST, (item: EmergencyItem) => {
              Column({ space: 4 }) {
                Text(item.num)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(item.color)
                Text(item.name)
                  .fontSize(11)
                  .fontColor('#7A828C')
              }
              .layoutWeight(1)
              .padding({ top: 12, bottom: 12 })
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .alignItems(HorizontalAlign.Center)
              .onClick(() => {
                this.callPhone(item.num);
              })
            }, (item: EmergencyItem) => item.num)
          }
          .width('100%')

          Button('❤️ CPR 立即开始')
            .width('100%')
            .height(48)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .backgroundColor('#E5484D')
            .borderRadius(12)
            .onClick(() => {
              this.tabIndex = 2;
            })

          if (this.query.trim() !== '') {
            Column({ space: 8 }) {
              Text('搜索结果')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1B1F24')
                .margin({ top: 4 })

              if (this.searchResults().length === 0) {
                EmptyState({ icon: '🔍', text: '未找到相关场景', hint: '换个关键词试试' })
              } else {
                ForEach(this.searchResults(), (scene: AidScene) => {
                  Row({ space: 10 }) {
                    Text(scene.emoji)
                      .fontSize(24)
                    Column({ space: 4 }) {
                      Row({ space: 6 }) {
                        Text(scene.name)
                          .fontSize(15)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#1B1F24')
                          .layoutWeight(1)
                        TagChip({
                          text: SEVERITY_LABELS[scene.severity],
                          bgColor: SEVERITY_COLORS[scene.severity],
                          fgColor: '#FFFFFF'
                        })
                      }
                      .width('100%')
                      .alignItems(VerticalAlign.Center)

                      Text(scene.summary)
                        .fontSize(12)
                        .fontColor('#7A828C')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .width('100%')
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor('#FFFFFF')
                  .borderRadius(12)
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => {
                    this.openDetail(scene);
                  })
                }, (scene: AidScene) => 'search-' + scene.id)
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          } else {
            Column({ space: 10 }) {
              Text('12 类高发场景')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1B1F24')

              Grid() {
                ForEach(this.gridScenes(), (scene: AidScene) => {
                  GridItem() {
                    Column({ space: 4 }) {
                      Text(scene.emoji)
                        .fontSize(28)
                      Text(scene.name)
                        .fontSize(11)
                        .fontColor('#1B1F24')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .textAlign(TextAlign.Center)
                        .width('100%')
                      Text('●')
                        .fontSize(8)
                        .fontColor(SEVERITY_COLORS[scene.severity])
                    }
                    .width('100%')
                    .height('100%')
                    .justifyContent(FlexAlign.Center)
                    .alignItems(HorizontalAlign.Center)
                    .backgroundColor('#FFFFFF')
                    .borderRadius(12)
                    .padding({ left: 4, right: 4, top: 8, bottom: 8 })
                  }
                  .onClick(() => {
                    this.openDetail(scene);
                  })
                }, (scene: AidScene) => 'grid-' + scene.id)
              }
              .columnsTemplate('1fr 1fr 1fr 1fr')
              .columnsGap(8)
              .rowsGap(8)
              .width('100%')
              .height(290)
              .scrollBar(BarState.Off)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }

          if (this.recentScenes().length > 0) {
            Column({ space: 8 }) {
              Text('最近查看')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1B1F24')

              Scroll() {
                Row({ space: 8 }) {
                  ForEach(this.recentScenes(), (scene: AidScene) => {
                    Text(scene.emoji + ' ' + scene.name)
                      .fontSize(13)
                      .fontColor('#1B1F24')
                      .backgroundColor('#FFFFFF')
                      .padding({ top: 8, bottom: 8, left: 12, right: 12 })
                      .borderRadius(16)
                      .onClick(() => {
                        this.openDetail(scene);
                      })
                  }, (scene: AidScene) => 'recent-' + scene.id)
                }
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .width('100%')
              .height(42)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }

          if (this.cardSummary !== '') {
            Column({ space: 6 }) {
              Row() {
                Text('🩺 家庭急救卡')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1B1F24')
                  .layoutWeight(1)
                Text('查看 ›')
                  .fontSize(12)
                  .fontColor('#3B6FB6')
              }
              .width('100%')

              Text(this.cardSummary)
                .fontSize(13)
                .fontColor('#7A828C')
                .width('100%')
            }
            .width('100%')
            .padding(14)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .alignItems(HorizontalAlign.Start)
            .onClick(() => {
              this.tabIndex = 4;
            })
          }

          Text('本应用仅提供通用急救知识参考，不能替代专业医疗救治')
            .fontSize(11)
            .fontColor('#9AA3AD')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 4, bottom: 8 })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 24 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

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
