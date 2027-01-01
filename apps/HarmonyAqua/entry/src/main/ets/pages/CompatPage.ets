import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { SpeciesItem, SpeciesRepo } from '../data/Species';
import { CompatResult } from '../model/CompatResult';
import { Compat } from '../util/Compat';
import { Chip } from '../components/Chip';
import { SpeciesCard } from '../components/SpeciesCard';
import { CompatCard } from '../components/CompatCard';
import { EmptyView } from '../components/EmptyView';

@Entry
@Component
export struct CompatPage {
  @State selected: string[] = [];
  @State all: SpeciesItem[] = [];
  @State list: SpeciesItem[] = [];
  @State result: CompatResult = new CompatResult();
  @State shown: boolean = false;
  @State keyword: string = "";

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    let preselect = "";
    if (params !== null && params !== undefined) {
      const raw = params["preselect"];
      if (raw !== undefined && raw !== null) {
        preselect = raw.toString();
      }
    }
    this.all = SpeciesRepo.all();
    if (preselect !== "" && !this.isSelected(preselect)) {
      const next: string[] = [];
      for (let i = 0; i < this.selected.length; i++) {
        next.push(this.selected[i]);
      }
      next.push(preselect);
      this.selected = next;
    }
    this.applyFilter();
  }

  private applyFilter(): void {
    this.list = SpeciesRepo.search(this.keyword);
  }

  private isSelected(id: string): boolean {
    for (let i = 0; i < this.selected.length; i++) {
      if (this.selected[i] === id) {
        return true;
      }
    }
    return false;
  }

  private nameOf(id: string): string {
    const s = SpeciesRepo.byId(id);
    return s !== null ? s.name : id;
  }

  private afterSelectionChange(): void {
    if (this.shown) {
      this.shown = false;
      promptAction.showToast({ message: "选择已变化，请重新检查" });
    }
  }

  private removeId(id: string): void {
    const next: string[] = [];
    for (let i = 0; i < this.selected.length; i++) {
      if (this.selected[i] !== id) {
        next.push(this.selected[i]);
      }
    }
    this.selected = next;
    this.afterSelectionChange();
  }

  private toggle(s: SpeciesItem): void {
    if (this.isSelected(s.id)) {
      this.removeId(s.id);
      return;
    }
    if (this.selected.length >= 5) {
      promptAction.showToast({ message: "最多选择 5 个物种" });
      return;
    }
    const next: string[] = [];
    for (let i = 0; i < this.selected.length; i++) {
      next.push(this.selected[i]);
    }
    next.push(s.id);
    this.selected = next;
    this.afterSelectionChange();
  }

  private startCheck(): void {
    if (this.selected.length === 0) {
      promptAction.showToast({ message: "请先选择至少一个物种" });
      return;
    }
    const chosen: SpeciesItem[] = [];
    for (let i = 0; i < this.selected.length; i++) {
      const it = SpeciesRepo.byId(this.selected[i]);
      if (it !== null) {
        chosen.push(it);
      }
    }
    this.result = Compat.checkCompat(chosen);
    this.shown = true;
  }

  @Builder
  navBar() {
    Row() {
      Text("← 返回")
        .fontSize(14)
        .fontColor("#0B6E8A")
        .width(64)
        .padding({ top: 6, bottom: 6 })
        .onClick(() => {
          router.back();
        })
      Text("混养兼容检查")
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor("#12222B")
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Text("")
        .width(64)
    }
    .width("100%")
    .alignItems(VerticalAlign.Center)
    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    .backgroundColor("#FFFFFF")
  }

  build() {
    Column() {
      this.navBar()

      Scroll() {
        Column() {
          Text("混养兼容检查")
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor("#12222B")
            .width("100%")
          Text("已选 " + this.selected.length + " / 5 个物种，选 2 个以上开始检查")
            .fontSize(12)
            .fontColor("#7A8A99")
            .width("100%")
            .margin({ top: 4 })

          if (this.selected.length > 0) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.selected, (id: string) => {
                Row() {
                  Chip({
                    label: this.nameOf(id) + " ×",
                    selected: true,
                    onTap: () => {
                      this.removeId(id);
                    }
                  })
                }
                .margin({ right: 8, bottom: 8 })
              }, (id: string) => id + "_" + this.selected.length)
            }
            .width("100%")
            .margin({ top: 10 })
          } else {
            Text("尚未选择物种，点下方列表勾选")
              .fontSize(12)
              .fontColor("#A0AEB8")
              .width("100%")
              .margin({ top: 10, bottom: 2 })
          }

          Search({ value: this.keyword, placeholder: "搜索名称 / 学名 / 分组" })
            .width("100%")
            .height(40)
            .margin({ top: 8, bottom: 10 })
            .onChange((v: string) => {
              this.keyword = v;
              this.applyFilter();
            })

          if (this.list.length === 0) {
            EmptyView({
              icon: "🔍",
              text: "没有找到匹配的物种",
              hint: "换个关键词试试"
            })
          } else {
            Column() {
              ForEach(this.list, (s: SpeciesItem) => {
                Column() {
                  SpeciesCard({
                    item: s,
                    selectable: true,
                    selected: this.isSelected(s.id),
                    onTap: () => {
                      this.toggle(s);
                    }
                  })
                }
                .margin({ bottom: 8 })
              }, (s: SpeciesItem) => s.id + "_" + (this.isSelected(s.id) ? "1" : "0") + "_" + this.selected.length)
            }
            .width("100%")
          }

          Button("开始检查")
            .width("100%")
            .height(44)
            .fontSize(15)
            .fontColor("#FFFFFF")
            .backgroundColor("#0B6E8A")
            .borderRadius(12)
            .margin({ top: 4 })
            .onClick(() => {
              this.startCheck();
            })

          if (this.shown) {
            Text("检查结果")
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor("#12222B")
              .width("100%")
              .margin({ top: 16, bottom: 8 })
            Column() {
              CompatCard({ result: this.result })
            }
            .width("100%")
            .margin({ bottom: 12 })
          }
        }
        .width("100%")
        .padding({ left: 14, right: 14, top: 14, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
      }
      .width("100%")
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F2F7F9")
  }
}
