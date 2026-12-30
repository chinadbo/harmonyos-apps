import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { BusinessError } from "@ohos.base";
import { Claim } from "../model/Claim";
import { ClaimDao } from "../db/ClaimDao";
import { CaseService } from "../service/CaseService";
import { CalcField } from "../components/CalcField";
import { SectionCard } from "../components/SectionCard";
import { Chip } from "../components/Chip";
import { CLAIM_CATEGORIES } from "../data/Options";
import { DateUtil } from "../util/DateUtil";
import { NumUtil } from "../util/NumUtil";

@Entry
@Component
struct ClaimEdit {
  @State caseId: number = 0;
  @State id: number = 0;
  @State name: string = "";
  @State category: string = "经济补偿";
  @State amount: string = "";
  @State note: string = "";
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
    this.caseId = this.paramNumber("caseId");
    if (this.id > 0) {
      try {
        const list = await ClaimDao.byCase(this.caseId);
        for (let i = 0; i < list.length; i++) {
          if (list[i].id === this.id) {
            const c = list[i];
            this.name = c.name;
            if (c.category.length > 0) {
              this.category = c.category;
            }
            this.amount = c.amount > 0 ? c.amount.toString() : "";
            this.note = c.note;
            this.createdAt = c.createdAt;
            if (this.caseId <= 0) {
              this.caseId = c.caseId;
            }
            break;
          }
        }
      } catch (err) {
        const e = err as BusinessError;
        console.error(`ClaimEdit.load failed: code=${e.code}, message=${e.message}`);
        promptAction.showToast({ message: "加载诉求失败" });
      }
    }
  }

  private async save(): Promise<void> {
    if (this.name.trim().length === 0) {
      promptAction.showToast({ message: "请填写诉求名称" });
      return;
    }
    const item = new Claim();
    item.id = this.id;
    item.caseId = this.caseId;
    item.name = this.name.trim();
    item.category = this.category;
    item.amount = NumUtil.num(this.amount);
    item.note = this.note;
    item.createdAt = this.createdAt > 0 ? this.createdAt : DateUtil.nowTs();
    try {
      let result = 0;
      if (this.id > 0) {
        result = await ClaimDao.update(item);
      } else {
        result = await ClaimDao.insert(item);
      }
      if (result > 0) {
        await CaseService.refresh();
        promptAction.showToast({ message: "已保存" });
        setTimeout(() => {
          router.back();
        }, 300);
      } else {
        promptAction.showToast({ message: "保存失败，请重试" });
      }
    } catch (err) {
      const e = err as BusinessError;
      console.error(`ClaimEdit.save failed: code=${e.code}, message=${e.message}`);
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
        Text(this.id > 0 ? "编辑诉求" : "新增诉求")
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
          SectionCard({ title: "诉求内容" }) {
            CalcField({
              label: "诉求名称",
              value: this.name,
              hint: "如：违法解除赔偿金",
              numeric: false,
              onChange: (v: string) => {
                this.name = v;
              }
            })
            CalcField({
              label: "主张金额",
              value: this.amount,
              unit: "元",
              hint: "0 表示暂未估算",
              onChange: (v: string) => {
                this.amount = v;
              }
            })
          }

          SectionCard({ title: "类别" }) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(CLAIM_CATEGORIES, (c: string) => {
                Column() {
                  Chip({
                    text: c,
                    selected: this.category === c,
                    onTap: (v: string) => {
                      this.category = v;
                    }
                  })
                }
                .margin({ right: 8, bottom: 8 })
              }, (c: string) => "claim_" + c + "_" + (this.category === c ? "1" : "0"))
            }
            .width("100%")
          }

          SectionCard({ title: "依据说明" }) {
            TextArea({ text: this.note, placeholder: "填写计算依据、法条与证据线索" })
              .height(100)
              .fontSize(14)
              .backgroundColor("#F7FAFC")
              .borderRadius(8)
              .onChange((v: string) => {
                this.note = v;
              })
          }

          Button(this.id > 0 ? "保存修改" : "添加诉求")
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
