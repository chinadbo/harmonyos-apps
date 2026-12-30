import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { BusinessError } from "@ohos.base";
import { Evidence } from "../model/Evidence";
import { EvidenceDao } from "../db/EvidenceDao";
import { CaseService } from "../service/CaseService";
import { EmptyView } from "../components/EmptyView";

@Entry
@Component
struct EvidencePage {
  @State list: Evidence[] = [];
  @State got: number = 0;
  @State caseId: number = 0;
  @State loaded: boolean = false;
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
    this.caseId = this.paramNumber("caseId");
    await this.load();
  }

  private async load(): Promise<void> {
    try {
      this.list = await EvidenceDao.byCase(this.caseId);
      let n = 0;
      for (let i = 0; i < this.list.length; i++) {
        if (this.list[i].obtained === 1) {
          n++;
        }
      }
      this.got = n;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`EvidencePage.load failed: code=${e.code}, message=${e.message}`);
      this.list = [];
      this.got = 0;
    }
    this.loaded = true;
  }

  private addTemplate(): void {
    CaseService.addTemplateEvidence(this.caseId).then((n: number) => {
      promptAction.showToast({ message: "新增 " + n + " 项" });
      this.load();
    }).catch(() => {
      promptAction.showToast({ message: "添加失败，请重试" });
    });
  }

  private async toggle(item: Evidence, v: boolean): Promise<void> {
    const e = new Evidence();
    e.id = item.id;
    e.caseId = item.caseId;
    e.name = item.name;
    e.category = item.category;
    e.obtained = v ? 1 : 0;
    e.note = item.note;
    e.createdAt = item.createdAt;
    try {
      await CaseService.saveEvidenceToggle(e);
      await this.load();
    } catch (err) {
      const err2 = err as BusinessError;
      console.error(`EvidencePage.toggle failed: code=${err2.code}, message=${err2.message}`);
      promptAction.showToast({ message: "保存失败，请重试" });
    }
  }

  private confirmRemove(item: Evidence): void {
    AlertDialog.show({
      title: "删除证据",
      message: "确定删除「" + item.name + "」吗？",
      primaryButton: {
        value: "取消",
        action: () => {
        }
      },
      secondaryButton: {
        value: "删除",
        fontColor: "#E5484D",
        action: () => {
          this.doRemove(item.id);
        }
      }
    });
  }

  private doRemove(id: number): void {
    EvidenceDao.remove(id).then(() => {
      CaseService.refresh();
      this.load();
    });
  }

  private keyOf(e: Evidence): string {
    return e.id.toString() + "_" + e.obtained.toString() + "_" + e.name + "_" + e.category + "_" + e.note;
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
        Text("举证清单")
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
          Column() {
            Text("完成 " + this.got + "/" + this.list.length)
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor("#16232E")
              .width("100%")
            Progress({ value: this.got, total: Math.max(this.list.length, 1) })
              .color("#2E9E6B")
              .width("100%")
              .margin({ top: 8 })
          }
          .width("100%")
          .padding(14)
          .backgroundColor("#FFFFFF")
          .borderRadius(12)
          .margin({ bottom: 12 })

          Button("从模板添加（14 项常用证据）")
            .width("100%")
            .height(44)
            .backgroundColor("#17A2B8")
            .fontColor("#FFFFFF")
            .borderRadius(10)
            .fontSize(14)
            .margin({ bottom: 12 })
            .onClick(() => {
              this.addTemplate();
            })

          if (this.loaded && this.list.length === 0) {
            EmptyView({
              icon: "📎",
              text: "还没有举证项",
              hint: "点上方按钮从模板添加常用证据"
            })
          } else {
            ForEach(this.list, (item: Evidence) => {
              Row() {
                Checkbox({ name: "e" + item.id })
                  .select(item.obtained === 1)
                  .selectedColor("#2E9E6B")
                  .onChange((v: boolean) => {
                    this.toggle(item, v);
                  })
                Column() {
                  Text(item.name)
                    .fontSize(14)
                    .fontColor(item.obtained === 1 ? "#7A8A99" : "#16232E")
                    .width("100%")
                  Text(item.category + " · " + item.note)
                    .fontSize(12)
                    .fontColor("#7A8A99")
                    .width("100%")
                    .margin({ top: 2 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 8 })

                Text("删除")
                  .fontSize(12)
                  .fontColor("#E5484D")
                  .margin({ left: 8 })
                  .onClick(() => {
                    this.confirmRemove(item);
                  })
              }
              .width("100%")
              .padding(12)
              .backgroundColor("#FFFFFF")
              .borderRadius(12)
              .margin({ bottom: 8 })
            }, (item: Evidence) => this.keyOf(item))
          }

          Text("证据材料越完整，主张越有支撑；原件请自行妥善保存")
            .fontSize(11)
            .fontColor("#A5B1BD")
            .width("100%")
            .textAlign(TextAlign.Center)
            .margin({ top: 8, bottom: 24 })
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
