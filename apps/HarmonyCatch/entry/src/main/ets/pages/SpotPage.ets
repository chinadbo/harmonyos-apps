import router from '@ohos.router';
import common from '@ohos.app.ability.common';
import promptAction from '@ohos.promptAction';
import { DbHelper } from '../database/DbHelper';
import { FishingSpot } from '../model/FishingSpot';
import { SpotCard } from '../components/SpotCard';
import { EmptyState } from '../components/EmptyState';

@Entry
@Component
struct SpotPage {
  @State spots: FishingSpot[] = [];
  @State showForm: boolean = false;
  @State editId: number = 0;
  @State nameText: string = '';
  @State waterType: string = '江河';
  @State locationText: string = '';
  @State rating: number = 3;
  @State saving: boolean = false;
  private waterTypes: string[] = ['江河', '湖泊', '水库', '海钓', '黑坑'];

  onPageShow(): void {
    this.loadData();
  }

  private async loadData(): Promise<void> {
    try {
      const context: common.Context = getContext(this) as common.Context;
      await DbHelper.getInstance().init(context);
      this.spots = await DbHelper.getInstance().querySpots();
    } catch (error) {
      promptAction.showToast({ message: '读取钓点失败' });
    }
  }

  private openAdd(): void {
    this.editId = 0;
    this.nameText = '';
    this.waterType = '江河';
    this.locationText = '';
    this.rating = 3;
    this.showForm = true;
  }

  private openEdit(spot: FishingSpot): void {
    this.editId = spot.id;
    this.nameText = spot.name;
    this.waterType = spot.waterType;
    this.locationText = spot.location;
    this.rating = spot.rating;
    this.showForm = true;
  }

  private async save(): Promise<void> {
    if (this.saving) {
      return;
    }
    const name: string = this.nameText.trim();
    if (name === '') {
      promptAction.showToast({ message: '请填写钓点名称' });
      return;
    }
    this.saving = true;
    try {
      const spot = new FishingSpot();
      spot.id = this.editId;
      spot.name = name;
      spot.waterType = this.waterType;
      spot.location = this.locationText.trim();
      spot.rating = this.rating;
      if (this.editId > 0) {
        await DbHelper.getInstance().updateSpot(spot);
      } else {
        await DbHelper.getInstance().insertSpot(spot);
      }
      const wasEdit: boolean = this.editId > 0;
      await this.loadData();
      this.showForm = false;
      promptAction.showToast({ message: wasEdit ? '钓点已更新' : '钓点已添加' });
    } catch (error) {
      promptAction.showToast({ message: '保存失败，请重试' });
    } finally {
      this.saving = false;
    }
  }

  private confirmDelete(spot: FishingSpot): void {
    AlertDialog.show({
      title: '删除钓点',
      message: `确定删除「${spot.name}」吗？已关联的历史渔获会保留，但显示为未知钓点。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#C25A48',
        action: () => {
          this.removeSpot(spot);
        }
      }
    });
  }

  private async removeSpot(spot: FishingSpot): Promise<void> {
    try {
      await DbHelper.getInstance().deleteSpot(spot.id);
      await this.loadData();
      promptAction.showToast({ message: '钓点已删除' });
    } catch (error) {
      promptAction.showToast({ message: '删除失败，请重试' });
    }
  }

  private averageRating(): number {
    if (this.spots.length === 0) {
      return 0;
    }
    let sum = 0;
    for (let i = 0; i < this.spots.length; i++) {
      sum += this.spots[i].rating;
    }
    return sum / this.spots.length;
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        this.header()
        this.summaryRow()

        if (this.showForm) {
          this.formView()
        }

        if (this.spots.length === 0 && !this.showForm) {
          EmptyState({
            title: '还没有钓点',
            subtitle: '添加常去的钓点，录入渔获时即可一键关联',
            actionText: '新增钓点',
            onAction: () => {
              this.openAdd();
            }
          })
        } else {
          Column({ space: 10 }) {
            ForEach(this.spots, (item: FishingSpot) => {
              SpotCard({
                spot: item,
                selected: false,
                selectable: false,
                onEdit: () => {
                  this.openEdit(item);
                },
                onDelete: () => {
                  this.confirmDelete(item);
                }
              })
            }, (item: FishingSpot) => item.id.toString())
          }
          .width('100%')
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 18, bottom: 30 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .backgroundColor('#EDF4F5')
  }

  @Builder
  header() {
    Row({ space: 10 }) {
      Row() {
        Text('‹')
          .fontSize(26)
          .fontColor('#2F7E86')
      }
      .width(34)
      .height(34)
      .borderRadius(17)
      .backgroundColor('#E8F1F2')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        router.back();
      })

      Column({ space: 2 }) {
        Text('钓点管理')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1E3A43')
        Text('收藏评分与水域信息')
          .fontSize(11)
          .fontColor('#8AA0A6')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button(this.showForm ? '收起' : '新增')
        .fontSize(12)
        .height(32)
        .fontColor(Color.White)
        .backgroundColor('#2F7E86')
        .onClick(() => {
          if (this.showForm) {
            this.showForm = false;
          } else {
            this.openAdd();
          }
        })
    }
    .width('100%')
  }

  @Builder
  summaryRow() {
    Row() {
      Text(`共 ${this.spots.length} 个钓点`)
        .fontSize(11)
        .fontColor('#8AA0A6')
      Blank()
      Text(`平均评分 ${this.averageRating().toFixed(1)}`)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor('#E0A93B')
    }
    .width('100%')
    .padding({ left: 2, right: 2 })
  }

  @Builder
  formView() {
    Column({ space: 12 }) {
      Text(this.editId > 0 ? '编辑钓点' : '新增钓点')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1E3A43')
        .width('100%')

      Column({ space: 6 }) {
        Text('钓点名称')
          .fontSize(11)
          .fontColor('#8AA0A6')
        TextInput({ text: this.nameText, placeholder: '例如：城东水库南岸' })
          .height(44)
          .fontSize(14)
          .fontColor('#1E3A43')
          .placeholderColor('#A9BABF')
          .backgroundColor('#F1F6F7')
          .borderRadius(10)
          .onChange((value: string) => {
            this.nameText = value;
          })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Text('水域类型')
        .fontSize(11)
        .fontColor('#8AA0A6')
        .width('100%')
      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.waterTypes, (item: string) => {
            Text(item)
              .fontSize(12)
              .fontColor(this.waterType === item ? Color.White : '#6C848B')
              .backgroundColor(this.waterType === item ? '#2F7E86' : '#F1F6F7')
              .borderRadius(13)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .onClick(() => {
                this.waterType = item;
              })
          }, (item: string) => item)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')

      Column({ space: 6 }) {
        Text('位置备注')
          .fontSize(11)
          .fontColor('#8AA0A6')
        TextInput({ text: this.locationText, placeholder: '例如：导航至东堤，步行 200 米' })
          .height(44)
          .fontSize(14)
          .fontColor('#1E3A43')
          .placeholderColor('#A9BABF')
          .backgroundColor('#F1F6F7')
          .borderRadius(10)
          .onChange((value: string) => {
            this.locationText = value;
          })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Column({ space: 6 }) {
        Text(`收藏评分 · ${this.rating} 星`)
          .fontSize(11)
          .fontColor('#8AA0A6')
        Row({ space: 6 }) {
          ForEach(this.starList(), (item: number) => {
            Text('★')
              .fontSize(24)
              .fontColor(item <= this.rating ? '#E0A93B' : '#D7E3E6')
              .onClick(() => {
                this.rating = item;
              })
          }, (item: number) => item.toString())
        }
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Row({ space: 12 }) {
        Button('取消')
          .layoutWeight(1)
          .height(44)
          .fontSize(14)
          .fontColor('#2F7E86')
          .backgroundColor('#E8F1F2')
          .borderRadius(22)
          .onClick(() => {
            this.showForm = false;
          })
        Button(this.saving ? '保存中…' : '保存')
          .layoutWeight(1.6)
          .height(44)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#2F7E86')
          .borderRadius(22)
          .enabled(!this.saving)
          .onClick(() => {
            this.save();
          })
      }
      .width('100%')
      .padding({ top: 4 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(18)
  }

  private starList(): number[] {
    const list: number[] = [];
    for (let i = 1; i <= 5; i++) {
      list.push(i);
    }
    return list;
  }
}
