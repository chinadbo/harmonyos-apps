import router from "@ohos.router";
import promptAction from "@ohos.promptAction";
import common from "@ohos.app.ability.common";
import preferences from "@ohos.data.preferences";
import { Project } from "../model/Project";
import { ChartSymbol } from "../model/StitchTerm";
import { CHART_SYMBOLS } from "../data/StitchTerms";
import { ProjectDao } from "../db/ProjectDao";
import { ChartCodec } from "../service/ChartCodec";

const SETTINGS_NAME: string = "knit_settings";
const CELL: number = 32;
const LEFT_W: number = 24;
const TOP_H: number = 24;
const CANVAS_SIZE: number = LEFT_W + ChartCodec.GRID * CELL;
const HISTORY_LIMIT: number = 10;

@Entry
@Component
struct ChartEdit {
  @State projectId: number = 0;
  @State pname: string = "";
  @State grid: string[][] = ChartCodec.emptyGrid();
  @State selected: string = "K";
  @State ctx: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.ctx);
  @State tick: number = 0;
  private history: string[] = [];

  async aboutToAppear(): Promise<void> {
    const params: Record<string, Object> | undefined = router.getParams() as Record<string, Object>;
    if (params) {
      const raw: Object | undefined = params["id"];
      if (raw) {
        this.projectId = raw as number;
      }
    }
    if (this.projectId > 0) {
      const p: Project | null = await ProjectDao.queryById(this.projectId);
      if (p !== null) {
        this.pname = p.name;
      }
      try {
        const pref: preferences.Preferences = await preferences.getPreferences(
          getContext(this) as common.UIAbilityContext, SETTINGS_NAME);
        const saved: string = (await pref.get("chart_" + this.projectId, "")) as string;
        if (saved !== "") {
          this.grid = ChartCodec.decode(saved);
        }
      } catch (e) {
        const err = e as Error;
        console.error("[ChartEdit] load chart failed: " + err.message);
      }
    }
  }

  draw(): void {
    const w: number = this.canvasCtx.width;
    const h: number = this.canvasCtx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    const n: number = ChartCodec.GRID;
    this.canvasCtx.clearRect(0, 0, w, h);
    this.canvasCtx.fillStyle = '#FFFFFF';
    this.canvasCtx.fillRect(0, 0, w, h);

    this.canvasCtx.fillStyle = '#F0E8DE';
    if (this.selected !== ' ') {
      for (let r = 0; r < n; r++) {
        for (let c = 0; c < n; c++) {
          if (this.grid[r][c] === this.selected) {
            this.canvasCtx.fillRect(LEFT_W + c * CELL, TOP_H + r * CELL, CELL, CELL);
          }
        }
      }
    }

    this.canvasCtx.strokeStyle = '#DCE3EA';
    this.canvasCtx.lineWidth = 1;
    for (let i = 0; i <= n; i++) {
      this.canvasCtx.beginPath();
      this.canvasCtx.moveTo(LEFT_W, TOP_H + i * CELL);
      this.canvasCtx.lineTo(LEFT_W + n * CELL, TOP_H + i * CELL);
      this.canvasCtx.stroke();
      this.canvasCtx.beginPath();
      this.canvasCtx.moveTo(LEFT_W + i * CELL, TOP_H);
      this.canvasCtx.lineTo(LEFT_W + i * CELL, TOP_H + n * CELL);
      this.canvasCtx.stroke();
    }

    this.canvasCtx.textAlign = 'center';
    this.canvasCtx.textBaseline = 'middle';
    this.canvasCtx.fillStyle = '#7A828C';
    this.canvasCtx.font = '12px sans-serif';
    for (let r = 0; r < n; r++) {
      this.canvasCtx.fillText((n - 1 - r).toString(), LEFT_W / 2, TOP_H + r * CELL + CELL / 2);
    }

    for (let r = 0; r < n; r++) {
      for (let c = 0; c < n; c++) {
        const sym: ChartSymbol = ChartCodec.symbolOf(this.grid[r][c]);
        this.canvasCtx.fillStyle = sym.color;
        this.canvasCtx.font = '16px sans-serif';
        this.canvasCtx.fillText(sym.glyph, LEFT_W + c * CELL + CELL / 2, TOP_H + r * CELL + CELL / 2);
      }
    }
  }

  pushHistory(): void {
    this.history.push(ChartCodec.encode(this.grid));
    if (this.history.length > HISTORY_LIMIT) {
      this.history.shift();
    }
  }

  clearGrid(): void {
    this.pushHistory();
    this.grid = ChartCodec.emptyGrid();
    this.tick++;
    this.draw();
  }

  undo(): void {
    if (this.history.length === 0) {
      return;
    }
    const prev: string = this.history.pop() as string;
    this.grid = ChartCodec.decode(prev);
    this.tick++;
    this.draw();
  }

  async save(): Promise<void> {
    try {
      const pref: preferences.Preferences = await preferences.getPreferences(
        getContext(this) as common.UIAbilityContext, SETTINGS_NAME);
      await pref.put("chart_" + this.projectId, ChartCodec.encode(this.grid));
      await pref.flush();
      promptAction.showToast({ message: "已保存" });
      router.back();
    } catch (e) {
      const err = e as Error;
      console.error("[ChartEdit] save chart failed: " + err.message);
      promptAction.showToast({ message: "保存失败" });
    }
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
        Text("图解 · " + this.pname)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text("保存")
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#7A4E2D')
          .borderRadius(8)
          .padding({ left: 14, right: 14, top: 7, bottom: 7 })
          .onClick(() => {
            this.save();
          })
      }
      .width('100%')
      .height(48)

      Scroll() {
        Row() {
          ForEach(CHART_SYMBOLS, (item: ChartSymbol) => {
            Column() {
              Text(item.glyph)
                .fontSize(18)
                .fontColor(item.color)
              Text(item.name)
                .fontSize(10)
                .fontColor('#7A828C')
                .margin({ top: 2 })
            }
            .width(52)
            .padding({ top: 6, bottom: 6 })
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .border({
              width: this.selected === item.code ? 2 : 1,
              color: this.selected === item.code ? '#7A4E2D' : '#ECEFF3'
            })
            .margin({ right: 8 })
            .onClick(() => {
              this.selected = item.code;
            })
          }, (item: ChartSymbol) => item.code)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .margin({ top: 4 })

      Scroll() {
        Scroll() {
          Canvas(this.canvasCtx)
            .width(CANVAS_SIZE)
            .height(CANVAS_SIZE)
            .onReady(() => {
              this.draw();
            })
            .onClick((e: ClickEvent) => {
              const cell: number = Math.floor((e.x - LEFT_W) / CELL);
              const row: number = Math.floor((e.y - TOP_H) / CELL);
              if (cell < 0 || cell >= ChartCodec.GRID || row < 0 || row >= ChartCodec.GRID) {
                return;
              }
              this.pushHistory();
              this.grid[row][cell] = this.selected;
              this.grid = this.grid.slice();
              this.tick++;
              this.draw();
            })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
      .margin({ top: 8 })

      Row() {
        Button("清空")
          .fontSize(14)
          .fontColor('#C0392B')
          .backgroundColor('#FFFFFF')
          .height(42)
          .layoutWeight(1)
          .margin({ right: 12 })
          .onClick(() => {
            this.clearGrid();
          })
        Button("撤销")
          .fontSize(14)
          .fontColor('#7A4E2D')
          .backgroundColor('#FFFFFF')
          .height(42)
          .layoutWeight(1)
          .onClick(() => {
            this.undo();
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
