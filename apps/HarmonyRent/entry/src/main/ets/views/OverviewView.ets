import promptAction from '@ohos.promptAction';
import { Bill } from '../model/Bill';
import { Lease } from '../model/Lease';
import { Room } from '../model/Room';
import { RepairStatus, RoomStatus } from '../model/Enums';
import { BillDao } from '../db/BillDao';
import { LeaseDao } from '../db/LeaseDao';
import { RoomDao } from '../db/RoomDao';
import { RepairDao } from '../db/RepairDao';
import { MeterDao } from '../db/MeterDao';
import { StatCard } from '../components/StatCard';
import { RentBarChart } from '../components/RentBarChart';
import { EmptyState } from '../components/EmptyState';
import { formatMoney } from '../util/MoneyUtil';
import { addMonths, daysBetween, todayStr } from '../util/DateUtil';

@Component
export struct OverviewView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State dueTotal: number = 0;
  @State paidTotal: number = 0;
  @State overdueCount: number = 0;
  @State expiringList: Lease[] = [];
  @State repairPending: number = 0;
  @State meterTodo: number = 0;
  @State barMonths: string[] = [];
  @State barDue: number[] = [];
  @State barPaid: number[] = [];
  @State overdueBills: Bill[] = [];
  @State roomList: Room[] = [];
  @State leaseList: Lease[] = [];
  @State chartKeys: number[] = [1];

  onRefresh(): void {
    this.load();
  }

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      const today = todayStr();
      const period = today.substring(0, 7);

      const cur = await BillDao.sumByMonth(period);
      this.dueTotal = cur.due;
      this.paidTotal = cur.paid;

      const overdue = await BillDao.queryOverdue();
      this.overdueCount = overdue.length;
      this.overdueBills = overdue.slice(0, 3);

      this.expiringList = await LeaseDao.queryExpiring(30);
      this.repairPending = await RepairDao.countByStatus(RepairStatus.PENDING);

      const rooms = await RoomDao.queryAll();
      this.roomList = rooms;
      this.leaseList = await LeaseDao.queryAll();

      const meters = await MeterDao.queryByPeriod(period);
      const doneRoomIds: number[] = [];
      for (let i = 0; i < meters.length; i++) {
        if (doneRoomIds.indexOf(meters[i].roomId) < 0) {
          doneRoomIds.push(meters[i].roomId);
        }
      }
      let todo = 0;
      for (let i = 0; i < rooms.length; i++) {
        if (rooms[i].status === RoomStatus.RENTED && doneRoomIds.indexOf(rooms[i].id) < 0) {
          todo++;
        }
      }
      this.meterTodo = todo;

      const months: string[] = [];
      const dueArr: number[] = [];
      const paidArr: number[] = [];
      for (let i = 5; i >= 0; i--) {
        const p = addMonths(today, -i).substring(0, 7);
        months.push(p);
        const s = await BillDao.sumByMonth(p);
        dueArr.push(s.due);
        paidArr.push(s.paid);
      }
      this.barMonths = months;
      this.barDue = dueArr;
      this.barPaid = paidArr;
      this.chartKeys = [this.chartKeys[0] + 1];
    } catch (e) {
      promptAction.showToast({ message: '概览数据加载失败' });
    }
  }

  private roomName(roomId: number): string {
    for (let i = 0; i < this.roomList.length; i++) {
      if (this.roomList[i].id === roomId) {
        return this.roomList[i].name;
      }
    }
    return '未知房间';
  }

  private leaseTenant(leaseId: number): string {
    for (let i = 0; i < this.leaseList.length; i++) {
      if (this.leaseList[i].id === leaseId) {
        return this.leaseList[i].tenant;
      }
    }
    return '';
  }

  private leaseRoomName(leaseId: number): string {
    for (let i = 0; i < this.leaseList.length; i++) {
      if (this.leaseList[i].id === leaseId) {
        return this.roomName(this.leaseList[i].roomId);
      }
    }
    return '';
  }

  private remainDays(lease: Lease): number {
    const d = daysBetween(todayStr(), lease.endDate);
    return d < 0 ? 0 : d;
  }

  private overdueDays(bill: Bill): number {
    const d = daysBetween(bill.dueDate, todayStr());
    return d < 0 ? 0 : d;
  }

  @Builder
  sectionTitle(title: string) {
    Text(title)
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
      .fontColor('#1B1F24')
      .width('100%')
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        Row() {
          Column({ space: 4 }) {
            Text('租房管家')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
            Text(todayStr())
              .fontSize(12)
              .fontColor('#7A828C')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')

        Row({ space: 10 }) {
          StatCard({
            label: '本月应收',
            value: formatMoney(this.dueTotal, false),
            unit: '元',
            accent: '#3B6FB6'
          })
          StatCard({
            label: '本月已收',
            value: formatMoney(this.paidTotal, false),
            unit: '元',
            accent: '#2E9E6B'
          })
          StatCard({
            label: '逾期笔数',
            value: '' + this.overdueCount,
            unit: '笔',
            accent: '#E5484D'
          })
        }
        .width('100%')

        Column({ space: 8 }) {
          Text('近 6 个月收支')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
            .width('100%')
          ForEach(this.chartKeys, (key: number) => {
            RentBarChart({
              months: this.barMonths,
              dueValues: this.barDue,
              paidValues: this.barPaid
            })
          }, (key: number) => 'chart_' + key)
        }
        .width('100%')
        .padding(14)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)

        Column({ space: 8 }) {
          this.sectionTitle('即将到期租约（30 天内）')
          if (this.expiringList.length === 0) {
            EmptyState({ icon: '✅', text: '近 30 天没有到期的租约' })
          } else {
            ForEach(this.expiringList, (lease: Lease) => {
              Row({ space: 8 }) {
                Column({ space: 4 }) {
                  Row({ space: 6 }) {
                    Text(this.roomName(lease.roomId))
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#1B1F24')
                    Text(lease.tenant)
                      .fontSize(13)
                      .fontColor('#7A828C')
                  }
                  Text('到期日：' + lease.endDate)
                    .fontSize(12)
                    .fontColor('#7A828C')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Text('剩余 ' + this.remainDays(lease) + ' 天')
                  .fontSize(12)
                  .fontColor('#F5A623')
                  .fontWeight(FontWeight.Medium)
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .border({ width: { left: 4 }, color: '#F5A623' })
            }, (lease: Lease) => 'exp_' + lease.id)
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: 8 }) {
          Row() {
            Text('待处理维修')
              .fontSize(14)
              .fontColor('#1B1F24')
              .layoutWeight(1)
            Text('' + this.repairPending)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.repairPending > 0 ? '#E5484D' : '#2E9E6B')
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)

          Row() {
            Text('本月待抄表')
              .fontSize(14)
              .fontColor('#1B1F24')
              .layoutWeight(1)
            Text('' + this.meterTodo)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.meterTodo > 0 ? '#F5A623' : '#2E9E6B')
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
        }
        .width('100%')

        Column({ space: 8 }) {
          this.sectionTitle('逾期提醒 Top3')
          if (this.overdueBills.length === 0) {
            EmptyState({ icon: '👍', text: '暂无逾期账单' })
          } else {
            ForEach(this.overdueBills, (bill: Bill) => {
              Row({ space: 8 }) {
                Column({ space: 4 }) {
                  Text(this.leaseRoomName(bill.leaseId) + ' · ' + this.leaseTenant(bill.leaseId))
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#1B1F24')
                  Text('账期 ' + bill.period + ' · 应付日 ' + bill.dueDate)
                    .fontSize(12)
                    .fontColor('#7A828C')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Column({ space: 4 }) {
                  Text(formatMoney(bill.amount))
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#E5484D')
                  Text('逾期 ' + this.overdueDays(bill) + ' 天')
                    .fontSize(12)
                    .fontColor('#E5484D')
                }
                .alignItems(HorizontalAlign.End)
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .border({ width: { left: 4 }, color: '#E5484D' })
            }, (bill: Bill) => 'od_' + bill.id)
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(14)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
    .align(Alignment.Top)
  }
}
