import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { BusinessError } from "@ohos.base";
import { CaseItem } from "../model/Case";
import { CaseDao } from "../db/CaseDao";
import { CaseService } from "../service/CaseService";
import { CalcField } from "../components/CalcField";
import { SectionCard } from "../components/SectionCard";
import { Chip } from "../components/Chip";
import { CASE_TYPES, CASE_STATUSES, LEAVE_TYPES } from "../data/Options";
import { DateUtil } from "../util/DateUtil";
import { NumUtil } from "../util/NumUtil";

@Entry
@Component
struct CaseEdit {
  @State editing: boolean = false;
  @State id: number = 0;
  @State title: string = "";
  @State company: string = "";
  @State city: string = "";
  @State type: string = "离职补偿";
  @State status: string = "整理中";
  @State startDate: string = "";
  @State endDate: string = "";
  @State monthlySalary: string = "";
  @State avgCityWage: string = "";
  @State leaveType: string = "协商一致（用人单位提出）";
  @State notes: string = "";
  @State createdAt: number = 0;
  private params: Record<string, Object> = router.getParams() as Record<string, Object>;

  private paramNumber(key: string): number {
    const p: Record<string, Object> | null | undefined = this.params;
    if (p === undefined || p === null) {
      return 0;
    }
    const v: Object | undefined = p[key];
    if (v === undefined || v === null) {
      return 0;
    }
    const n = Number(v);
    return isNaN(n) ? 0 : n;
  }

  async aboutToAppear(): Promise<void> {
    this.id = this.paramNumber("id");
    if (this.id > 0) {
      try {
        const c = await CaseDao.queryById(this.id);
        if (c !== null) {
          this.editing = true;
          this.title = c.title;
          this.company = c.company;
          this.city = c.city;
          if (c.type.length > 0) {
            this.type = c.type;
          }
          if (c.status.length > 0) {
            this.status = c.status;
          }
          this.startDate = c.startDate;
          this.endDate = c.endDate;
          this.monthlySalary = c.monthlySalary > 0 ? c.monthlySalary.toString() : "";
          this.avgCityWage = c.avgCityWage > 0 ? c.avgCityWage.toString() : "";
          if (c.leaveType.length > 0) {
            this.leaveType = c.leaveType;
          }
          this.notes = c.notes;
          this.createdAt = c.createdAt;
        }
      } catch (err) {
        const e = err as BusinessError;
        console.error(`CaseEdit.load failed: code=${e.code}, message=${e.message}`);
        promptAction.showToast({ message: "加载案件失败" });
      }
    }
  }

  private async save(): Promise<void> {
    if (this.title.trim().length === 0) {
      promptAction.showToast({ message: "请填写案件名称" });
      return;
    }
    const start = this.startDate.trim();
    const end = this.endDate.trim();
    if (start.length > 0 && !DateUtil.isValidDate(start)) {
      promptAction.showToast({ message: "入职日期格式应为 YYYY-MM-DD" });
      return;
    }
    if (end.length > 0 && !DateUtil.isValidDate(end)) {
      promptAction.showToast({ message: "离职日期格式应为 YYYY-MM-DD" });
      return;
    }
    if (start.length > 0 && end.length > 0 && DateUtil.daysBetween(start, end) < 0) {
      promptAction.showToast({ message: "离职日期不能早于入职日期" });
      return;
    }
    const item = new CaseItem();
    item.id = this.id;
    item.title = this.title.trim();
    item.company = this.company.trim();
    item.city = this.city.trim();
    item.type = this.type;
    item.status = this.status;
    item.startDate = start;
    item.endDate = end;
    item.monthlySalary = NumUtil.num(this.monthlySalary);
    item.avgCityWage = NumUtil.num(this.avgCityWage);
    item.leaveType = this.leaveType;
    item.notes = this.notes;
    item.createdAt = this.createdAt > 0 ? this.createdAt : DateUtil.nowTs();
    try {
      const newId = await CaseService.saveCase(item);
      if (newId > 0) {
        promptAction.showToast({ message: "已保存" });
        setTimeout(() => {
          router.back();
        }, 300);
      } else {
        promptAction.showToast({ message: "保存失败，请重试" });
      }
    } catch (err) {
      const e = err as BusinessError;
      console.error(`CaseEdit.save failed: code=${e.code}, message=${e.message}`);
      promptAction.showToast({ message: "保存失败，请重试" });
    }
  }

  build() {
    Column() {
      Row() {
        Text("‹")
          .fontSize(26)
          .fontColor("#16232E")
          .width(40)
          .onClick(() => {
            router.back();
          })
        Text(this.editing ? "编辑案件" : "新建案件")
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor("#16232E")
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text(" ")
          .width(40)
      }
      .width("100%")
      .height(52)
      .padding({ left: 8, right: 8 })

      Scroll() {
        Column() {
          SectionCard({ title: "基本信息" }) {
            CalcField({
              label: "案件名称",
              value: this.title,
              hint: "如：X公司离职补偿",
              numeric: false,
              onChange: (v: string) => {
                this.title = v;
              }
            })
            CalcField({
              label: "公司",
              value: this.company,
              hint: "公司全称",
              numeric: false,
              onChange: (v: string) => {
                this.company = v;
              }
            })
            CalcField({
              label: "城市",
              value: this.city,
              hint: "如：上海",
              numeric: false,
              onChange: (v: string) => {
                this.city = v;
              }
            })
          }

          SectionCard({ title: "日期与工资" }) {
            CalcField({
              label: "入职日期",
              value: this.startDate,
              hint: "YYYY-MM-DD",
              numeric: false,
              onChange: (v: string) => {
                this.startDate = v;
              }
            })
            CalcField({
              label: "离职日期",
              value: this.endDate,
              hint: "YYYY-MM-DD",
              numeric: false,
              onChange: (v: string) => {
                this.endDate = v;
              }
            })
            CalcField({
              label: "月均工资",
              value: this.monthlySalary,
              unit: "元",
              hint: "离职前 12 个月平均",
              onChange: (v: string) => {
                this.monthlySalary = v;
              }
            })
            CalcField({
              label: "当地社平月均工资",
              value: this.avgCityWage,
              unit: "元",
              hint: "可留空则不封顶",
              onChange: (v: string) => {
                this.avgCityWage = v;
              }
            })
          }

          SectionCard({ title: "案件类型" }) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(CASE_TYPES, (t: string) => {
                Column() {
                  Chip({
                    text: t,
                    selected: this.type === t,
                    onTap: (v: string) => {
                      this.type = v;
                    }
                  })
                }
                .margin({ right: 8, bottom: 8 })
              }, (t: string) => "type_" + t + "_" + (this.type === t ? "1" : "0"))
            }
            .width("100%")
          }

          SectionCard({ title: "处理状态" }) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(CASE_STATUSES, (s: string) => {
                Column() {
                  Chip({
                    text: s,
                    selected: this.status === s,
                    onTap: (v: string) => {
                      this.status = v;
                    }
                  })
                }
                .margin({ right: 8, bottom: 8 })
              }, (s: string) => "status_" + s + "_" + (this.status === s ? "1" : "0"))
            }
            .width("100%")
          }

          SectionCard({ title: "解除情形（用于补偿口径）" }) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(LEAVE_TYPES, (t: string) => {
                Column() {
                  Chip({
                    text: t,
                    selected: this.leaveType === t,
                    onTap: (v: string) => {
                      this.leaveType = v;
                    }
                  })
                }
                .margin({ right: 8, bottom: 8 })
              }, (t: string) => "leave_" + t + "_" + (this.leaveType === t ? "1" : "0"))
            }
            .width("100%")
            Text("选择情形会决定 N / N+1 / 2N 系数")
              .fontSize(12)
              .fontColor("#7A8A99")
              .width("100%")
              .margin({ top: 2 })
          }

          SectionCard({ title: "备注" }) {
            TextArea({ text: this.notes, placeholder: "记录沟通要点、承诺、时间节点" })
              .height(90)
              .fontSize(14)
              .backgroundColor("#F7FAFC")
              .borderRadius(8)
              .onChange((v: string) => {
                this.notes = v;
              })
          }

          Button(this.editing ? "保存修改" : "创建案件")
            .width("100%")
            .height(46)
            .backgroundColor("#0E5C8A")
            .fontColor("#FFFFFF")
            .borderRadius(10)
            .margin({ top: 2, bottom: 24 })
            .onClick(() => {
              this.save();
            })
        }
        .width("100%")
        .padding(16)
      }
      .width("100%")
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F4F7FA")
  }
}
