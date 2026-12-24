import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import { Yarn, YARN_MATERIALS } from "../model/Yarn";
import { YarnDao } from "../db/YarnDao";
import { nowTs } from "../util/DateUtil";

@Entry
@Component
struct YarnEdit {
  @State y: Yarn = new Yarn();
  @State isEdit: boolean = false;

  async aboutToAppear(): Promise<void> {
    const params: Record<string, Object> | undefined = router.getParams() as Record<string, Object>;
    if (params) {
      const raw: Object | undefined = params["id"];
      if (raw) {
        const id: number = raw as number;
        const found: Yarn | null = await YarnDao.queryById(id);
        if (found !== null) {
          this.y = found;
          this.isEdit = true;
        }
      }
    }
  }

  @Builder
  fieldLabel(text: string) {
    Text(text)
      .fontSize(13)
      .fontColor('#7A828C')
      .width('100%')
      .margin({ top: 12, bottom: 6 })
  }

  async save(): Promise<void> {
    if (this.y.brand.trim() === "" && this.y.colorName.trim() === "") {
      promptAction.showToast({ message: "请填写品牌或颜色名" });
      return;
    }
    if (this.isEdit) {
      await YarnDao.update(this.y);
    } else {
      await YarnDao.insert(this.y);
    }
    AppStorage.setOrCreate("knit_refresh", nowTs());
    promptAction.showToast({ message: "已保存" });
    router.back();
  }

  confirmDelete(): void {
    AlertDialog.show({
      title: "删除线材",
      message: "确定删除「" + this.y.brand + " " + this.y.colorName + "」？",
      primaryButton: {
        value: "取消",
        action: () => {
        }
      },
      secondaryButton: {
        value: "删除",
        fontColor: "#C0392B",
        action: () => {
          this.doDelete();
        }
      }
    });
  }

  async doDelete(): Promise<void> {
    await YarnDao.remove(this.y.id);
    AppStorage.setOrCreate("knit_refresh", nowTs());
    promptAction.showToast({ message: "已删除" });
    router.back();
  }

  build() {
    Column() {
      Row() {
        Text("←")
          .fontSize(22)
          .fontColor('#1B1F24')
          .padding({ right: 12, top: 4, bottom: 4 })
          .onClick(() => {
            router.back();
          })
        Text(this.isEdit ? "编辑线材" : "新增线材")
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
      }
      .width('100%')
      .height(48)

      Scroll() {
        Column() {
          this.fieldLabel("品牌")
          TextInput({ text: this.y.brand, placeholder: "如：Drops" })
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(42)
            .width('100%')
            .padding({ left: 12, right: 12 })
            .onChange((v: string) => {
              this.y.brand = v;
            })

          this.fieldLabel("色号")
          TextInput({ text: this.y.colorCode, placeholder: "如：102" })
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(42)
            .width('100%')
            .padding({ left: 12, right: 12 })
            .onChange((v: string) => {
              this.y.colorCode = v;
            })

          this.fieldLabel("颜色名")
          TextInput({ text: this.y.colorName, placeholder: "如：燕麦色" })
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(42)
            .width('100%')
            .padding({ left: 12, right: 12 })
            .onChange((v: string) => {
              this.y.colorName = v;
            })

          this.fieldLabel("材质")
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(YARN_MATERIALS, (item: string) => {
              Text(item)
                .fontSize(13)
                .fontColor(this.y.material === item ? '#FFFFFF' : '#7A828C')
                .backgroundColor(this.y.material === item ? '#7A4E2D' : '#FFFFFF')
                .borderRadius(14)
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .margin({ right: 8, bottom: 8 })
                .onClick(() => {
                  this.y.material = item;
                })
            }, (item: string) => item)
          }
          .width('100%')

          this.fieldLabel("克重（g）")
          TextInput({
            text: this.y.weightG > 0 ? this.y.weightG.toString() : "",
            placeholder: "购入克重"
          })
            .type(InputType.Number)
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(42)
            .width('100%')
            .padding({ left: 12, right: 12 })
            .onChange((v: string) => {
              this.y.weightG = Number(v);
            })

          this.fieldLabel("米数（m）")
          TextInput({
            text: this.y.lengthM > 0 ? this.y.lengthM.toString() : "",
            placeholder: "购入米数"
          })
            .type(InputType.Number)
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(42)
            .width('100%')
            .padding({ left: 12, right: 12 })
            .onChange((v: string) => {
              this.y.lengthM = Number(v);
            })

          this.fieldLabel("剩余克数（g）")
          TextInput({
            text: this.y.remainingG > 0 ? this.y.remainingG.toString() : "",
            placeholder: "剩余克重"
          })
            .type(InputType.Number)
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(42)
            .width('100%')
            .padding({ left: 12, right: 12 })
            .onChange((v: string) => {
              this.y.remainingG = Number(v);
            })

          this.fieldLabel("建议针号")
          TextInput({ text: this.y.needleSuggest, placeholder: "如 3.5-4.0mm" })
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(42)
            .width('100%')
            .padding({ left: 12, right: 12 })
            .onChange((v: string) => {
              this.y.needleSuggest = v;
            })

          this.fieldLabel("单价")
          TextInput({
            text: this.y.price > 0 ? this.y.price.toString() : "",
            placeholder: "单价"
          })
            .type(InputType.Number)
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(42)
            .width('100%')
            .padding({ left: 12, right: 12 })
            .onChange((v: string) => {
              this.y.price = Number(v);
            })

          this.fieldLabel("购入日期")
          TextInput({ text: this.y.purchaseDate, placeholder: "YYYY-MM-DD" })
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(42)
            .width('100%')
            .padding({ left: 12, right: 12 })
            .onChange((v: string) => {
              this.y.purchaseDate = v;
            })

          this.fieldLabel("色块颜色")
          Row() {
            Row()
              .width(28)
              .height(28)
              .borderRadius(6)
              .backgroundColor(this.y.swatchColor)
              .margin({ right: 10 })
            TextInput({ text: this.y.swatchColor, placeholder: "#8A6D3B" })
              .fontSize(14)
              .placeholderColor('#7A828C')
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .height(42)
              .layoutWeight(1)
              .padding({ left: 12, right: 12 })
              .onChange((v: string) => {
                this.y.swatchColor = v;
              })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          this.fieldLabel("备注")
          TextArea({ text: this.y.note, placeholder: "记录购买渠道、手感、注意事项…" })
            .fontSize(14)
            .placeholderColor('#7A828C')
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .height(90)
            .width('100%')
            .padding({ left: 12, right: 12, top: 10 })
            .onChange((v: string) => {
              this.y.note = v;
            })
        }
        .width('100%')
        .padding({ bottom: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)

      if (this.isEdit) {
        Button("删除")
          .fontSize(14)
          .fontColor('#C0392B')
          .backgroundColor('#FFFFFF')
          .height(42)
          .width('100%')
          .margin({ top: 8 })
          .onClick(() => {
            this.confirmDelete();
          })
      }

      Row() {
        Button("取消")
          .fontSize(15)
          .fontColor('#7A4E2D')
          .backgroundColor('#FFFFFF')
          .height(44)
          .layoutWeight(1)
          .margin({ right: 12 })
          .onClick(() => {
            router.back();
          })
        Button("保存")
          .fontSize(15)
          .fontColor('#FFFFFF')
          .backgroundColor('#7A4E2D')
          .height(44)
          .layoutWeight(1)
          .onClick(() => {
            this.save();
          })
      }
      .width('100%')
      .margin({ top: 8 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F4EF')
    .padding({ left: 16, right: 16, top: 8, bottom: 12 })
  }
}
