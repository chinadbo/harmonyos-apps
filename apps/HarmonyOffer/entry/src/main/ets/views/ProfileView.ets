import promptAction from '@ohos.promptAction';
import pasteboard from '@ohos.pasteboard';
import util from '@ohos.util';
import common from '@ohos.app.ability.common';
import relationalStore from '@ohos.data.relationalStore';
import { BusinessError } from '@ohos.base';
import { Job } from '../model/Job';
import { Interview } from '../model/Interview';
import { Offer } from '../model/Offer';
import { Resume } from '../model/Resume';
import {
  JOB_STAGE_LABELS,
  PRIORITY_LABELS,
  INTERVIEW_ROUND_LABELS,
  INTERVIEW_MODE_LABELS,
  OFFER_STATUS_LABELS
} from '../model/Enums';
import { JobDao } from '../db/JobDao';
import { InterviewDao } from '../db/InterviewDao';
import { OfferDao } from '../db/OfferDao';
import { ResumeDao } from '../db/ResumeDao';
import { DbHelper } from '../db/DbHelper';
import { Settings } from '../service/Settings';
import { StatCard } from '../components/StatCard';
import { EmptyState } from '../components/EmptyState';
import { formatWan, annualPackage, annualReal } from '../util/MoneyUtil';
import { todayStr } from '../util/DateUtil';

interface PrivacySection {
  title?: string;
  content?: string;
}

interface PrivacyDoc {
  appName?: string;
  version?: string;
  updatedDate?: string;
  summary?: string;
  statements?: PrivacySection[];
}

const DEFAULT_PRIVACY: string = '本应用不收集、不上传任何用户数据。所有岗位、面试、Offer、简历、任务及阶段流转日志数据仅存储在您的设备本地沙箱的 RDB 数据库中，无网络请求、无第三方 SDK、无权限采集，卸载应用即彻底清除。';

const TABLE_DELETE_ORDER: string[] = ['stage_log', 'task', 'offer', 'interview', 'job', 'resume'];

@Component
export struct ProfileView {
  @Link @Watch('onRefresh') refreshTick: number;
  @State resumes: Resume[] = [];
  @State statJob: number = 0;
  @State statInterview: number = 0;
  @State statOffer: number = 0;
  @State statResume: number = 0;
  @State showAddResume: boolean = false;
  @State showPrivacy: boolean = false;
  @State privacyText: string = '';
  @State version: string = '';
  @State title: string = '';
  @State summary: string = '';

  private jobDao: JobDao = new JobDao();
  private interviewDao: InterviewDao = new InterviewDao();
  private offerDao: OfferDao = new OfferDao();
  private resumeDao: ResumeDao = new ResumeDao();

  aboutToAppear(): void {
    this.load();
  }

  onRefresh(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.statJob = await this.jobDao.countAll();
      this.statInterview = await this.interviewDao.countAll();
      this.statOffer = await this.offerDao.countAll();
      const resumes: Resume[] = await this.resumeDao.queryAll();
      this.resumes = resumes;
      this.statResume = await this.resumeDao.countAll();
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error('ProfileView load failed: ' + err.message);
    }
  }

  private nameOf(names: Record<string, string>, jobId: number): string {
    const name: string | undefined = names['' + jobId];
    if (name !== undefined && name.length > 0) {
      return name;
    }
    return '岗位#' + jobId;
  }

  private stageLabel(stage: number): string {
    if (stage >= 0 && stage < JOB_STAGE_LABELS.length) {
      return JOB_STAGE_LABELS[stage];
    }
    return '未知';
  }

  private priorityLabel(priority: number): string {
    const idx: number = priority - 1;
    if (idx >= 0 && idx < PRIORITY_LABELS.length) {
      return PRIORITY_LABELS[idx];
    }
    return '中';
  }

  private roundLabel(round: number): string {
    const idx: number = round - 1;
    if (idx >= 0 && idx < INTERVIEW_ROUND_LABELS.length) {
      return INTERVIEW_ROUND_LABELS[idx];
    }
    return '面试';
  }

  private modeLabel(mode: number): string {
    if (mode >= 0 && mode < INTERVIEW_MODE_LABELS.length) {
      return INTERVIEW_MODE_LABELS[mode];
    }
    return '现场';
  }

  private offerStatusLabel(status: number): string {
    if (status >= 0 && status < OFFER_STATUS_LABELS.length) {
      return OFFER_STATUS_LABELS[status];
    }
    return '待定';
  }

  private resetResumeForm(): void {
    this.version = '';
    this.title = '';
    this.summary = '';
  }

  private openAddResume(): void {
    this.resetResumeForm();
    this.showAddResume = true;
  }

  private async saveResume(): Promise<void> {
    try {
      const version: string = this.version.trim();
      const title: string = this.title.trim();
      if (version.length === 0 || title.length === 0) {
        promptAction.showToast({ message: '请填写版本号和标题' });
        return;
      }
      const resume: Resume = new Resume();
      resume.version = version;
      resume.title = title;
      resume.updatedDate = todayStr();
      resume.summary = this.summary.trim();
      resume.usedCount = 0;
      const rowId: number = await this.resumeDao.insertResume(resume);
      if (rowId < 0) {
        promptAction.showToast({ message: '保存失败' });
        return;
      }
      promptAction.showToast({ message: '已新增简历版本' });
      this.showAddResume = false;
      this.resetResumeForm();
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '保存失败：' + err.message });
    }
  }

  private confirmDeleteResume(resume: Resume): void {
    AlertDialog.show({
      title: '删除简历',
      message: '确定删除简历版本「' + resume.version + ' ' + resume.title + '」吗？该操作不可恢复。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E5484D',
        action: () => {
          this.doDeleteResume(resume.id);
        }
      }
    });
  }

  private async doDeleteResume(id: number): Promise<void> {
    try {
      await this.resumeDao.deleteResume(id);
      promptAction.showToast({ message: '已删除简历版本' });
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '删除失败：' + err.message });
    }
  }

  private async exportMarkdown(): Promise<void> {
    try {
      const jobs: Job[] = await this.jobDao.queryAll();
      const interviews: Interview[] = await this.interviewDao.queryAll();
      const offers: Offer[] = await this.offerDao.queryAll();
      const names: Record<string, string> = {};
      for (let i = 0; i < jobs.length; i++) {
        names['' + jobs[i].id] = jobs[i].company;
      }
      const lines: string[] = [];
      lines.push('# HarmonyOffer 求职记录导出');
      lines.push('');
      lines.push('导出日期：' + todayStr());
      lines.push('');
      lines.push('## 岗位（' + jobs.length + '）');
      lines.push('');
      lines.push('| 公司 | 职位 | 城市 | 月薪(K) | 阶段 | 优先级 |');
      lines.push('| --- | --- | --- | --- | --- | --- |');
      for (let i = 0; i < jobs.length; i++) {
        const j: Job = jobs[i];
        lines.push('| ' + j.company + ' | ' + j.title + ' | ' + j.city + ' | ' +
          j.salaryMin + '-' + j.salaryMax + ' | ' + this.stageLabel(j.stage as number) + ' | ' +
          this.priorityLabel(j.priority as number) + ' |');
      }
      lines.push('');
      lines.push('## 面试（' + interviews.length + '）');
      lines.push('');
      lines.push('| 公司 | 轮次 | 日期 | 时间 | 形式 | 评分 |');
      lines.push('| --- | --- | --- | --- | --- | --- |');
      for (let i = 0; i < interviews.length; i++) {
        const itv: Interview = interviews[i];
        lines.push('| ' + this.nameOf(names, itv.jobId) + ' | ' + this.roundLabel(itv.round as number) + ' | ' +
          itv.date + ' | ' + itv.time + ' | ' + this.modeLabel(itv.mode as number) + ' | ' +
          (itv.rating > 0 ? '★'.repeat(itv.rating) : '未评') + ' |');
      }
      lines.push('');
      lines.push('## Offer 年包（' + offers.length + '）');
      lines.push('');
      lines.push('| 公司 | 城市 | 年包 | 折算实际 | 状态 | 答复截止 |');
      lines.push('| --- | --- | --- | --- | --- | --- |');
      for (let i = 0; i < offers.length; i++) {
        const o: Offer = offers[i];
        const annual: number = annualPackage(o.salaryMonth, o.monthsPerYear, o.bonus, o.stockPerYear);
        const factor: number = o.cityFactor > 0 ? o.cityFactor : Settings.getCityFactor(o.city);
        const real: number = annualReal(o.salaryMonth, o.monthsPerYear, o.bonus, o.stockPerYear, factor);
        lines.push('| ' + this.nameOf(names, o.jobId) + ' | ' + o.city + ' | ' + formatWan(annual) + ' | ' +
          formatWan(real) + ' | ' + this.offerStatusLabel(o.status as number) + ' | ' + o.deadline + ' |');
      }
      const md: string = lines.join('\n');
      const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, md);
      await pasteboard.getSystemPasteboard().setData(data);
      promptAction.showToast({ message: '已复制到剪贴板' });
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '导出失败：' + err.message });
    }
  }

  private formatPrivacy(raw: string): string {
    try {
      const doc: PrivacyDoc = JSON.parse(raw) as PrivacyDoc;
      const lines: string[] = [];
      const appName: string = doc.appName !== undefined ? doc.appName : '隐私声明';
      lines.push(doc.version !== undefined ? appName + ' v' + doc.version : appName);
      if (doc.updatedDate !== undefined) {
        lines.push('更新日期：' + doc.updatedDate);
      }
      if (doc.summary !== undefined) {
        lines.push('');
        lines.push(doc.summary);
      }
      const stmts: PrivacySection[] = doc.statements !== undefined ? doc.statements : [];
      for (let i = 0; i < stmts.length; i++) {
        const st: PrivacySection = stmts[i];
        lines.push('');
        lines.push((i + 1) + '. ' + (st.title !== undefined ? st.title : ''));
        lines.push(st.content !== undefined ? st.content : '');
      }
      return lines.join('\n');
    } catch (e) {
      return raw;
    }
  }

  private async openPrivacy(): Promise<void> {
    this.showPrivacy = true;
    this.privacyText = DEFAULT_PRIVACY;
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      const bytes: Uint8Array = await context.resourceManager.getRawFileContent('privacy_statement.json');
      const decoder: util.TextDecoder = util.TextDecoder.create('utf-8');
      const raw: string = decoder.decodeToString(bytes);
      if (raw.length > 0) {
        this.privacyText = this.formatPrivacy(raw);
      }
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      console.error('ProfileView read privacy failed: ' + err.message);
      this.privacyText = DEFAULT_PRIVACY;
    }
  }

  private confirmClearAll(): void {
    AlertDialog.show({
      title: '清空数据',
      message: '将删除全部岗位、面试、Offer、简历、任务与阶段流转日志，且不可恢复。确定继续吗？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '清空',
        fontColor: '#E5484D',
        action: () => {
          this.doClearAll();
        }
      }
    });
  }

  private async doClearAll(): Promise<void> {
    try {
      const store: relationalStore.RdbStore = DbHelper.getInstance().getStore();
      for (let i = 0; i < TABLE_DELETE_ORDER.length; i++) {
        await store.executeSql('DELETE FROM ' + TABLE_DELETE_ORDER[i]);
      }
      promptAction.showToast({ message: '已清空全部数据' });
      await this.load();
      this.refreshTick++;
    } catch (e) {
      const err: BusinessError = e as BusinessError;
      promptAction.showToast({ message: '清空失败：' + err.message });
    }
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 12 }) {
          Text('我的')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2F3542')
            .width('100%')
            .padding({ top: 8 })

          Row({ space: 8 }) {
            StatCard({ label: '岗位', value: '' + this.statJob, accent: '#3B6FB6', unit: '个' })
              .layoutWeight(1)
            StatCard({ label: '面试', value: '' + this.statInterview, accent: '#F5A623', unit: '场' })
              .layoutWeight(1)
          }
          .width('100%')

          Row({ space: 8 }) {
            StatCard({ label: 'Offer', value: '' + this.statOffer, accent: '#2E9E6B', unit: '个' })
              .layoutWeight(1)
            StatCard({ label: '简历', value: '' + this.statResume, accent: '#6C8EE0', unit: '份' })
              .layoutWeight(1)
          }
          .width('100%')

          Row() {
            Text('简历版本库')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2F3542')
            Blank()
            Button('+ 新增简历')
              .fontSize(12)
              .fontColor('#FFFFFF')
              .backgroundColor('#3B6FB6')
              .height(30)
              .onClick(() => {
                this.openAddResume();
              })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          if (this.resumes.length === 0) {
            EmptyState({ icon: '📄', text: '暂无简历版本', hint: '点击「+ 新增简历」管理不同版本的简历' })
          } else {
            ForEach(this.resumes, (resume: Resume) => {
              Column({ space: 6 }) {
                Row({ space: 8 }) {
                  Text(resume.version)
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#3B6FB6')
                  Text(resume.title)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#2F3542')
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(resume.updatedDate)
                    .fontSize(11)
                    .fontColor('#9AA3AD')
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                if (resume.summary.length > 0) {
                  Text(resume.summary)
                    .fontSize(12)
                    .fontColor('#4B5563')
                    .width('100%')
                }

                Row() {
                  Blank()
                  Text('删除')
                    .fontSize(12)
                    .fontColor('#E5484D')
                    .padding({ top: 4, bottom: 4, left: 10, right: 10 })
                    .backgroundColor('#FDECEC')
                    .borderRadius(8)
                    .onClick(() => {
                      this.confirmDeleteResume(resume);
                    })
                }
                .width('100%')
              }
              .width('100%')
              .padding(14)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
            }, (resume: Resume) => resume.id + '_' + resume.version + '_' + resume.title + '_' + resume.summary +
              '_' + resume.updatedDate)
          }

          Column({ space: 10 }) {
            Button('导出 Markdown')
              .width('100%')
              .height(42)
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('#3B6FB6')
              .onClick(() => {
                this.exportMarkdown();
              })
            Button('隐私声明')
              .width('100%')
              .height(42)
              .fontSize(14)
              .fontColor('#3B6FB6')
              .backgroundColor('#EAF1FB')
              .onClick(() => {
                this.openPrivacy();
              })
            Button('清空数据')
              .width('100%')
              .height(42)
              .fontSize(14)
              .fontColor('#E5484D')
              .backgroundColor('#FDECEC')
              .onClick(() => {
                this.confirmClearAll();
              })
          }
          .width('100%')
          .padding({ top: 4 })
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

      if (this.showAddResume) {
        Column() {
          Scroll() {
            Column({ space: 10 }) {
              Row() {
                Text('新增简历')
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2F3542')
                Blank()
                Text('✕')
                  .fontSize(16)
                  .fontColor('#9AA3AD')
                  .onClick(() => {
                    this.showAddResume = false;
                  })
              }
              .width('100%')

              TextInput({ placeholder: '版本号（如 v1.0）', text: this.version })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.version = value;
                })

              TextInput({ placeholder: '版本标题（如 后端岗-主线）', text: this.title })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.title = value;
                })

              TextInput({ placeholder: '摘要/要点（可选）', text: this.summary })
                .height(42)
                .fontSize(14)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => {
                  this.summary = value;
                })

              Row({ space: 10 }) {
                Button('取消')
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(14)
                  .fontColor('#4B5563')
                  .backgroundColor('#ECEFF3')
                  .onClick(() => {
                    this.showAddResume = false;
                  })
                Button('保存')
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#3B6FB6')
                  .onClick(() => {
                    this.saveResume();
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

      if (this.showPrivacy) {
        Column() {
          Column({ space: 12 }) {
            Row() {
              Text('隐私声明')
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2F3542')
              Blank()
              Text('✕')
                .fontSize(16)
                .fontColor('#9AA3AD')
                .onClick(() => {
                  this.showPrivacy = false;
                })
            }
            .width('100%')

            Scroll() {
              Text(this.privacyText)
                .fontSize(13)
                .fontColor('#4B5563')
                .lineHeight(21)
                .width('100%')
            }
            .width('100%')
            .constraintSize({ maxHeight: '65%' })
            .scrollBar(BarState.Off)

            Button('我知道了')
              .width('100%')
              .height(40)
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('#3B6FB6')
              .onClick(() => {
                this.showPrivacy = false;
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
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
