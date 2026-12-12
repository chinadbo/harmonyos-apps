import promptAction from '@ohos.promptAction';
import { GuestDao } from '../db/GuestDao';
import { Guest } from '../model/Guest';
import { SIDE_LABELS, RSVP_LABELS } from '../model/Enums';
import { fmt } from '../util/MoneyUtil';
import { EmptyState } from '../components/EmptyState';

function guestKey(g: Guest): string {
  return g.id.toString() + '|' + g.name + '|' + g.side.toString() + '|' + g.relation +
    '|' + g.rsvp.toString() + '|' + g.companions.toString() + '|' + g.gift.toString() +
    '|' + g.tableId.toString() + '|' + g.phone + '|' + g.note;
}

function numOr(s: string, def: number): number {
  const v: number = Number(s.trim());
  if (Number.isNaN(v) || v < 0) {
    return def;
  }
  return v;
}

function rsvpColor(rsvp: number): string {
  if (rsvp === 1) {
    return '#2E9B5B';
  }
  if (rsvp === 2) {
    return '#8A8A92';
  }
  return '#C98A00';
}

function rsvpBg(rsvp: number): string {
  if (rsvp === 1) {
    return '#E6F6EC';
  }
  if (rsvp === 2) {
    return '#F2F2F5';
  }
  return '#FFF4D6';
}

function sideColor(side: number): string {
  if (side === 1) {
    return '#FF6B8A';
  }
  if (side === 2) {
    return '#B58A2A';
  }
  return '#3D8FBD';
}

function sideBg(side: number): string {
  if (side === 1) {
    return '#FFEFF3';
  }
  if (side === 2) {
    return '#FFF6DE';
  }
  return '#EAF6FD';
}

@Component
export struct GuestView {
  @Prop @Watch('onTickChange') tick: number = 0;
  @State loading: boolean = true;
  @State guests: Guest[] = [];
  @State sideFilter: number = -1;
  @State rsvpFilter: number = -1;
  @State keyword: string = '';
  @State totalCount: number = 0;
  @State yesCount: number = 0;
  @State pendingCount: number = 0;
  @State giftSum: number = 0;

  private dao: GuestDao = new GuestDao();
  private editDialog: CustomDialogController = new CustomDialogController({
    builder: GuestEditDialog({
      draft: new Guest(),
      onSave: (g: Guest): void => {
        this.persistGuest(g);
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    this.refresh();
  }

  onTickChange(propName: string): void {
    this.refresh();
  }

  private async refresh(): Promise<void> {
    try {
      const list: Guest[] = await this.dao.queryAll();
      this.guests = list;
      this.recalc(list);
    } catch (err) {
      console.error('Guest refresh failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '宾客数据加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private recalc(list: Guest[]): void {
    let yes: number = 0;
    let pending: number = 0;
    let gift: number = 0;
    for (let i = 0; i < list.length; i++) {
      const g: Guest = list[i];
      if (g.rsvp === 1) {
        yes++;
      } else if (g.rsvp === 0) {
        pending++;
      }
      gift += g.gift;
    }
    this.totalCount = list.length;
    this.yesCount = yes;
    this.pendingCount = pending;
    this.giftSum = gift;
  }

  private filteredGuests(): Guest[] {
    const kw: string = this.keyword.trim().toLowerCase();
    const result: Guest[] = [];
    for (let i = 0; i < this.guests.length; i++) {
      const g: Guest = this.guests[i];
      if (this.sideFilter >= 0 && g.side !== this.sideFilter) {
        continue;
      }
      if (this.rsvpFilter >= 0 && g.rsvp !== this.rsvpFilter) {
        continue;
      }
      if (kw !== '') {
        const hitName: boolean = g.name.toLowerCase().indexOf(kw) >= 0;
        const hitRelation: boolean = g.relation.toLowerCase().indexOf(kw) >= 0;
        const hitPhone: boolean = g.phone.indexOf(kw) >= 0;
        const hitNote: boolean = g.note.toLowerCase().indexOf(kw) >= 0;
        if (!hitName && !hitRelation && !hitPhone && !hitNote) {
          continue;
        }
      }
      result.push(g);
    }
    return result;
  }

  private openAdd(): void {
    this.editDialog = new CustomDialogController({
      builder: GuestEditDialog({
        draft: new Guest(),
        onSave: (g: Guest): void => {
          this.persistGuest(g);
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.editDialog.open();
  }

  private openEdit(g: Guest): void {
    const draft: Guest = new Guest();
    draft.id = g.id;
    draft.name = g.name;
    draft.side = g.side;
    draft.relation = g.relation;
    draft.rsvp = g.rsvp;
    draft.companions = g.companions;
    draft.gift = g.gift;
    draft.tableId = g.tableId;
    draft.phone = g.phone;
    draft.note = g.note;
    this.editDialog = new CustomDialogController({
      builder: GuestEditDialog({
        draft: draft,
        onSave: (v: Guest): void => {
          this.persistGuest(v);
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.editDialog.open();
  }

  private async persistGuest(g: Guest): Promise<void> {
    try {
      if (g.id > 0) {
        await this.dao.update(g);
        promptAction.showToast({ message: '已保存「' + g.name + '」' });
      } else {
        await this.dao.insert(g);
        promptAction.showToast({ message: '已添加「' + g.name + '」' });
      }
      await this.refresh();
    } catch (err) {
      console.error('save guest failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存宾客失败' });
    }
  }

  private confirmDelete(g: Guest): void {
    AlertDialog.show({
      title: '删除宾客',
      message: '确定删除「' + g.name + '」吗？删除后不可恢复。',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.removeGuest(g.id);
        }
      }
    });
  }

  private async removeGuest(id: number): Promise<void> {
    try {
      await this.dao.delete(id);
      promptAction.showToast({ message: '已删除' });
      await this.refresh();
    } catch (err) {
      console.error('delete guest failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '删除失败' });
    }
  }

  build() {
    Column() {
      Row() {
        Column({ space: 2 }) {
          Text('宾客名单')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2C2C31')
          Text('总人数 ' + this.totalCount.toString() + ' · 已确认 ' + this.yesCount.toString() + ' · 待定 ' + this.pendingCount.toString())
            .fontSize(12)
            .fontColor('#9A9AA2')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Button('+ 添加')
          .type(ButtonType.Capsule)
          .fontSize(13)
          .fontColor(Color.White)
          .backgroundColor('#FF6B8A')
          .height(36)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            this.openAdd();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      Scroll() {
        Column({ space: 10 }) {
          Row() {
            Column({ space: 4 }) {
              Text('总人数').fontSize(11).fontColor('#9A9AA2')
              Text(this.totalCount.toString()).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#2C2C31')
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            Column({ space: 4 }) {
              Text('已确认').fontSize(11).fontColor('#9A9AA2')
              Text(this.yesCount.toString()).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#2E9B5B')
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            Column({ space: 4 }) {
              Text('待定').fontSize(11).fontColor('#9A9AA2')
              Text(this.pendingCount.toString()).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#C98A00')
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            Column({ space: 4 }) {
              Text('份子钱').fontSize(11).fontColor('#9A9AA2')
              Text(fmt(this.giftSum))
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#B58A2A')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
          }
          .width('100%')
          .padding({ top: 14, bottom: 14 })
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({ radius: 12, color: '#14000000', offsetY: 4 })

          TextInput({ placeholder: '搜索姓名 / 关系 / 电话', text: this.keyword })
            .height(42)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .placeholderColor('#A8A8B0')
            .onChange((v: string) => {
              this.keyword = v;
            })

          Row({ space: 8 }) {
            Row() {
              Text('全部').fontSize(12).fontColor(this.sideFilter === -1 ? Color.White : '#6E6E76')
            }
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .backgroundColor(this.sideFilter === -1 ? '#FF6B8A' : Color.White)
            .borderRadius(16)
            .onClick(() => {
              this.sideFilter = -1;
            })
            Row() {
              Text('男方').fontSize(12).fontColor(this.sideFilter === 0 ? Color.White : '#6E6E76')
            }
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .backgroundColor(this.sideFilter === 0 ? '#FF6B8A' : Color.White)
            .borderRadius(16)
            .onClick(() => {
              this.sideFilter = 0;
            })
            Row() {
              Text('女方').fontSize(12).fontColor(this.sideFilter === 1 ? Color.White : '#6E6E76')
            }
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .backgroundColor(this.sideFilter === 1 ? '#FF6B8A' : Color.White)
            .borderRadius(16)
            .onClick(() => {
              this.sideFilter = 1;
            })
            Row() {
              Text('双方').fontSize(12).fontColor(this.sideFilter === 2 ? Color.White : '#6E6E76')
            }
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .backgroundColor(this.sideFilter === 2 ? '#FF6B8A' : Color.White)
            .borderRadius(16)
            .onClick(() => {
              this.sideFilter = 2;
            })
          }
          .width('100%')

          Row({ space: 8 }) {
            Row() {
              Text('全部状态').fontSize(12).fontColor(this.rsvpFilter === -1 ? Color.White : '#6E6E76')
            }
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.rsvpFilter === -1 ? '#55555C' : Color.White)
            .borderRadius(14)
            .onClick(() => {
              this.rsvpFilter = -1;
            })
            Row() {
              Text('出席').fontSize(12).fontColor(this.rsvpFilter === 1 ? Color.White : '#6E6E76')
            }
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.rsvpFilter === 1 ? '#2E9B5B' : Color.White)
            .borderRadius(14)
            .onClick(() => {
              this.rsvpFilter = 1;
            })
            Row() {
              Text('待定').fontSize(12).fontColor(this.rsvpFilter === 0 ? Color.White : '#6E6E76')
            }
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.rsvpFilter === 0 ? '#C98A00' : Color.White)
            .borderRadius(14)
            .onClick(() => {
              this.rsvpFilter = 0;
            })
            Row() {
              Text('缺席').fontSize(12).fontColor(this.rsvpFilter === 2 ? Color.White : '#6E6E76')
            }
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.rsvpFilter === 2 ? '#8A8A92' : Color.White)
            .borderRadius(14)
            .onClick(() => {
              this.rsvpFilter = 2;
            })
          }
          .width('100%')

          if (this.loading) {
            Column({ space: 10 }) {
              LoadingProgress().width(36).height(36).color('#FF6B8A')
              Text('正在加载宾客…').fontSize(12).fontColor('#9A9AA2')
            }
            .width('100%')
            .padding({ top: 60, bottom: 60 })
          } else if (this.guests.length === 0) {
            EmptyState({
              icon: '👥',
              title: '还没有宾客',
              desc: '先把最重要的人加进名单吧',
              actionText: '添加第一位宾客',
              onAction: () => {
                this.openAdd();
              }
            })
          } else if (this.filteredGuests().length === 0) {
            EmptyState({
              icon: '🔍',
              title: '没有匹配的宾客',
              desc: '换个筛选条件或关键词再试试'
            })
          } else {
            ForEach(this.filteredGuests(), (g: Guest) => {
              Column({ space: 6 }) {
                Row({ space: 6 }) {
                  Text(g.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#2C2C31')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .layoutWeight(1)
                  Text(SIDE_LABELS[g.side])
                    .fontSize(10)
                    .fontColor(sideColor(g.side))
                    .backgroundColor(sideBg(g.side))
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .borderRadius(8)
                  Text(RSVP_LABELS[g.rsvp])
                    .fontSize(10)
                    .fontColor(rsvpColor(g.rsvp))
                    .backgroundColor(rsvpBg(g.rsvp))
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .borderRadius(8)
                }
                .width('100%')

                Row({ space: 4 }) {
                  Text(g.relation === '' ? '关系未填写' : g.relation)
                    .fontSize(12)
                    .fontColor('#7A7A82')
                  if (g.companions > 0) {
                    Text('· 同行 ' + g.companions.toString() + ' 人')
                      .fontSize(12)
                      .fontColor('#7A7A82')
                  }
                  if (g.phone !== '') {
                    Text('· ' + g.phone)
                      .fontSize(12)
                      .fontColor('#A0A0A8')
                  }
                }
                .width('100%')

                Row() {
                  Text('份子钱 ' + fmt(g.gift))
                    .fontSize(12)
                    .fontColor('#B58A2A')
                  Blank()
                  Text('编辑')
                    .fontSize(12)
                    .fontColor('#FF6B8A')
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .onClick(() => {
                      this.openEdit(g);
                    })
                  Text('删除')
                    .fontSize(12)
                    .fontColor('#E5484D')
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .onClick(() => {
                      this.confirmDelete(g);
                    })
                }
                .width('100%')
              }
              .width('100%')
              .padding(12)
              .backgroundColor(Color.White)
              .borderRadius(14)
              .shadow({ radius: 10, color: '#10000000', offsetY: 3 })
              .alignItems(HorizontalAlign.Start)
            }, (g: Guest) => guestKey(g))
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 24 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F9')
  }
}

@CustomDialog
struct GuestEditDialog {
  controller: CustomDialogController;
  draft: Guest = new Guest();
  onSave: (g: Guest) => void = () => {
  };
  @State name: string = '';
  @State side: number = 0;
  @State relation: string = '';
  @State rsvp: number = 0;
  @State companions: string = '0';
  @State gift: string = '0';
  @State phone: string = '';
  @State note: string = '';

  aboutToAppear(): void {
    this.name = this.draft.name;
    this.side = this.draft.side;
    this.relation = this.draft.relation;
    this.rsvp = this.draft.rsvp;
    this.companions = this.draft.companions.toString();
    this.gift = this.draft.gift.toString();
    this.phone = this.draft.phone;
    this.note = this.draft.note;
  }

  private submit(): void {
    if (this.name.trim() === '') {
      promptAction.showToast({ message: '请填写宾客姓名' });
      return;
    }
    const g: Guest = new Guest();
    g.id = this.draft.id;
    g.name = this.name.trim();
    g.side = this.side;
    g.relation = this.relation.trim();
    g.rsvp = this.rsvp;
    g.companions = Math.floor(numOr(this.companions, 0));
    g.gift = numOr(this.gift, 0);
    g.tableId = this.draft.tableId;
    g.phone = this.phone.trim();
    g.note = this.note.trim();
    this.onSave(g);
    this.controller.close();
  }

  build() {
    Column({ space: 12 }) {
      Text(this.draft.id > 0 ? '编辑宾客' : '新增宾客')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C2C31')
        .width('100%')

      Scroll() {
        Column({ space: 12 }) {
          Column({ space: 6 }) {
            Text('姓名').fontSize(12).fontColor('#8A8A92').width('100%')
            TextInput({ text: this.name, placeholder: '必填' })
              .height(42)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.name = v;
              })
          }
          .width('100%')

          Row({ space: 12 }) {
            Column({ space: 6 }) {
              Text('所属方').fontSize(12).fontColor('#8A8A92').width('100%')
              Row({ space: 6 }) {
                Text('男方')
                  .fontSize(12)
                  .fontColor(this.side === 0 ? Color.White : '#6E6E76')
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .backgroundColor(this.side === 0 ? '#5BB4E5' : '#F7F3F4')
                  .borderRadius(14)
                  .onClick(() => {
                    this.side = 0;
                  })
                Text('女方')
                  .fontSize(12)
                  .fontColor(this.side === 1 ? Color.White : '#6E6E76')
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .backgroundColor(this.side === 1 ? '#FF6B8A' : '#F7F3F4')
                  .borderRadius(14)
                  .onClick(() => {
                    this.side = 1;
                  })
                Text('双方')
                  .fontSize(12)
                  .fontColor(this.side === 2 ? Color.White : '#6E6E76')
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .backgroundColor(this.side === 2 ? '#C98A00' : '#F7F3F4')
                  .borderRadius(14)
                  .onClick(() => {
                    this.side = 2;
                  })
              }
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('RSVP 状态').fontSize(12).fontColor('#8A8A92').width('100%')
            Row({ space: 6 }) {
              Text('待定')
                .fontSize(12)
                .fontColor(this.rsvp === 0 ? Color.White : '#6E6E76')
                .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                .backgroundColor(this.rsvp === 0 ? '#C98A00' : '#F7F3F4')
                .borderRadius(14)
                .onClick(() => {
                  this.rsvp = 0;
                })
              Text('出席')
                .fontSize(12)
                .fontColor(this.rsvp === 1 ? Color.White : '#6E6E76')
                .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                .backgroundColor(this.rsvp === 1 ? '#2E9B5B' : '#F7F3F4')
                .borderRadius(14)
                .onClick(() => {
                  this.rsvp = 1;
                })
              Text('缺席')
                .fontSize(12)
                .fontColor(this.rsvp === 2 ? Color.White : '#6E6E76')
                .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                .backgroundColor(this.rsvp === 2 ? '#8A8A92' : '#F7F3F4')
                .borderRadius(14)
                .onClick(() => {
                  this.rsvp = 2;
                })
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          Row({ space: 12 }) {
            Column({ space: 6 }) {
              Text('同行人数').fontSize(12).fontColor('#8A8A92').width('100%')
              TextInput({ text: this.companions, placeholder: '0' })
                .type(InputType.Number)
                .height(42)
                .backgroundColor('#F7F3F4')
                .borderRadius(10)
                .onChange((v: string) => {
                  this.companions = v;
                })
            }
            .layoutWeight(1)

            Column({ space: 6 }) {
              Text('份子钱（元）').fontSize(12).fontColor('#8A8A92').width('100%')
              TextInput({ text: this.gift, placeholder: '0' })
                .height(42)
                .backgroundColor('#F7F3F4')
                .borderRadius(10)
                .onChange((v: string) => {
                  this.gift = v;
                })
            }
            .layoutWeight(1)
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('关系').fontSize(12).fontColor('#8A8A92').width('100%')
            TextInput({ text: this.relation, placeholder: '如 大学同学、舅舅' })
              .height(42)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.relation = v;
              })
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('电话').fontSize(12).fontColor('#8A8A92').width('100%')
            TextInput({ text: this.phone, placeholder: '选填' })
              .type(InputType.PhoneNumber)
              .height(42)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.phone = v;
              })
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('备注').fontSize(12).fontColor('#8A8A92').width('100%')
            TextArea({ text: this.note, placeholder: '饮食禁忌、随行小孩等' })
              .height(64)
              .backgroundColor('#F7F3F4')
              .borderRadius(10)
              .onChange((v: string) => {
                this.note = v;
              })
          }
          .width('100%')
        }
        .width('100%')
      }
      .width('100%')
      .constraintSize({ maxHeight: 430 })
      .scrollBar(BarState.Off)

      Row({ space: 12 }) {
        Button('取消')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#F2EAEC')
          .fontColor('#55555C')
          .onClick(() => {
            this.controller.close();
          })
        Button('保存')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#FF6B8A')
          .fontColor(Color.White)
          .onClick(() => {
            this.submit();
          })
      }
      .width('100%')
    }
    .width('90%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(18)
  }
}
