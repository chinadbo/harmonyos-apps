import promptAction from '@ohos.promptAction';
import { Property } from '../model/Property';
import { Room } from '../model/Room';
import { RoomStatus, PROPERTY_TYPES, ROOM_STATUS_LABELS } from '../model/Enums';
import { PropertyDao } from '../db/PropertyDao';
import { RoomDao } from '../db/RoomDao';
import { LeaseDao } from '../db/LeaseDao';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';
import { formatMoney, parseNum } from '../util/MoneyUtil';
import { daysBetween, todayStr } from '../util/DateUtil';

interface RoomLeaseInfo {
  roomId: number;
  tenant: string;
  endDate: string;
  daysLeft: number;
}

@Component
export struct PropertyView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State properties: Property[] = [];
  @State rooms: Room[] = [];
  @State expandedId: number = -1;
  @State showAddProperty: boolean = false;
  @State showAddRoom: boolean = false;
  @State newRoomPropertyId: number = 0;
  @State pName: string = '';
  @State pAddress: string = '';
  @State pType: string = '住宅';
  @State pNote: string = '';
  @State rName: string = '';
  @State rArea: string = '';
  @State rRent: string = '';
  @State leaseInfos: RoomLeaseInfo[] = [];

  onRefresh(): void {
    this.load();
  }

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.properties = await PropertyDao.queryAll();
      this.rooms = await RoomDao.queryAll();
      const infos: RoomLeaseInfo[] = [];
      for (let i = 0; i < this.rooms.length; i++) {
        const room = this.rooms[i];
        if (room.status === RoomStatus.RENTED) {
          const lease = await LeaseDao.queryActiveByRoom(room.id);
          if (lease !== null) {
            const info: RoomLeaseInfo = {
              roomId: room.id,
              tenant: lease.tenant,
              endDate: lease.endDate,
              daysLeft: daysBetween(todayStr(), lease.endDate)
            };
            infos.push(info);
          }
        }
      }
      this.leaseInfos = infos;
    } catch (e) {
      promptAction.showToast({ message: '房源加载失败' });
    }
  }

  private roomsOf(propertyId: number): Room[] {
    const list: Room[] = [];
    for (let i = 0; i < this.rooms.length; i++) {
      if (this.rooms[i].propertyId === propertyId) {
        list.push(this.rooms[i]);
      }
    }
    return list;
  }

  private roomCount(propertyId: number): number {
    return this.roomsOf(propertyId).length;
  }

  private leaseOf(roomId: number): RoomLeaseInfo | null {
    for (let i = 0; i < this.leaseInfos.length; i++) {
      if (this.leaseInfos[i].roomId === roomId) {
        return this.leaseInfos[i];
      }
    }
    return null;
  }

  private leaseText(roomId: number): string {
    const info = this.leaseOf(roomId);
    if (info === null) {
      return '';
    }
    if (info.daysLeft < 0) {
      return '租客：' + info.tenant + ' · 已到期';
    }
    return '租客：' + info.tenant + ' · 剩余 ' + info.daysLeft + ' 天';
  }

  private hasLease(roomId: number): boolean {
    return this.leaseOf(roomId) !== null;
  }

  private toggleExpand(p: Property): void {
    if (this.expandedId === p.id) {
      this.expandedId = -1;
    } else {
      this.expandedId = p.id;
    }
  }

  private openAddProperty(): void {
    this.pName = '';
    this.pAddress = '';
    this.pType = PROPERTY_TYPES[0];
    this.pNote = '';
    this.showAddProperty = true;
  }

  private openAddRoom(propertyId: number): void {
    this.newRoomPropertyId = propertyId;
    this.rName = '';
    this.rArea = '';
    this.rRent = '';
    this.showAddRoom = true;
  }

  private async saveProperty(): Promise<void> {
    try {
      if (this.pName.trim().length === 0) {
        promptAction.showToast({ message: '请输入房源名称' });
        return;
      }
      const p = new Property(0, this.pName.trim(), this.pAddress.trim(), this.pType, this.pNote.trim());
      await PropertyDao.insertProperty(p);
      this.showAddProperty = false;
      promptAction.showToast({ message: '房源已添加' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '保存房源失败' });
    }
  }

  private async saveRoom(): Promise<void> {
    try {
      if (this.rName.trim().length === 0) {
        promptAction.showToast({ message: '请输入房间名称' });
        return;
      }
      const area = parseNum(this.rArea, 0);
      const rent = parseNum(this.rRent, 0);
      const r = new Room(0, this.newRoomPropertyId, this.rName.trim(), area, rent, RoomStatus.VACANT, '');
      await RoomDao.insertRoom(r);
      this.showAddRoom = false;
      promptAction.showToast({ message: '房间已添加' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '保存房间失败' });
    }
  }

  private requestDeleteProperty(p: Property): void {
    if (this.roomCount(p.id) > 0) {
      promptAction.showToast({ message: '该房源下还有房间，请先删除房间' });
      return;
    }
    AlertDialog.show({
      title: '删除房源',
      message: '确定删除「' + p.name + '」吗？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.doDeleteProperty(p.id);
        }
      }
    });
  }

  private async doDeleteProperty(id: number): Promise<void> {
    try {
      await PropertyDao.deleteProperty(id);
      if (this.expandedId === id) {
        this.expandedId = -1;
      }
      promptAction.showToast({ message: '房源已删除' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '删除房源失败' });
    }
  }

  private requestDeleteRoom(r: Room): void {
    AlertDialog.show({
      title: '删除房间',
      message: '确定删除房间「' + r.name + '」吗？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          this.doDeleteRoom(r.id);
        }
      }
    });
  }

  private async doDeleteRoom(id: number): Promise<void> {
    try {
      await RoomDao.deleteRoom(id);
      promptAction.showToast({ message: '房间已删除' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '删除房间失败' });
    }
  }

  @Builder
  roomCard(r: Room) {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        Text(r.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1B1F24')
        TagChip({
          text: ROOM_STATUS_LABELS[r.status],
          bgColor: r.status === RoomStatus.RENTED ? '#E7F5EE' : '#EEF2F7',
          fgColor: r.status === RoomStatus.RENTED ? '#2E9E6B' : '#7A828C'
        })
        Blank()
        Text(formatMoney(r.rent) + '/月')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#3B6FB6')
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row({ space: 8 }) {
        Text(r.area + ' m²')
          .fontSize(12)
          .fontColor('#7A828C')
        if (this.hasLease(r.id)) {
          Text(this.leaseText(r.id))
            .fontSize(12)
            .fontColor('#7A828C')
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        Blank()
        Text('删除')
          .fontSize(12)
          .fontColor('#E5484D')
          .padding({ top: 2, bottom: 2, left: 6, right: 6 })
          .onClick(() => {
            this.requestDeleteRoom(r);
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#F7F8FA')
    .borderRadius(8)
  }

  @Builder
  propertyOverlay() {
    Column() {
      Column({ space: 12 }) {
        Text('新增房源')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')
        TextInput({ placeholder: '房源名称，如 阳光小区3号楼', text: this.pName })
          .onChange((v: string) => {
            this.pName = v;
          })
        TextInput({ placeholder: '地址', text: this.pAddress })
          .onChange((v: string) => {
            this.pAddress = v;
          })
        TextInput({ placeholder: '备注（可选）', text: this.pNote })
          .onChange((v: string) => {
            this.pNote = v;
          })
        Row({ space: 8 }) {
          ForEach(PROPERTY_TYPES, (t: string) => {
            Text(t)
              .fontSize(13)
              .fontColor(this.pType === t ? '#FFFFFF' : '#3B6FB6')
              .backgroundColor(this.pType === t ? '#3B6FB6' : '#EEF2F7')
              .padding({ top: 6, bottom: 6, left: 12, right: 12 })
              .borderRadius(14)
              .onClick(() => {
                this.pType = t;
              })
          }, (t: string) => 'ptype_' + t)
        }
        .width('100%')
        Row({ space: 10 }) {
          Button('取消')
            .layoutWeight(1)
            .backgroundColor('#E8EBF0')
            .fontColor('#1B1F24')
            .onClick(() => {
              this.showAddProperty = false;
            })
          Button('保存')
            .layoutWeight(1)
            .backgroundColor('#3B6FB6')
            .fontColor('#FFFFFF')
            .onClick(() => {
              this.saveProperty();
            })
        }
        .width('100%')
      }
      .width('90%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  roomOverlay() {
    Column() {
      Column({ space: 12 }) {
        Text('新增房间')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')
        TextInput({ placeholder: '房间名称，如 主卧 / A', text: this.rName })
          .onChange((v: string) => {
            this.rName = v;
          })
        TextInput({ placeholder: '面积（m²）', text: this.rArea })
          .type(InputType.Number)
          .onChange((v: string) => {
            this.rArea = v;
          })
        TextInput({ placeholder: '月租（元）', text: this.rRent })
          .type(InputType.Number)
          .onChange((v: string) => {
            this.rRent = v;
          })
        Row({ space: 10 }) {
          Button('取消')
            .layoutWeight(1)
            .backgroundColor('#E8EBF0')
            .fontColor('#1B1F24')
            .onClick(() => {
              this.showAddRoom = false;
            })
          Button('保存')
            .layoutWeight(1)
            .backgroundColor('#3B6FB6')
            .fontColor('#FFFFFF')
            .onClick(() => {
              this.saveRoom();
            })
        }
        .width('100%')
      }
      .width('90%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#80000000')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 10 }) {
          Row() {
            Text('房源')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
              .layoutWeight(1)
            Button('+ 新增房源')
              .fontSize(13)
              .height(32)
              .backgroundColor('#3B6FB6')
              .fontColor('#FFFFFF')
              .onClick(() => {
                this.openAddProperty();
              })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          if (this.properties.length === 0) {
            Column() {
              EmptyState({ icon: '🏠', text: '还没有房源', hint: '点击右上角「新增房源」开始管理' })
            }
            .width('100%')
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
          } else {
            ForEach(this.properties, (p: Property) => {
              Column({ space: 10 }) {
                Row({ space: 8 }) {
                  Column({ space: 4 }) {
                    Text(p.name)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#1B1F24')
                    if (p.address.length > 0) {
                      Text(p.address)
                        .fontSize(12)
                        .fontColor('#7A828C')
                    }
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  TagChip({ text: p.type, bgColor: '#EEF2F7', fgColor: '#3B6FB6' })
                  Text(this.roomCount(p.id) + ' 间')
                    .fontSize(12)
                    .fontColor('#7A828C')
                  Text(this.expandedId === p.id ? '▾' : '▸')
                    .fontSize(14)
                    .fontColor('#7A828C')
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.toggleExpand(p);
                })

                if (this.expandedId === p.id) {
                  Row()
                    .width('100%')
                    .height(1)
                    .backgroundColor('#E8EBF0')

                  if (this.roomsOf(p.id).length === 0) {
                    Text('暂无房间，点击下方按钮添加')
                      .fontSize(12)
                      .fontColor('#9AA3AD')
                      .width('100%')
                  } else {
                    ForEach(this.roomsOf(p.id), (r: Room) => {
                      this.roomCard(r)
                    }, (r: Room) => 'room_' + r.id)
                  }

                  Row({ space: 10 }) {
                    Text('+ 房间')
                      .fontSize(13)
                      .fontColor('#3B6FB6')
                      .padding({ top: 4, bottom: 4, left: 8, right: 8 })
                      .backgroundColor('#EEF2F7')
                      .borderRadius(12)
                      .onClick(() => {
                        this.openAddRoom(p.id);
                      })
                    Blank()
                    Text('删除房源')
                      .fontSize(13)
                      .fontColor('#E5484D')
                      .padding({ top: 4, bottom: 4, left: 8, right: 8 })
                      .onClick(() => {
                        this.requestDeleteProperty(p);
                      })
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)
                }
              }
              .width('100%')
              .padding(14)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
            }, (p: Property) => 'prop_' + p.id)
          }
        }
        .width('100%')
        .padding(14)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F6F8')
      .align(Alignment.Top)

      if (this.showAddProperty) {
        this.propertyOverlay()
      }

      if (this.showAddRoom) {
        this.roomOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }
}
