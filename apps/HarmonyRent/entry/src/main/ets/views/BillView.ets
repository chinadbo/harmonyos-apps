import promptAction from '@ohos.promptAction';
import pasteboard from '@ohos.pasteboard';
import { Bill } from '../model/Bill';
import { Lease } from '../model/Lease';
import { Room } from '../model/Room';
import { BillDao } from '../db/BillDao';
import { LeaseDao } from '../db/LeaseDao';
import { RoomDao } from '../db/RoomDao';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';
import { formatMoney } from '../util/MoneyUtil';
import { formatMonth, daysBetween, todayStr } from '../util/DateUtil';

const FILTER_LABELS: string[] = ['全部', '未收', '已收', '逾期'];

@Component
export struct BillView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State bills: Bill[] = [];
  @State filter: number = 0;
  @State leases: Lease[] = [];
  @State rooms: Room[] = [];

  onRefresh(): void {
    this.load();
  }

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.bills = await BillDao.queryAll();
      this.leases = await LeaseDao.queryAll();
      this.rooms = await RoomDao.queryAll();
    } catch (e) {
      promptAction.showToast({ message: '账单加载失败' });
    }
  }

  private isOverdue(bill: Bill): boolean {
    return bill.paid === 0 && bill.dueDate.length > 0 && bill.dueDate < todayStr();
  }

  private filtered(): Bill[] {
    const out: Bill[] = [];
    for (let i = 0; i < this.bills.length; i++) {
      const b = this.bills[i];
      let keep = false;
      if (this.filter === 0) {
        keep = true;
      } else if (this.filter === 1) {
        keep = b.paid === 0;
      } else if (this.filter === 2) {
        keep = b.paid === 1;
      } else if (this.filter === 3) {
        keep = this.isOverdue(b);
      }
      if (keep) {
        out.push(b);
      }
    }
    return out;
  }

  private countBy(filter: number): number {
    let n = 0;
    for (let i = 0; i < this.bills.length; i++) {
      const b = this.bills[i];
      if (filter === 0) {
        n++;
      } else if (filter === 1 && b.paid === 0) {
        n++;
      } else if (filter === 2 && b.paid === 1) {
        n++;
      } else if (filter === 3 && this.isOverdue(b)) {
        n++;
      }
    }
    return n;
  }

  private totalDue(): number {
    const list = this.filtered();
    let total = 0;
    for (let i = 0; i < list.length; i++) {
      total += list[i].amount;
    }
    return total;
  }

  private totalPaid(): number {
    const list = this.filtered();
    let total = 0;
    for (let i = 0; i < list.length; i++) {
      if (list[i].paid === 1) {
        total += list[i].amount;
      }
    }
    return total;
  }

  private leaseOf(leaseId: number): Lease | null {
    for (let i = 0; i < this.leases.length; i++) {
      if (this.leases[i].id === leaseId) {
        return this.leases[i];
      }
    }
    return null;
  }

  private tenantOf(bill: Bill): string {
    const lease = this.leaseOf(bill.leaseId);
    return lease === null ? '租约#' + bill.leaseId : lease.tenant;
  }

  private roomOf(bill: Bill): string {
    const lease = this.leaseOf(bill.leaseId);
    if (lease === null) {
      return '';
    }
    for (let i = 0; i < this.rooms.length; i++) {
      if (this.rooms[i].id === lease.roomId) {
        return this.rooms[i].name;
      }
    }
    return '';
  }

  private overdueDays(bill: Bill): number {
    const d = daysBetween(bill.dueDate, todayStr());
    return d < 0 ? 0 : d;
  }

  private async markPaid(bill: Bill): Promise<void> {
    try {
      await BillDao.markPaid(bill.id, todayStr());
      promptAction.showToast({ message: '已标记为已收' });
      await this.load();
    } catch (e) {
      promptAction.showToast({ message: '操作失败' });
    }
  }

  private async remind(bill: Bill): Promise<void> {
    try {
      const text = this.tenantOf(bill) + ' 您好：' + formatMonth(bill.period) + ' 房租 '
        + formatMoney(bill.amount) + ' 元，应付日为 ' + bill.dueDate + '，请及时缴纳，谢谢！';
      const data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text);
      await pasteboard.getSystemPasteboard().setData(data);
      promptAction.showToast({ message: '催缴文案已复制' });
    } catch (e) {
      promptAction.showToast({ message: '复制失败' });
    }
  }

  @Builder
  summaryBar() {
    Row({ space: 8 }) {
      Column({ space: 2 }) {
        Text('应收')
          .fontSize(12)
          .fontColor('#7A828C')
        Text(formatMoney(this.totalDue()))
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#3B6FB6')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Column({ space: 2 }) {
        Text('已收')
          .fontSize(12)
          .fontColor('#7A828C')
        Text(formatMoney(this.totalPaid()))
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2E9E6B')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Column({ space: 2 }) {
        Text('欠收')
          .fontSize(12)
          .fontColor('#7A828C')
        Text(formatMoney(this.totalDue() - this.totalPaid()))
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#E5484D')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  @Builder
  billCard(bill: Bill) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(formatMonth(bill.period))
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B1F24')
            TagChip({
              text: this.isOverdue(bill) ? ('逾期 ' + this.overdueDays(bill) + ' 天') : (bill.paid === 1 ? '已收' : '未收'),
              bgColor: bill.paid === 1 ? '#E7F5EE' : (this.isOverdue(bill) ? '#FCE8E8' : '#EEF2F7'),
              fgColor: bill.paid === 1 ? '#2E9E6B' : (this.isOverdue(bill) ? '#E5484D' : '#7A828C')
            })
          }
          Text(this.tenantOf(bill) + (this.roomOf(bill).length > 0 ? ' · ' + this.roomOf(bill) : ''))
            .fontSize(13)
            .fontColor('#7A828C')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Column({ space: 4 }) {
          Text(formatMoney(bill.amount))
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
          Text('应付 ' + bill.dueDate)
            .fontSize(12)
            .fontColor('#7A828C')
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (bill.paid === 0) {
        Row({ space: 8 }) {
          Blank()
          Text('催缴')
            .fontSize(12)
            .fontColor('#3B6FB6')
            .padding({ top: 5, bottom: 5, left: 12, right: 12 })
            .backgroundColor('#EEF2F7')
            .borderRadius(12)
            .onClick(() => {
              this.remind(bill);
            })
          Text('标记已收')
            .fontSize(12)
            .fontColor('#FFFFFF')
            .padding({ top: 5, bottom: 5, left: 12, right: 12 })
            .backgroundColor('#2E9E6B')
            .borderRadius(12)
            .onClick(() => {
              this.markPaid(bill);
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      } else {
        Text('收款日 ' + bill.paidDate)
          .fontSize(12)
          .fontColor('#9AA3AD')
          .width('100%')
          .textAlign(TextAlign.End)
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .border({
      width: { left: 4 },
      color: bill.paid === 1 ? '#2E9E6B' : (this.isOverdue(bill) ? '#E5484D' : '#E8EBF0')
    })
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('账单')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')

        Scroll() {
          Row({ space: 8 }) {
            ForEach(FILTER_LABELS, (label: string, index: number) => {
              Text(label + ' ' + this.countBy(index))
                .fontSize(13)
                .fontColor(this.filter === index ? '#FFFFFF' : '#3B6FB6')
                .backgroundColor(this.filter === index ? '#3B6FB6' : '#EEF2F7')
                .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                .borderRadius(14)
                .onClick(() => {
                  this.filter = index;
                })
            }, (label: string, index: number) => 'bf_' + index)
          }
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')

        this.summaryBar()

        if (this.filtered().length === 0) {
          Column() {
            EmptyState({ icon: '💰', text: '暂无账单', hint: '生成租约账单后会显示在这里' })
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
        } else {
          ForEach(this.filtered(), (bill: Bill) => {
            this.billCard(bill)
          }, (bill: Bill) => 'bill_' + bill.id)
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
  }
}
