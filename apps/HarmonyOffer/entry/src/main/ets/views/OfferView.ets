import promptAction from '@ohos.promptAction';
import { BusinessError } from '@ohos.base';
import { Offer } from '../model/Offer';
import { Job } from '../model/Job';
import { OfferStatus, OFFER_STATUS_LABELS } from '../model/Enums';
import { OfferDao } from '../db/OfferDao';
import { JobDao } from '../db/JobDao';
import { OfferBarChart, OfferBarItem } from '../components/OfferBarChart';
import { TagChip } from '../components/TagChip';
import { EmptyState } from '../components/EmptyState';
import { Settings } from '../service/Settings';
import { formatWan, annualPackage, annualReal, offerScore, parseNum } from '../util/MoneyUtil';
import { daysLabel } from '../util/TextUtil';
import { todayStr, daysUntil } from '../util/DateUtil';

@Component
export struct OfferView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State offers: Offer[] = [];
  @State jobs: Job[] = [];
  @State jobNames: Record<string, string> = {};
  @State bars: OfferBarItem[] = [];
  @State showAdd: boolean = false;
  @State selJobId: number = 0;
  @State salaryMonth: string = '';
  @State monthsPerYear: string = '13';
  @State bonus: string = '';
  @State stockPerYear: string = '';
  @State city: string = '';
  @State scoreGrowth: string = '5';
  @State scoreStable: string = '5';
  @State deadline: string = '';
  @State note: string = '';
  @State chartLoaded: boolean = false;
  @State bestName: string = '';
  @State bestScore: number = 0;
  @State bestPackage: number = 0;
  @State totalPackage: number = 0;

  private offerDao: OfferDao = new OfferDao();
  private jobDao: JobDao = new JobDao();
  private jobPriority: Record<string, number> = {};

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private nameFrom(names: Record<string, string>, jobId: number): string {
    const name: string | undefined = names['' + jobId];
    if (name !== undefined && name.length > 0) {
      return name;
    }
    return '岗位#' + jobId;
  }

  private priorityFrom(priorities: Record<string, number>, jobId: number): number {
    const p: number | undefined = priorities['' + jobId];
    if (p !== undefined) {
      return p;
    }
    return 2;
  }

  private companyName(jobId: number): string {
    return this.nameFrom(this.jobNames, jobId);
  }

  private offerAnnual(o: Offer): number {
    return annualPackage(o.salaryMonth, o.monthsPerYear, o.bonus, o.stockPerYear);
  }

  private offerReal(o: Offer): number {
    const factor: number = o.cityFactor > 0 ? o.cityFactor : Settings.getCityFactor(o.city);
    return annualReal(o.salaryMonth, o.monthsPerYear, o.bonus, o.stockPerYear, factor);
  }

  private offerScoreOf(o: Offer): number {
    return offerScore(this.offerAnnual(o), o.scoreGrowth, o.scoreStable,
      this.priorityFrom(this.jobPriority, o.jobId));
  }

  private async load(): Promise<void> {
    try {
      this.chartLoaded = false;
      const offers: Offer[] = await this.offerDao.queryAll();
      const jobs: Job[] = await this.jobDao.queryAll();
      const names: Record<string, string> = {};
      const priorities: Record<string, number> = {};
      for (let i = 0; i < jobs.length; i++) {
        names['' + jobs[i].id] = jobs[i].company;
        priorities['' + jobs[i].id] = jobs[i].priority as number;
      }
      this.jobs = jobs;
      this.jobNames = names;
      this.jobPriority = priorities;

      const bars: OfferBarItem[] = [];
      let total: number = 0;
      let bestIdx: number = -1;
      let bestScoreVal: number = -1;
      for (let i = 0; i < offers.length; i++) {
        const o: Offer = offers[i];
        const base: number = o.salaryMonth * o.monthsPerYear;
        const bar: OfferBarItem = {
          company: this.nameFrom(names, o.jobId),
          base: base,
          bonus: o.bonus,
          stock: o.stockPerYear
        };
        bars.push(bar);
        const annual: number = annualPackage(o.salaryMonth, o.monthsPerYear, o.bonus, o.stockPerYear);
        total += annual;
        if (o.status === OfferStatus.PENDING) {
          const s: number = offerScore(annual, o.scoreGrowth, o.scoreStable, this.priorityFrom(priorities, o.jobId));
          if (s > bestScoreVal) {
            bestScoreVal = s;
            bestIdx = i;
          }
        }
      }
      if (bestIdx >= 0) {
        const bo: Offer = offers[bestIdx];
        this.bestName = this.nameFrom(names, bo.jobId);
        this.bestScore = bestScoreVal;
        this.bestPackage = annualPackage(bo.salaryMonth, bo.monthsPerYear, bo.bonus, bo.stockPerYear);
      } else {
        this.bestName = '';
        this.bestScore = 0;
        this.bestPackage = 0;
      }
      this.offers = offers;
      this.bars = bars;
      this.totalPackage = total;
      this.chartLoaded = true;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error('OfferView load failed: ' + err.message);
      this.chartLoaded = true;
    }
  }

  private statusLabel(status: number): string {
    if (status >= 0 && status < OFFER_STATUS_LABELS.length) {
      return OFFER_STATUS_LABELS[status];
    }
    return '待定';
  }

  private statusColor(status: number): string {
    if (status === 1) {
      return '#2E9E6B';
    }
    if (status === 2) {
      return '#E5484D';
    }
    return '#9AA3AD';
  }

  private clampScore(raw: string): number {
    const v: number = Math.round(parseNum(raw, 5));
    if (v < 0) {
      return 0;
    }
    if (v > 10) {
      return 10;
    }
    return v;
  }

  private resetForm(): void {
    this.selJobId = this.jobs.length > 0 ? this.jobs[0].id : 0;
    this.salaryMonth = '';
    this.monthsPerYear = '' + Settings.getDefaultMonths();
    this.bonus = '';
    this.stockPerYear = '';
    this.city = '';
    this.scoreGrowth = '5';
    this.scoreStable = '5';
    this.deadline = '';
    this.note = '';
  }

  private openAdd(): void {
    this.resetForm();
    this.showAdd = true;
  }

  private async saveOffer(): Promise<void> {
    try {
      if (this.selJobId <= 0) {
        promptAction.showToast({ message: '请先选择岗位（可先在「岗位」页添加）' });
        return;
      }
      const salary: number = parseNum(this.salaryMonth, 0);
      if (salary <= 0) {
        promptAction.showToast({ message: '请填写有效的月薪（K）' });
        return;
      }
      const offer: Offer = new Offer();
      offer.jobId = this.selJobId;
      offer.salaryMonth = salary;
      offer.monthsPerYear = Math.max(1, Math.round(parseNum(this.monthsPerYear, Settings.getDefaultMonths())));
      offer.bonus = parseNum(this.bonus, 0);
      offer.stockPerYear = parseNum(this.stockPerYear, 0);
      offer.city = this.city.trim();
      offer.cityFactor = Settings.getCityFactor(offer.city);
      offer.scoreGrowth = this.clampScore(this.scoreGrowth);
      offer.scoreStable = this.clampScore(this.scoreStable);
      offer.deadline = this.deadline.trim();
      offer.status = OfferStatus.PENDING;
      offer.note = this.note.trim();
      const rowId: number = await this.offerDao.insertOffer(offer);
      if (rowId < 0) {
        promptAction.showToast({ message: '保存失败' });
        return;
      }
      promptAction.showToast({ message: '已新增 Offer' });
      this.showAdd = false;
      this.resetForm();
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '保存失败：' + err.message });
    }
  }

  private async setStatus(offer: Offer, status: OfferStatus): Promise<void> {
    try {
      await this.offerDao.updateStatus(offer.id, status);
      promptAction.showToast({ message: status === OfferStatus.ACCEPTED ? '已接受 Offer' : '已拒绝 Offer' });
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '操作失败：' + err.message });
    }
  }

  private confirmDelete(offer: Offer): void {
    AlertDialog.show({
      title: '删除 Offer',
      message: '确定删除「' + this.companyName(offer.jobId) + '」的 Offer 吗？该操作不可恢复。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.doDelete(offer.id);
        }
      }
    });
  }

  private async doDelete(id: number): Promise<void> {
    try {
      await this.offerDao.deleteOffer(id);
      promptAction.showToast({ message: '已删除 Offer' });
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '删除失败：' + err.message });
    }
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 12 }) {
          Row() {
            Column({ space: 4 }) {
              Text('Offer 对比')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2F3542')
              if (this.bestName.length > 0) {
                Text('综合最佳：' + this.bestName + ' · ' + this.bestScore + ' 分 · 年包 ' + formatWan(this.bestPackage))
                  .fontSize(12)
                  .fontColor('#2E9E6B')
              } else {
                Text('暂无待定 Offer')
                  .fontSize(12)
                  .fontColor('#7A828C')
              }
              Text('合计年包 ' + formatWan(this.totalPackage))
                .fontSize(12)
                .fontColor('#7A828C')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Button('+ 新增 Offer')
              .fontSize(13)
              .fontColor('#FFFFFF')
              .backgroundColor('#3B6FB6')
              .height(34)
              .onClick(() => {
                this.openAdd();
              })
          }
          .width('100%')
          .padding({ top: 8 })
          .alignItems(VerticalAlign.Center)

          Column({ space: 8 }) {
            Text('年包构成对比')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2F3542')
            if (this.chartLoaded) {
              OfferBarChart({ items: this.bars })
            } else {
              Column() {
                Text('加载中...')
                  .fontSize(13)
                  .fontColor('#9AA3AD')
              }
              .width('100%')
              .height(220)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .alignItems(HorizontalAlign.Start)

          if (this.offers.length === 0) {
            EmptyState({ icon: '💰', text: '暂无 Offer', hint: '点击「+ 新增 Offer」记录你的 Offer 并对比年包' })
          } else {
            ForEach(this.offers, (o: Offer) => {
              Column({ space: 8 }) {
                Row({ space: 8 }) {
                  Text(this.companyName(o.jobId))
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#2F3542')
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(o.city.length > 0 ? o.city : '城市未填')
                    .fontSize(12)
                    .fontColor('#7A828C')
                  TagChip({
                    text: this.statusLabel(o.status as number),
                    bgColor: this.statusColor(o.status as number)
                  })
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                Row({ space: 10 }) {
                  Text('年包 ' + formatWan(this.offerAnnual(o)))
                    .fontSize(13)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#2E9E6B')
                  Text('折算实际 ' + formatWan(this.offerReal(o)))
                    .fontSize(12)
                    .fontColor('#7A828C')
                  Blank()
                  Text('综合评分 ' + this.offerScoreOf(o))
                    .fontSize(12)
                    .fontColor('#3B6FB6')
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                Row({ space: 10 }) {
                  if (o.deadline.length > 0) {
                    Text('答复截止 ' + o.deadline)
                      .fontSize(12)
                      .fontColor('#4B5563')
                    Text(daysLabel(daysUntil(o.deadline)))
                      .fontSize(12)
                      .fontColor(daysUntil(o.deadline) <= 3 ? '#E5484D' : '#F5A623')
                  } else {
                    Text('无答复截止日')
                      .fontSize(12)
                      .fontColor('#9AA3AD')
                  }
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                if (o.note.length > 0) {
                  Text('备注：' + o.note)
                    .fontSize(12)
                    .fontColor('#4B5563')
                    .width('100%')
                }

                Divider()
                  .color('#ECEFF3')
                  .strokeWidth(1)

                Row({ space: 10 }) {
                  if (o.status === OfferStatus.PENDING) {
                    Text('接受')
                      .fontSize(12)
                      .fontColor('#2E9E6B')
                      .padding({ top: 6, bottom: 6, left: 10, right: 10 })
                      .backgroundColor('#E8F5EE')
                      .borderRadius(8)
                      .onClick(() => {
                        this.setStatus(o, OfferStatus.ACCEPTED);
                      })
                    Text('拒绝')
                      .fontSize(12)
                      .fontColor('#E5484D')
                      .padding({ top: 6, bottom: 6, left: 10, right: 10 })
                      .backgroundColor('#FDECEC')
                      .borderRadius(8)
                      .onClick(() => {
                        this.setStatus(o, OfferStatus.REJECTED);
                      })
                  }
                  Blank()
                  Text('删除')
                    .fontSize(12)
                    .fontColor('#E5484D')
                    .padding({ top: 6, bottom: 6, left: 10, right: 10 })
                    .backgroundColor('#FDECEC')
                    .borderRadius(8)
                    .onClick(() => {
                      this.confirmDelete(o);
                    })
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
              }
              .width('100%')
              .padding(14)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
            }, (o: Offer) => o.id + '_' + o.jobId + '_' + o.salaryMonth + '_' + o.monthsPerYear + '_' + o.bonus +
              '_' + o.stockPerYear + '_' + o.city + '_' + o.cityFactor + '_' + o.scoreGrowth + '_' + o.scoreStable +
              '_' + o.deadline + '_' + o.status + '_' + o.note)
          }
        }
        .width('100%')
        .padding(16)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F7FA')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      if (this.showAdd) {
        Column() {
          Scroll() {
            Column({ space: 10 }) {
              Row() {
                Text('新增 Offer')
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2F3542')
                Blank()
                Text('✕')
                  .fontSize(16)
                  .fontColor('#9AA3AD')
                  .onClick(() => {
                    this.showAdd = false;
                  })
              }
              .width('100%')

              Text('选择岗位')
                .fontSize(12)
                .fontColor('#7A828C')
                .width('100%')
              if (this.jobs.length === 0) {
                Text('暂无岗位，请先在「岗位」页添加')
                  .fontSize(12)
                  .fontColor('#E5484D')
                  .width('100%')
              } else {
                Scroll() {
                  Row({ space: 8 }) {
                    ForEach(this.jobs, (job: Job) => {
                      Text(job.company)
                        .fontSize(12)
                        .fontColor(this.selJobId === job.id ? '#FFFFFF' : '#4B5563')
                        .backgroundColor(this.selJobId === job.id ? '#3B6FB6' : '#ECEFF3')
                        .padding({ top: 6, bottom: 6, left: 12, right: 12 })
                        .borderRadius(14)
                        .onClick(() => {
                          this.selJobId = job.id;
                        })
                    }, (job: Job) => '' + job.id)
                  }
                }
                .scrollable(ScrollDirection.Horizontal)
                .scrollBar(BarState.Off)
                .width('100%')
              }

              Row({ space: 8 }) {
                TextInput({ placeholder: '月薪(K)', text: this.salaryMonth })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.salaryMonth = value;
                  })
                TextInput({ placeholder: '薪数', text: this.monthsPerYear })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.monthsPerYear = value;
                  })
              }
              .width('100%')

              Row({ space: 8 }) {
                TextInput({ placeholder: '奖金/签字费(K)', text: this.bonus })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.bonus = value;
                  })
                TextInput({ placeholder: '股票年化(K)', text: this.stockPerYear })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.stockPerYear = value;
                  })
              }
              .width('100%')

              TextInput({ placeholder: '工作城市', text: this.city })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.city = value;
                })

              Row({ space: 8 }) {
                TextInput({ placeholder: '成长 0-10', text: this.scoreGrowth })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.scoreGrowth = value;
                  })
                TextInput({ placeholder: '稳定 0-10', text: this.scoreStable })
                  .type(InputType.Number)
                  .height(42)
                  .fontSize(14)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(8)
                  .layoutWeight(1)
                  .onChange((value: string) => {
                    this.scoreStable = value;
                  })
              }
              .width('100%')

              TextInput({ placeholder: '答复截止日 YYYY-MM-DD', text: this.deadline })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.deadline = value;
                })

              TextInput({ placeholder: '备注（可选）', text: this.note })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.note = value;
                })

              Row({ space: 10 }) {
                Button('取消')
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(14)
                  .fontColor('#4B5563')
                  .backgroundColor('#ECEFF3')
                  .onClick(() => {
                    this.showAdd = false;
                  })
                Button('保存')
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#3B6FB6')
                  .onClick(() => {
                    this.saveOffer();
                  })
              }
              .width('100%')
              .margin({ top: 6 })
            }
            .width('100%')
            .padding(16)
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
          .constraintSize({ maxHeight: '85%' })
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .height('100%')
        .padding(20)
        .backgroundColor('rgba(0, 0, 0, 0.45)')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }
}
