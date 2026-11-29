import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { ReadingCard } from '../components/ReadingCard';
import { LineChart } from '../components/LineChart';
import { StatTile } from '../components/StatTile';
import { SegmentBar } from '../components/SegmentBar';
import { EmptyHint } from '../components/EmptyHint';
import { BpService } from '../service/BpService';
import { SugarService } from '../service/SugarService';
import { WeightService } from '../service/WeightService';
import {
  TrendService,
  TrendType,
  TrendData,
  TrendSeries,
  TrendStats,
  LevelDistribution,
  TodayCounts
} from '../service/TrendService';
import { BpGrader, GradeResult } from '../service/BpGrader';
import { RemindService } from '../service/RemindService';
import { BpRecord } from '../model/BpRecord';
import { SugarRecord, sugarPhaseLabel, isSugarInRange } from '../model/SugarRecord';
import { WeightRecord, kgToDisplay, weightUnitLabel } from '../model/WeightRecord';
import { DateUtil } from '../common/DateUtil';
import { Theme } from '../common/Theme';

interface HistoryRow {
  id: number;
  main: string;
  sub: string;
  timeText: string;
  color: string;
}

interface HistoryGroup {
  key: string;
  title: string;
  rows: HistoryRow[];
}

function createEmptyTrend(): TrendData {
  const series: TrendSeries = {
    labels: [],
    series1: [],
    series2: [],
    unit: 'mmHg',
    name1: '收缩压',
    name2: '舒张压'
  };
  const stats: TrendStats = {
    count: 0,
    avg1: 0,
    avg2: 0,
    min1: 0,
    max1: 0,
    min2: 0,
    max2: 0,
    controlRate: 0,
    hasControl: false,
    hasSecond: true
  };
  const data: TrendData = { series: series, stats: stats };
  return data;
}

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @StorageProp('streakDays') streakDays: number = 0;
  @StorageProp('todayRecorded') todayRecorded: number = 0;

  @State hasBp: boolean = false;
  @State bpSys: number = 0;
  @State bpDia: number = 0;
  @State bpHr: number = 0;
  @State bpLevelLabel: string = '';
  @State bpLevelColor: string = '#4CAF50';
  @State bpAdvice: string = '';
  @State bpMeasureText: string = '';

  @State todayBp: number = 0;
  @State todaySugar: number = 0;
  @State todayWeight: number = 0;

  @State trendType: number = 0;
  @State trendDays: number = 7;
  @State trend: TrendData = createEmptyTrend();
  @State weightUnit: string = 'kg';

  @State distLabels: string[] = [];
  @State distCounts: number[] = [];
  @State distColors: string[] = [];

  @State histType: number = 0;
  @State histGroups: HistoryGroup[] = [];
  @State histEmpty: boolean = true;

  private pageShownOnce: boolean = false;

  aboutToAppear(): void {
    this.reloadAll();
  }

  onPageShow(): void {
    if (this.pageShownOnce) {
      this.reloadAll();
    } else {
      this.pageShownOnce = true;
    }
  }

  private async reloadAll(): Promise<void> {
    try {
      await this.loadDashboard();
      await this.loadTrend();
      await this.loadHistory();
    } catch (err) {
      const e = err as Error;
      console.error(`[Index] reloadAll failed: ${e.message}`);
    }
  }

  private async loadDashboard(): Promise<void> {
    try {
      const latest: BpRecord | null = await BpService.latest();
      if (latest !== null) {
        const grade: GradeResult = BpGrader.grade(latest.systolic, latest.diastolic);
        this.hasBp = true;
        this.bpSys = latest.systolic;
        this.bpDia = latest.diastolic;
        this.bpHr = latest.heartRate;
        this.bpLevelLabel = grade.label;
        this.bpLevelColor = grade.color;
        this.bpAdvice = grade.advice;
        this.bpMeasureText = DateUtil.formatDateTime(latest.measureTime);
      } else {
        this.hasBp = false;
      }
      const counts: TodayCounts = await TrendService.getTodayCounts();
      this.todayBp = counts.bp;
      this.todaySugar = counts.sugar;
      this.todayWeight = counts.weight;
      const streak: number = await TrendService.getStreakDays();
      AppStorage.SetOrCreate('streakDays', streak);
      AppStorage.SetOrCreate('todayRecorded', counts.total > 0 ? 1 : 0);
      await this.loadDistribution();
    } catch (err) {
      const e = err as Error;
      console.error(`[Index] loadDashboard failed: ${e.message}`);
    }
  }

  private async loadDistribution(): Promise<void> {
    try {
      const dist: LevelDistribution[] = await TrendService.getLevelDistribution(7);
      const labels: string[] = [];
      const counts: number[] = [];
      const colors: string[] = [];
      for (let i = 0; i < dist.length; i++) {
        labels.push(dist[i].label);
        counts.push(dist[i].count);
        colors.push(dist[i].color);
      }
      this.distLabels = labels;
      this.distCounts = counts;
      this.distColors = colors;
    } catch (err) {
      const e = err as Error;
      console.error(`[Index] loadDistribution failed: ${e.message}`);
    }
  }

  private async loadTrend(): Promise<void> {
    try {
      this.weightUnit = await RemindService.getWeightUnit();
      const data: TrendData = await TrendService.getTrend(this.trendType, this.trendDays, this.weightUnit);
      this.trend = data;
    } catch (err) {
      const e = err as Error;
      console.error(`[Index] loadTrend failed: ${e.message}`);
    }
  }

  private async loadHistory(): Promise<void> {
    try {
      let groups: HistoryGroup[] = [];
      if (this.histType === TrendType.BP) {
        groups = await this.buildBpHistory();
      } else if (this.histType === TrendType.SUGAR) {
        groups = await this.buildSugarHistory();
      } else {
        groups = await this.buildWeightHistory();
      }
      this.histGroups = groups;
      this.histEmpty = groups.length === 0;
    } catch (err) {
      const e = err as Error;
      console.error(`[Index] loadHistory failed: ${e.message}`);
      this.histGroups = [];
      this.histEmpty = true;
    }
  }

  private async buildBpHistory(): Promise<HistoryGroup[]> {
    try {
      const records: BpRecord[] = await BpService.listAll();
      const groups: HistoryGroup[] = [];
      for (let i = 0; i < records.length; i++) {
        const r: BpRecord = records[i];
        const key: string = DateUtil.dayKey(r.measureTime);
        if (groups.length === 0 || groups[groups.length - 1].key !== key) {
          const group: HistoryGroup = { key: key, title: DateUtil.friendlyDay(r.measureTime), rows: [] };
          groups.push(group);
        }
        const grade: GradeResult = BpGrader.grade(r.systolic, r.diastolic);
        const hr: string = r.heartRate > 0 ? `心率 ${r.heartRate}` : '未记录心率';
        const sub: string = r.note.length > 0 ? `${grade.label} · ${hr} · ${r.note}` : `${grade.label} · ${hr}`;
        const row: HistoryRow = {
          id: r.id,
          main: `${r.systolic}/${r.diastolic} mmHg`,
          sub: sub,
          timeText: DateUtil.formatTime(r.measureTime),
          color: grade.color
        };
        groups[groups.length - 1].rows.push(row);
      }
      return groups;
    } catch (err) {
      const e = err as Error;
      console.error(`[Index] buildBpHistory failed: ${e.message}`);
      throw e;
    }
  }

  private async buildSugarHistory(): Promise<HistoryGroup[]> {
    try {
      const records: SugarRecord[] = await SugarService.listAll();
      const groups: HistoryGroup[] = [];
      for (let i = 0; i < records.length; i++) {
        const r: SugarRecord = records[i];
        const key: string = DateUtil.dayKey(r.measureTime);
        if (groups.length === 0 || groups[groups.length - 1].key !== key) {
          const group: HistoryGroup = { key: key, title: DateUtil.friendlyDay(r.measureTime), rows: [] };
          groups.push(group);
        }
        const inRange: boolean = isSugarInRange(r.value, r.phase);
        const status: string = inRange ? '参考范围内' : '超出参考范围';
        const sub: string = r.note.length > 0
          ? `${sugarPhaseLabel(r.phase)} · ${status} · ${r.note}`
          : `${sugarPhaseLabel(r.phase)} · ${status}`;
        const row: HistoryRow = {
          id: r.id,
          main: `${r.value} mmol/L`,
          sub: sub,
          timeText: DateUtil.formatTime(r.measureTime),
          color: inRange ? Theme.success : Theme.warning
        };
        groups[groups.length - 1].rows.push(row);
      }
      return groups;
    } catch (err) {
      const e = err as Error;
      console.error(`[Index] buildSugarHistory failed: ${e.message}`);
      throw e;
    }
  }

  private async buildWeightHistory(): Promise<HistoryGroup[]> {
    try {
      const records: WeightRecord[] = await WeightService.listAll();
      const groups: HistoryGroup[] = [];
      for (let i = 0; i < records.length; i++) {
        const r: WeightRecord = records[i];
        const key: string = DateUtil.dayKey(r.measureTime);
        if (groups.length === 0 || groups[groups.length - 1].key !== key) {
          const group: HistoryGroup = { key: key, title: DateUtil.friendlyDay(r.measureTime), rows: [] };
          groups.push(group);
        }
        const unit: string = weightUnitLabel(this.weightUnit);
        const row: HistoryRow = {
          id: r.id,
          main: `${kgToDisplay(r.value, this.weightUnit)} ${unit}`,
          sub: r.note.length > 0 ? r.note : '体重记录',
          timeText: DateUtil.formatTime(r.measureTime),
          color: Theme.weightColor
        };
        groups[groups.length - 1].rows.push(row);
      }
      return groups;
    } catch (err) {
      const e = err as Error;
      console.error(`[Index] buildWeightHistory failed: ${e.message}`);
      throw e;
    }
  }

  private onTabChange(index: number): void {
    if (index === 0) {
      this.loadDashboard();
    } else if (index === 1) {
      this.loadTrend();
    } else if (index === 2) {
      this.loadHistory();
    }
  }

  private setTrendType(type: number): void {
    if (this.trendType === type) {
      return;
    }
    this.trendType = type;
    this.loadTrend();
  }

  private setTrendDays(days: number): void {
    if (this.trendDays === days) {
      return;
    }
    this.trendDays = days;
    this.loadTrend();
  }

  private setHistType(type: number): void {
    if (this.histType === type) {
      return;
    }
    this.histType = type;
    this.loadHistory();
  }

  private navigate(url: string): void {
    router.pushUrl({ url: url }).catch((err: Error) => {
      console.error(`[Index] navigate failed: ${err.message}`);
      promptAction.showToast({ message: '页面打开失败' });
    });
  }

  private confirmDelete(row: HistoryRow): void {
    AlertDialog.show({
      title: '删除记录',
      message: '确定删除这条记录吗？删除后不可恢复。',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: Theme.danger,
        action: () => {
          this.deleteRow(row);
        }
      }
    });
  }

  private async deleteRow(row: HistoryRow): Promise<void> {
    try {
      if (this.histType === TrendType.BP) {
        await BpService.deleteById(row.id);
      } else if (this.histType === TrendType.SUGAR) {
        await SugarService.deleteById(row.id);
      } else {
        await WeightService.deleteById(row.id);
      }
      promptAction.showToast({ message: '已删除' });
      await this.loadHistory();
      await this.loadDashboard();
      await this.loadTrend();
    } catch (err) {
      const e = err as Error;
      console.error(`[Index] deleteRow failed: ${e.message}`);
      promptAction.showToast({ message: '删除失败，请重试' });
    }
  }

  private greeting(): string {
    const hour: number = new Date().getHours();
    if (hour < 6) {
      return '夜深了';
    }
    if (hour < 12) {
      return '早上好';
    }
    if (hour < 18) {
      return '下午好';
    }
    return '晚上好';
  }

  private todayTotal(): number {
    return this.todayBp + this.todaySugar + this.todayWeight;
  }

  private todaySummaryText(): string {
    const total: number = this.todayTotal();
    if (total === 0) {
      return '今天还没有记录，测一测并记录下来吧';
    }
    return `今天已记录 ${total} 条数据，保持规律记录有助于评估`;
  }

  private trendColorFor(type: number): string {
    if (type === TrendType.BP) {
      return Theme.bpColor;
    }
    if (type === TrendType.SUGAR) {
      return Theme.sugarColor;
    }
    return Theme.weightColor;
  }

  private trendColor1(): string {
    return this.trendColorFor(this.trendType);
  }

  private trendColor2(): string {
    return Theme.primary;
  }

  private statAvg(): string {
    if (this.trend.stats.count === 0) {
      return '--';
    }
    if (this.trendType === TrendType.BP) {
      return `${this.trend.stats.avg1}/${this.trend.stats.avg2}`;
    }
    return `${this.trend.stats.avg1}`;
  }

  private statMax(): string {
    if (this.trend.stats.count === 0) {
      return '--';
    }
    if (this.trendType === TrendType.BP) {
      return `${this.trend.stats.max1}/${this.trend.stats.max2}`;
    }
    return `${this.trend.stats.max1}`;
  }

  private statMin(): string {
    if (this.trend.stats.count === 0) {
      return '--';
    }
    if (this.trendType === TrendType.BP) {
      return `${this.trend.stats.min1}/${this.trend.stats.min2}`;
    }
    return `${this.trend.stats.min1}`;
  }

  private statRateLabel(): string {
    return this.trendType === TrendType.WEIGHT ? '记录数' : '达标率';
  }

  private statRateValue(): string {
    if (this.trendType === TrendType.WEIGHT) {
      return `${this.trend.stats.count}`;
    }
    if (this.trend.stats.count === 0) {
      return '--';
    }
    return `${this.trend.stats.controlRate}%`;
  }

  @Builder
  TabBar(title: string, index: number) {
    Column({ space: 4 }) {
      Text(title)
        .fontSize(14)
        .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentIndex === index ? Theme.primary : Theme.textSecondary)
      Circle({ width: 6, height: 6 })
        .fill(this.currentIndex === index ? Theme.primary : '#00000000')
    }
    .width('100%')
    .padding({ top: 10, bottom: 8 })
  }

  @Builder
  TypeChip(label: string, type: number) {
    Text(label)
      .fontSize(13)
      .fontColor(this.trendType === type ? Color.White : Theme.textSecondary)
      .backgroundColor(this.trendType === type ? this.trendColorFor(type) : '#F3F4F6')
      .borderRadius(16)
      .padding({ left: 18, right: 18, top: 7, bottom: 7 })
      .onClick(() => {
        this.setTrendType(type);
      })
  }

  @Builder
  PeriodChip(label: string, days: number) {
    Text(label)
      .fontSize(13)
      .fontColor(this.trendDays === days ? Theme.primary : Theme.textSecondary)
      .backgroundColor(this.trendDays === days ? Theme.primaryLight : '#F3F4F6')
      .borderRadius(16)
      .padding({ left: 16, right: 16, top: 6, bottom: 6 })
      .onClick(() => {
        this.setTrendDays(days);
      })
  }

  @Builder
  HistTypeChip(label: string, type: number) {
    Text(label)
      .fontSize(13)
      .fontColor(this.histType === type ? Color.White : Theme.textSecondary)
      .backgroundColor(this.histType === type ? this.trendColorFor(type) : '#F3F4F6')
      .borderRadius(16)
      .padding({ left: 18, right: 18, top: 7, bottom: 7 })
      .onClick(() => {
        this.setHistType(type);
      })
  }

  @Builder
  GroupHeader(title: string) {
    Row() {
      Text(title)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(Theme.textSecondary)
    }
    .width('100%')
    .padding({ left: 4, top: 8, bottom: 6 })
  }

  @Builder
  HistoryRowView(row: HistoryRow) {
    Row({ space: 12 }) {
      Column()
        .width(4)
        .height(40)
        .backgroundColor(row.color)
        .borderRadius(2)
      Column({ space: 4 }) {
        Row() {
          Text(row.main)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Theme.textPrimary)
          Blank()
          Text(row.timeText)
            .fontSize(12)
            .fontColor(Theme.textMuted)
        }
        .width('100%')
        Text(row.sub)
          .fontSize(12)
          .fontColor(Theme.textSecondary)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Theme.card)
    .borderRadius(12)
    .margin({ bottom: 8 })
  }

  @Builder
  DeleteAction(row: HistoryRow) {
    Row() {
      Text('删除')
        .fontSize(14)
        .fontColor(Color.White)
    }
    .width(72)
    .height(64)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Theme.danger)
    .borderRadius(12)
    .margin({ bottom: 8 })
    .onClick(() => {
      this.confirmDelete(row);
    })
  }

  @Builder
  HomeTab() {
    Scroll() {
      Column({ space: 14 }) {
        Row() {
          Column({ space: 4 }) {
            Text(this.greeting())
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.textPrimary)
            Text(`${DateUtil.formatDate(Date.now())} ${DateUtil.weekdayCN(Date.now())}`)
              .fontSize(12)
              .fontColor(Theme.textMuted)
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text(`${this.streakDays} 天连续`)
            .fontSize(12)
            .fontColor(Theme.primary)
            .backgroundColor(Theme.primaryLight)
            .borderRadius(14)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        }
        .width('100%')

        ReadingCard({
          systolic: this.bpSys,
          diastolic: this.bpDia,
          heartRate: this.bpHr,
          levelLabel: this.bpLevelLabel,
          levelColor: this.bpLevelColor,
          measureText: this.bpMeasureText,
          advice: this.bpAdvice,
          hasData: this.hasBp
        })

        Row({ space: 10 }) {
          StatTile({ label: '今日血压', value: `${this.todayBp}`, unit: '条', accent: Theme.bpColor })
          StatTile({ label: '今日血糖', value: `${this.todaySugar}`, unit: '条', accent: Theme.sugarColor })
          StatTile({ label: '今日体重', value: `${this.todayWeight}`, unit: '条', accent: Theme.weightColor })
        }
        .width('100%')

        Column() {
          SegmentBar({
            title: '近 7 天血压分级分布',
            labels: this.distLabels,
            counts: this.distCounts,
            colors: this.distColors
          })
        }
        .width('100%')
        .padding(14)
        .backgroundColor(Theme.card)
        .borderRadius(16)

        Column({ space: 6 }) {
          Text('今日提示')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(Theme.textPrimary)
          Text(this.todaySummaryText())
            .fontSize(12)
            .fontColor(Theme.textSecondary)
            .lineHeight(19)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .backgroundColor(Theme.card)
        .borderRadius(16)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  @Builder
  TrendTab() {
    Scroll() {
      Column({ space: 14 }) {
        Row({ space: 8 }) {
          this.TypeChip('血压', TrendType.BP)
          this.TypeChip('血糖', TrendType.SUGAR)
          this.TypeChip('体重', TrendType.WEIGHT)
        }
        .width('100%')

        Row({ space: 8 }) {
          this.PeriodChip('近 7 天', 7)
          this.PeriodChip('近 30 天', 30)
        }
        .width('100%')

        Column() {
          LineChart({
            series1: this.trend.series.series1,
            series2: this.trend.series.series2,
            labels: this.trend.series.labels,
            color1: this.trendColor1(),
            color2: this.trendColor2(),
            unit: this.trend.series.unit,
            name1: this.trend.series.name1,
            name2: this.trend.series.name2,
            showSecond: this.trend.stats.hasSecond
          })
        }
        .width('100%')
        .padding(14)
        .backgroundColor(Theme.card)
        .borderRadius(16)

        if (this.trend.stats.count === 0) {
          EmptyHint({ title: '该周期暂无记录', hint: '切换周期，或先记录一次数据' })
        }

        Row({ space: 10 }) {
          StatTile({
            label: '均值',
            value: this.statAvg(),
            unit: this.trend.series.unit,
            accent: this.trendColor1()
          })
          StatTile({ label: '最高', value: this.statMax(), unit: this.trend.series.unit, accent: Theme.textSecondary })
        }
        .width('100%')

        Row({ space: 10 }) {
          StatTile({ label: '最低', value: this.statMin(), unit: this.trend.series.unit, accent: Theme.textSecondary })
          StatTile({ label: this.statRateLabel(), value: this.statRateValue(), unit: '', accent: Theme.primary })
        }
        .width('100%')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  @Builder
  HistoryTab() {
    Column() {
      Row({ space: 8 }) {
        this.HistTypeChip('血压', TrendType.BP)
        this.HistTypeChip('血糖', TrendType.SUGAR)
        this.HistTypeChip('体重', TrendType.WEIGHT)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 4 })

      if (this.histEmpty) {
        EmptyHint({ title: '暂无历史记录', hint: '记录数据后会按日期分组显示在这里' })
      } else {
        List() {
          ForEach(this.histGroups, (group: HistoryGroup) => {
            ListItemGroup({ header: this.GroupHeader(group.title) }) {
              ForEach(group.rows, (row: HistoryRow) => {
                ListItem() {
                  this.HistoryRowView(row)
                }
                .swipeAction({
                  end: {
                    builder: () => {
                      this.DeleteAction(row);
                    }
                  }
                })
              }, (row: HistoryRow) => `${group.key}-${row.id}`)
            }
          }, (group: HistoryGroup) => group.key)
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: 16, right: 16 })
        .scrollBar(BarState.Off)
        .sticky(StickyStyle.Header)
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ProfileTab() {
    Scroll() {
      Column({ space: 14 }) {
        Column({ space: 8 }) {
          Text('HarmonyPulse')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          Text('血压 · 血糖 · 体重健康记录')
            .fontSize(12)
            .fontColor('#DBEAFE')
          Text(`${this.streakDays} 天连续记录`)
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor('#3B82F6')
            .borderRadius(12)
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
            .margin({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(20)
        .backgroundColor(Theme.primaryDark)
        .borderRadius(18)

        Row({ space: 10 }) {
          StatTile({ label: '今日记录', value: `${this.todayTotal()}`, unit: '条', accent: Theme.primary })
          StatTile({ label: '连续天数', value: `${this.streakDays}`, unit: '天', accent: Theme.success })
          StatTile({ label: '今日状态', value: this.todayRecorded > 0 ? '已记录' : '待记录', unit: '', accent: Theme.warning })
        }
        .width('100%')

        Column() {
          Row() {
            Column({ space: 2 }) {
              Text('提醒与导出设置')
                .fontSize(15)
                .fontColor(Theme.textPrimary)
              Text('每日提醒、体重单位、复制汇总')
                .fontSize(11)
                .fontColor(Theme.textMuted)
            }
            .alignItems(HorizontalAlign.Start)
            Blank()
            Text('›')
              .fontSize(18)
              .fontColor(Theme.textMuted)
          }
          .width('100%')
          .padding({ top: 14, bottom: 14 })
          .onClick(() => {
            this.navigate('pages/SettingsPage');
          })
          Divider().color(Theme.divider)
          Row() {
            Column({ space: 2 }) {
              Text('隐私与数据说明')
                .fontSize(15)
                .fontColor(Theme.textPrimary)
              Text('数据仅保存在本机，完全离线')
                .fontSize(11)
                .fontColor(Theme.textMuted)
            }
            .alignItems(HorizontalAlign.Start)
            Blank()
            Text('›')
              .fontSize(18)
              .fontColor(Theme.textMuted)
          }
          .width('100%')
          .padding({ top: 14, bottom: 14 })
          .onClick(() => {
            this.navigate('pages/SettingsPage');
          })
        }
        .width('100%')
        .padding({ left: 14, right: 14 })
        .backgroundColor(Theme.card)
        .borderRadius(14)

        Text('数据仅供就医参考，不作为诊断依据。')
          .fontSize(11)
          .fontColor(Theme.textMuted)
          .margin({ top: 4 })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  @Builder
  QuickButton(label: string, color: string, url: string) {
    Row({ space: 6 }) {
      Circle({ width: 8, height: 8 })
        .fill(Color.White)
      Text(label)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)
    }
    .layoutWeight(1)
    .height(46)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(color)
    .borderRadius(12)
    .onClick(() => {
      this.navigate(url);
    })
  }

  @Builder
  QuickActions() {
    Row({ space: 10 }) {
      this.QuickButton('血压', Theme.bpColor, 'pages/BpRecordPage')
      this.QuickButton('血糖', Theme.sugarColor, 'pages/SugarRecordPage')
      this.QuickButton('体重', Theme.weightColor, 'pages/WeightRecordPage')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8, bottom: 12 })
    .backgroundColor(Theme.card)
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.Start }) {
        TabContent() {
          this.HomeTab()
        }
        .tabBar(this.TabBar('首页', 0))

        TabContent() {
          this.TrendTab()
        }
        .tabBar(this.TabBar('趋势', 1))

        TabContent() {
          this.HistoryTab()
        }
        .tabBar(this.TabBar('历史', 2))

        TabContent() {
          this.ProfileTab()
        }
        .tabBar(this.TabBar('我的', 3))
      }
      .layoutWeight(1)
      .barMode(BarMode.Fixed)
      .onChange((index: number) => {
        this.currentIndex = index;
        this.onTabChange(index);
      })

      this.QuickActions()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.bg)
  }
}
