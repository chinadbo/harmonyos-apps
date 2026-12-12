import promptAction from '@ohos.promptAction';
import { TableDao } from '../db/TableDao';
import { GuestDao } from '../db/GuestDao';
import { SeatTable } from '../model/SeatTable';
import { Guest } from '../model/Guest';
import { TABLE_KIND_LABELS } from '../model/Enums';
import { EmptyState } from '../components/EmptyState';

class RectInfo {
  id: number = 0;
  x: number = 0;
  y: number = 0;
  w: number = 0;
  h: number = 0;
}

class PickItem {
  id: number = 0;
  name: string = '';
  seated: number = 0;
  capacity: number = 0;
}

function tableKey(t: SeatTable, seated: number): string {
  return t.id.toString() + '|' + t.name + '|' + t.capacity.toString() + '|' + t.kind.toString() + '|' + seated.toString();
}

function memberKey(g: Guest): string {
  return g.id.toString() + '|' + g.name + '|' + g.companions.toString() + '|' + g.rsvp.toString();
}

function unseatedKey(g: Guest): string {
  return g.id.toString() + '|' + g.name + '|' + g.companions.toString() + '|' + g.rsvp.toString() + '|' + g.side.toString();
}

function kindColor(kind: number): string {
  if (kind === 0) {
    return '#B58A2A';
  }
  if (kind === 1) {
    return '#FF6B8A';
  }
  if (kind === 2) {
    return '#3D8FBD';
  }
  return '#8E8FFA';
}

@Component
export struct SeatView {
  @Prop @Watch('onTickChange') tick: number = 0;
  @State loading: boolean = true;
  @State tables: SeatTable[] = [];
  @State guests: Guest[] = [];
  @State dragGuestId: number = -1;
  @State dragDx: number = 0;
  @State dragDy: number = 0;

  private tableRects: RectInfo[] = [];
  private guestRects: RectInfo[] = [];
  private dragStart: RectInfo | null = null;
  private tableDao: TableDao = new TableDao();
  private guestDao: GuestDao = new GuestDao();
  private detailDialog: CustomDialogController = new CustomDialogController({
    builder: TableDetailDialog({
      table: new SeatTable(),
      members: [],
      onRemove: (guestId: number): void => {
        this.removeFromTable(guestId);
      },
      onDelete: (tableId: number): void => {
        this.confirmDeleteTable(tableId);
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });
  private pickerDialog: CustomDialogController = new CustomDialogController({
    builder: TablePickerDialog({
      guestName: '',
      items: [],
      onPick: (tableId: number): void => {
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });
  private addDialog: CustomDialogController = new CustomDialogController({
    builder: TableEditDialog({
      onCreate: (t: SeatTable): void => {
        this.createTable(t);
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
      const tables: SeatTable[] = await this.tableDao.queryAll();
      const guests: Guest[] = await this.guestDao.queryAll();
      this.tables = tables;
      this.guests = guests;
    } catch (err) {
      console.error('Seat refresh failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '座位数据加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private seatedGuests(tableId: number): Guest[] {
    const list: Guest[] = [];
    for (let i = 0; i < this.guests.length; i++) {
      if (this.guests[i].tableId === tableId) {
        list.push(this.guests[i]);
      }
    }
    return list;
  }

  private seatedCount(tableId: number): number {
    let count: number = 0;
    for (let i = 0; i < this.guests.length; i++) {
      if (this.guests[i].tableId === tableId) {
        count++;
      }
    }
    return count;
  }

  private unseatedGuests(): Guest[] {
    const list: Guest[] = [];
    for (let i = 0; i < this.guests.length; i++) {
      if (this.guests[i].tableId < 0) {
        list.push(this.guests[i]);
      }
    }
    return list;
  }

  private totalSeated(): number {
    let count: number = 0;
    for (let i = 0; i < this.guests.length; i++) {
      if (this.guests[i].tableId >= 0) {
        count++;
      }
    }
    return count;
  }

  private findTable(id: number): SeatTable | null {
    for (let i = 0; i < this.tables.length; i++) {
      if (this.tables[i].id === id) {
        return this.tables[i];
      }
    }
    return null;
  }

  private tableExists(id: number): boolean {
    return this.findTable(id) !== null;
  }

  private findRect(list: RectInfo[], id: number): RectInfo | null {
    for (let i = 0; i < list.length; i++) {
      if (list[i].id === id) {
        return list[i];
      }
    }
    return null;
  }

  private resetDrag(): void {
    this.dragGuestId = -1;
    this.dragDx = 0;
    this.dragDy = 0;
    this.dragStart = null;
  }

  private captureDragStart(guestId: number): void {
    const found: RectInfo | null = this.findRect(this.guestRects, guestId);
    if (found === null) {
      this.dragStart = null;
      return;
    }
    const copy: RectInfo = new RectInfo();
    copy.id = found.id;
    copy.x = found.x;
    copy.y = found.y;
    copy.w = found.w;
    copy.h = found.h;
    this.dragStart = copy;
  }

  private handleDrop(guestId: number, dx: number, dy: number): void {
    const start: RectInfo | null = this.dragStart;
    let targetId: number = -1;
    if (start !== null) {
      const fx: number = start.x + start.w / 2 + dx;
      const fy: number = start.y + start.h / 2 + dy;
      for (let i = 0; i < this.tableRects.length; i++) {
        const r: RectInfo = this.tableRects[i];
        if (!this.tableExists(r.id)) {
          continue;
        }
        if (fx >= r.x && fx <= r.x + r.w && fy >= r.y && fy <= r.y + r.h) {
          targetId = r.id;
          break;
        }
      }
    }
    animateTo({ duration: 220, curve: Curve.EaseOut }, () => {
      this.dragDx = 0;
      this.dragDy = 0;
      this.dragGuestId = -1;
    });
    this.dragStart = null;
    if (targetId < 0) {
      return;
    }
    const table: SeatTable | null = this.findTable(targetId);
    if (table === null) {
      return;
    }
    if (this.seatedCount(targetId) >= table.capacity) {
      promptAction.showToast({ message: '「' + table.name + '」已坐满，换一桌吧' });
      return;
    }
    this.assignGuest(guestId, targetId);
  }

  private async assignGuest(guestId: number, tableId: number): Promise<void> {
    if (guestId < 0 || tableId < 0) {
      return;
    }
    const table: SeatTable | null = this.findTable(tableId);
    if (table === null) {
      return;
    }
    if (this.seatedCount(tableId) >= table.capacity) {
      promptAction.showToast({ message: '「' + table.name + '」已坐满' });
      return;
    }
    try {
      await this.guestDao.updateTableId(guestId, tableId);
      promptAction.showToast({ message: '已安排到「' + table.name + '」' });
      await this.refresh();
    } catch (err) {
      console.error('assign guest failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '入座失败' });
    }
  }

  private openPickFor(guest: Guest): void {
    this.resetDrag();
    const items: PickItem[] = [];
    for (let i = 0; i < this.tables.length; i++) {
      const t: SeatTable = this.tables[i];
      const item: PickItem = new PickItem();
      item.id = t.id;
      item.name = t.name;
      item.seated = this.seatedCount(t.id);
      item.capacity = t.capacity;
      items.push(item);
    }
    this.pickerDialog = new CustomDialogController({
      builder: TablePickerDialog({
        guestName: guest.name,
        items: items,
        onPick: (tableId: number): void => {
          this.assignGuest(guest.id, tableId);
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.pickerDialog.open();
  }

  private openTableDetail(t: SeatTable): void {
    this.detailDialog = new CustomDialogController({
      builder: TableDetailDialog({
        table: t,
        members: this.seatedGuests(t.id),
        onRemove: (guestId: number): void => {
          this.removeFromTable(guestId);
        },
        onDelete: (tableId: number): void => {
          this.confirmDeleteTable(tableId);
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.detailDialog.open();
  }

  private async removeFromTable(guestId: number): Promise<void> {
    try {
      await this.guestDao.updateTableId(guestId, -1);
      promptAction.showToast({ message: '已移出座位' });
      await this.refresh();
    } catch (err) {
      console.error('remove from table failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '移出失败' });
    }
  }

  private confirmDeleteTable(tableId: number): void {
    const table: SeatTable | null = this.findTable(tableId);
    const name: string = table === null ? '该桌位' : table.name;
    AlertDialog.show({
      title: '删除桌位',
      message: '删除「' + name + '」后，桌上宾客会回到未入座区。',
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
          this.deleteTable(tableId);
        }
      }
    });
  }

  private async deleteTable(tableId: number): Promise<void> {
    try {
      await this.guestDao.unassignTable(tableId);
      await this.tableDao.delete(tableId);
      promptAction.showToast({ message: '桌位已删除' });
      await this.refresh();
    } catch (err) {
      console.error('delete table failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '删除桌位失败' });
    }
  }

  private openAddTable(): void {
    this.addDialog = new CustomDialogController({
      builder: TableEditDialog({
        onCreate: (t: SeatTable): void => {
          this.createTable(t);
        }
      }),
      autoCancel: true,
      alignment: DialogAlignment.Center
    });
    this.addDialog.open();
  }

  private async createTable(t: SeatTable): Promise<void> {
    try {
      await this.tableDao.insert(t);
      promptAction.showToast({ message: '已添加「' + t.name + '」' });
      await this.refresh();
    } catch (err) {
      console.error('create table failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '添加桌位失败' });
    }
  }

  build() {
    Column() {
      Row() {
        Column({ space: 2 }) {
          Text('座位安排')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2C2C31')
          Text('桌位 ' + this.tables.length.toString() + ' · 已入座 ' + this.totalSeated().toString() +
            ' · 未入座 ' + this.unseatedGuests().length.toString())
            .fontSize(12)
            .fontColor('#9A9AA2')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Button('+ 桌位')
          .type(ButtonType.Capsule)
          .fontSize(13)
          .fontColor(Color.White)
          .backgroundColor('#FF6B8A')
          .height(36)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            this.openAddTable();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      Scroll() {
        Column({ space: 12 }) {
          if (this.loading) {
            Column({ space: 10 }) {
              LoadingProgress().width(36).height(36).color('#FF6B8A')
              Text('正在加载座位…').fontSize(12).fontColor('#9A9AA2')
            }
            .width('100%')
            .padding({ top: 60, bottom: 60 })
          } else {
            Row() {
              Text('桌位')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor('#2C2C31')
              Text('  点击查看 / 移出')
                .fontSize(11)
                .fontColor('#A0A0A8')
              Blank()
              Text('+ 新增')
                .fontSize(12)
                .fontColor('#FF6B8A')
                .onClick(() => {
                  this.openAddTable();
                })
            }
            .width('100%')
            .padding({ left: 4, right: 4 })

            if (this.tables.length === 0) {
              EmptyState({
                icon: '🪑',
                title: '还没有桌位',
                desc: '先添加婚宴桌位，再把宾客安排入座',
                actionText: '新增桌位',
                onAction: () => {
                  this.openAddTable();
                }
              })
            } else {
              Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                ForEach(this.tables, (t: SeatTable) => {
                  Column({ space: 6 }) {
                    Row({ space: 4 }) {
                      Text(t.name)
                        .fontSize(15)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#2C2C31')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .layoutWeight(1)
                      Text(TABLE_KIND_LABELS[t.kind])
                        .fontSize(9)
                        .fontColor(kindColor(t.kind))
                        .backgroundColor('#F7F3F4')
                        .padding({ left: 7, right: 7, top: 2, bottom: 2 })
                        .borderRadius(7)
                    }
                    .width('100%')

                    Row() {
                      Text(this.seatedCount(t.id).toString())
                        .fontSize(24)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(this.seatedCount(t.id) >= t.capacity ? '#E5484D' : '#2C2C31')
                      Text(' / ' + t.capacity.toString() + ' 位')
                        .fontSize(12)
                        .fontColor('#9A9AA2')
                      Blank()
                      if (this.seatedCount(t.id) >= t.capacity) {
                        Text('已满')
                          .fontSize(9)
                          .fontColor(Color.White)
                          .backgroundColor('#E5484D')
                          .padding({ left: 7, right: 7, top: 2, bottom: 2 })
                          .borderRadius(7)
                      }
                    }
                    .width('100%')

                    Progress({
                      value: this.seatedCount(t.id),
                      total: t.capacity > 0 ? t.capacity : 1,
                      type: ProgressType.Linear
                    })
                      .width('100%')
                      .height(5)
                      .color(this.seatedCount(t.id) >= t.capacity ? '#E5484D' : '#FFB3C6')
                      .backgroundColor('#F3E9EC')
                      .style({ strokeWidth: 5 })
                  }
                  .width('48%')
                  .padding(12)
                  .margin({ bottom: 12 })
                  .backgroundColor(Color.White)
                  .borderRadius(14)
                  .shadow({ radius: 10, color: '#10000000', offsetY: 3 })
                  .onClick(() => {
                    this.openTableDetail(t);
                  })
                  .onAreaChange((oldArea: Area, newArea: Area) => {
                    this.tableRects = this.tableRects.filter((r: RectInfo) => r.id !== t.id);
                    const rect: RectInfo = new RectInfo();
                    rect.id = t.id;
                    rect.x = newArea.globalPosition.x as number;
                    rect.y = newArea.globalPosition.y as number;
                    rect.w = newArea.width as number;
                    rect.h = newArea.height as number;
                    this.tableRects.push(rect);
                  })
                }, (t: SeatTable) => tableKey(t, this.seatedCount(t.id)))

                Column({ space: 4 }) {
                  Text('＋').fontSize(22).fontColor('#C9A3AE')
                  Text('新增桌位').fontSize(11).fontColor('#C9A3AE')
                }
                .width('48%')
                .padding({ top: 22, bottom: 22 })
                .margin({ bottom: 12 })
                .backgroundColor('#FFF3F6')
                .borderRadius(14)
                .border({ width: 1, color: '#F7D9E1', style: BorderStyle.Dashed })
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  this.openAddTable();
                })
              }
              .width('100%')
            }

            Row() {
              Text('未入座宾客')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor('#2C2C31')
              Text('  ' + this.unseatedGuests().length.toString() + ' 位')
                .fontSize(11)
                .fontColor('#9A9AA2')
              Blank()
              Text('长按可选择桌位')
                .fontSize(11)
                .fontColor('#A0A0A8')
            }
            .width('100%')
            .padding({ left: 4, right: 4, top: 4 })

            Text('拖动宾客卡片到桌位即可入座，桌位已满会自动弹回')
              .fontSize(11)
              .fontColor('#A0A0A8')
              .width('100%')
              .padding({ left: 4 })

            if (this.guests.length === 0) {
              EmptyState({
                icon: '👥',
                title: '还没有宾客',
                desc: '先到「宾客」页添加名单，再来安排座位'
              })
            } else if (this.unseatedGuests().length === 0) {
              Column({ space: 6 }) {
                Text('🎉').fontSize(30)
                Text('所有宾客都已入座')
                  .fontSize(13)
                  .fontColor('#7A7A82')
              }
              .width('100%')
              .padding({ top: 24, bottom: 24 })
              .backgroundColor(Color.White)
              .borderRadius(14)
            } else {
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.unseatedGuests(), (g: Guest) => {
                  Row({ space: 6 }) {
                    Text(g.name)
                      .fontSize(13)
                      .fontColor('#2C2C31')
                      .maxLines(1)
                    if (g.companions > 0) {
                      Text('+' + g.companions.toString())
                        .fontSize(10)
                        .fontColor('#8A6A74')
                        .backgroundColor('#FFF0F4')
                        .padding({ left: 6, right: 6, top: 1, bottom: 1 })
                        .borderRadius(6)
                    }
                    if (g.rsvp === 2) {
                      Text('缺席')
                        .fontSize(9)
                        .fontColor('#9A9AA2')
                        .backgroundColor('#F2F2F5')
                        .padding({ left: 6, right: 6, top: 1, bottom: 1 })
                        .borderRadius(6)
                    }
                  }
                  .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                  .margin({ right: 8, bottom: 8 })
                  .backgroundColor(Color.White)
                  .borderRadius(16)
                  .border({ width: 1, color: this.dragGuestId === g.id ? '#FF6B8A' : '#F5D5DD' })
                  .shadow({
                    radius: this.dragGuestId === g.id ? 18 : 4,
                    color: this.dragGuestId === g.id ? '#40FF6B8A' : '#0D000000',
                    offsetY: 3
                  })
                  .translate({
                    x: this.dragGuestId === g.id ? this.dragDx : 0,
                    y: this.dragGuestId === g.id ? this.dragDy : 0
                  })
                  .zIndex(this.dragGuestId === g.id ? 100 : 1)
                  .onAreaChange((oldArea: Area, newArea: Area) => {
                    this.guestRects = this.guestRects.filter((r: RectInfo) => r.id !== g.id);
                    const rect: RectInfo = new RectInfo();
                    rect.id = g.id;
                    rect.x = newArea.globalPosition.x as number;
                    rect.y = newArea.globalPosition.y as number;
                    rect.w = newArea.width as number;
                    rect.h = newArea.height as number;
                    this.guestRects.push(rect);
                  })
                  .gesture(
                    GestureGroup(GestureMode.Exclusive,
                      PanGesture({ fingers: 1, distance: 8 })
                        .onActionStart(() => {
                          this.dragGuestId = g.id;
                          this.dragDx = 0;
                          this.dragDy = 0;
                          this.captureDragStart(g.id);
                        })
                        .onActionUpdate((event: GestureEvent) => {
                          this.dragDx = event.offsetX;
                          this.dragDy = event.offsetY;
                        })
                        .onActionEnd((event: GestureEvent) => {
                          this.handleDrop(g.id, event.offsetX, event.offsetY);
                        }),
                      LongPressGesture({ fingers: 1, repeat: false, duration: 500 })
                        .onAction(() => {
                          this.openPickFor(g);
                        })
                    )
                  )
                }, (g: Guest) => unseatedKey(g))
              }
              .width('100%')
            }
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
struct TableDetailDialog {
  controller: CustomDialogController;
  table: SeatTable = new SeatTable();
  members: Guest[] = [];
  onRemove: (guestId: number) => void = () => {
  };
  onDelete: (tableId: number) => void = () => {
  };

  build() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Text(this.table.name)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2C2C31')
          .layoutWeight(1)
        Text(TABLE_KIND_LABELS[this.table.kind])
          .fontSize(10)
          .fontColor('#8A6A74')
          .backgroundColor('#FFEFF3')
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(8)
        Text(this.members.length.toString() + '/' + this.table.capacity.toString())
          .fontSize(12)
          .fontColor('#9A9AA2')
      }
      .width('100%')

      if (this.members.length === 0) {
        Text('这一桌还没有安排宾客')
          .fontSize(12)
          .fontColor('#A0A0A8')
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 24, bottom: 24 })
      } else {
        Scroll() {
          Column() {
            ForEach(this.members, (g: Guest) => {
              Row({ space: 8 }) {
                Text(g.name)
                  .fontSize(14)
                  .fontColor('#2C2C31')
                  .layoutWeight(1)
                if (g.companions > 0) {
                  Text('同行 ' + g.companions.toString() + ' 人')
                    .fontSize(10)
                    .fontColor('#9A9AA2')
                }
                Text('移出')
                  .fontSize(12)
                  .fontColor('#E5484D')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .onClick(() => {
                    this.onRemove(g.id);
                    this.controller.close();
                  })
              }
              .width('100%')
              .padding({ top: 10, bottom: 10 })
              Divider().color('#F5EEF0').width('100%')
            }, (g: Guest) => memberKey(g))
          }
          .width('100%')
        }
        .width('100%')
        .constraintSize({ maxHeight: 280 })
        .scrollBar(BarState.Off)
      }

      Row({ space: 12 }) {
        Button('删除桌位')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#FDEDEE')
          .fontColor('#E5484D')
          .onClick(() => {
            this.onDelete(this.table.id);
            this.controller.close();
          })
        Button('关闭')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#F2EAEC')
          .fontColor('#55555C')
          .onClick(() => {
            this.controller.close();
          })
      }
      .width('100%')
    }
    .width('86%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(18)
  }
}

@CustomDialog
struct TablePickerDialog {
  controller: CustomDialogController;
  guestName: string = '';
  items: PickItem[] = [];
  onPick: (tableId: number) => void = () => {
  };

  build() {
    Column({ space: 12 }) {
      Text('为「' + this.guestName + '」选择桌位')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C2C31')
        .width('100%')

      if (this.items.length === 0) {
        Text('还没有桌位，先去新增桌位吧')
          .fontSize(12)
          .fontColor('#A0A0A8')
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 20, bottom: 20 })
      } else {
        Scroll() {
          Column() {
            ForEach(this.items, (item: PickItem) => {
              Row({ space: 8 }) {
                Text(item.name)
                  .fontSize(14)
                  .fontColor('#2C2C31')
                  .layoutWeight(1)
                Text(item.seated.toString() + '/' + item.capacity.toString())
                  .fontSize(12)
                  .fontColor(item.seated >= item.capacity ? '#E5484D' : '#9A9AA2')
                if (item.seated >= item.capacity) {
                  Text('已满')
                    .fontSize(9)
                    .fontColor(Color.White)
                    .backgroundColor('#E5484D')
                    .padding({ left: 6, right: 6, top: 1, bottom: 1 })
                    .borderRadius(6)
                }
              }
              .width('100%')
              .padding({ top: 12, bottom: 12, left: 4, right: 4 })
              .onClick(() => {
                if (item.seated >= item.capacity) {
                  promptAction.showToast({ message: '「' + item.name + '」已坐满' });
                  return;
                }
                this.onPick(item.id);
                this.controller.close();
              })
              Divider().color('#F5EEF0').width('100%')
            }, (item: PickItem) => item.id.toString() + '|' + item.seated.toString())
          }
          .width('100%')
        }
        .width('100%')
        .constraintSize({ maxHeight: 300 })
        .scrollBar(BarState.Off)
      }

      Button('取消')
        .type(ButtonType.Capsule)
        .width('100%')
        .height(40)
        .backgroundColor('#F2EAEC')
        .fontColor('#55555C')
        .onClick(() => {
          this.controller.close();
        })
    }
    .width('86%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(18)
  }
}

@CustomDialog
struct TableEditDialog {
  controller: CustomDialogController;
  onCreate: (t: SeatTable) => void = () => {
  };
  @State name: string = '';
  @State capacity: string = '10';
  @State kind: number = 0;

  private submit(): void {
    if (this.name.trim() === '') {
      promptAction.showToast({ message: '请填写桌位名称' });
      return;
    }
    const capacity: number = Number(this.capacity.trim());
    if (Number.isNaN(capacity) || capacity < 1) {
      promptAction.showToast({ message: '请输入有效的座位数' });
      return;
    }
    const t: SeatTable = new SeatTable();
    t.name = this.name.trim();
    t.capacity = Math.floor(capacity);
    t.kind = this.kind;
    this.onCreate(t);
    this.controller.close();
  }

  build() {
    Column({ space: 12 }) {
      Text('新增桌位')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C2C31')
        .width('100%')

      Column({ space: 6 }) {
        Text('桌位名称').fontSize(12).fontColor('#8A8A92').width('100%')
        TextInput({ text: this.name, placeholder: '如 A1 桌、主桌' })
          .height(42)
          .backgroundColor('#F7F3F4')
          .borderRadius(10)
          .onChange((v: string) => {
            this.name = v;
          })
      }
      .width('100%')

      Column({ space: 6 }) {
        Text('座位数').fontSize(12).fontColor('#8A8A92').width('100%')
        TextInput({ text: this.capacity, placeholder: '10' })
          .type(InputType.Number)
          .height(42)
          .backgroundColor('#F7F3F4')
          .borderRadius(10)
          .onChange((v: string) => {
            this.capacity = v;
          })
      }
      .width('100%')

      Column({ space: 6 }) {
        Text('桌位类型').fontSize(12).fontColor('#8A8A92').width('100%')
        Row({ space: 8 }) {
          ForEach(TABLE_KIND_LABELS, (label: string, index: number) => {
            Text(label)
              .fontSize(12)
              .fontColor(this.kind === index ? Color.White : '#6E6E76')
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .backgroundColor(this.kind === index ? '#FF6B8A' : '#F7F3F4')
              .borderRadius(13)
              .onClick(() => {
                this.kind = index;
              })
          }, (label: string, index: number) => index.toString())
        }
        .width('100%')
      }
      .width('100%')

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
        Button('添加')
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
