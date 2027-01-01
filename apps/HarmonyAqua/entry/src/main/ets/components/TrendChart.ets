import { ChartPoint } from '../model/ChartPoint';
import { NumUtil } from '../util/NumUtil';

@Component
export struct TrendChart {
  @Prop points: ChartPoint[] = [];
  @Prop title: string = "";
  @Prop unit: string = "";
  @Prop warnLine: number = 0;
  @Prop dangerLine: number = 0;
  @Prop accent: string = "#17A2B8";
  @Prop @Watch("onDataChange") dataTick: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  onDataChange(propName: string): void {
    if (this.ready) {
      this.draw();
    }
  }

  build() {
    Column() {
      if (this.title !== "" || this.unit !== "") {
        Row() {
          Text(this.title)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor("#12222B")
          if (this.unit !== "") {
            Text("（" + this.unit + "）")
              .fontSize(11)
              .fontColor("#7A8A99")
              .margin({ left: 4 })
          }
        }
        .width("100%")
        .alignItems(VerticalAlign.Center)
        .margin({ bottom: 6 })
      }

      Canvas(this.ctx)
        .width("100%")
        .height(180)
        .onReady(() => {
          this.ready = true;
          this.draw();
        })
    }
    .width("100%")
    .alignItems(HorizontalAlign.Start)
  }

  private draw(): void {
    const ctx = this.ctx;
    let w = ctx.width;
    let h = ctx.height;
    if (!(w > 0)) {
      w = 300;
    }
    if (!(h > 0)) {
      h = 180;
    }
    ctx.clearRect(0, 0, w, h);

    const n = this.points.length;
    if (n === 0) {
      ctx.fillStyle = "#A0AEB8";
      ctx.font = "14px sans-serif";
      ctx.textAlign = "center";
      ctx.fillText("暂无数据", w / 2, h / 2);
      return;
    }

    let minVal = this.points[0].value;
    let maxVal = this.points[0].value;
    for (let i = 0; i < n; i++) {
      const v = this.points[i].value;
      if (v < minVal) {
        minVal = v;
      }
      if (v > maxVal) {
        maxVal = v;
      }
    }
    if (this.warnLine > 0 && this.warnLine > maxVal) {
      maxVal = this.warnLine;
    }
    if (this.dangerLine > 0 && this.dangerLine > maxVal) {
      maxVal = this.dangerLine;
    }
    if (minVal === maxVal) {
      maxVal = minVal + 1;
    }
    const span0 = maxVal - minVal;
    minVal = minVal - span0 * 0.1;
    maxVal = maxVal + span0 * 0.1;
    const span = maxVal - minVal;

    const left = 36;
    const right = 10;
    const top = 14;
    const bottom = 24;
    const plotW = w - left - right;
    const plotH = h - top - bottom;

    const xs: number[] = [];
    const ys: number[] = [];
    for (let i = 0; i < n; i++) {
      const x = n === 1 ? left + plotW / 2 : left + plotW * i / (n - 1);
      const y = top + (maxVal - this.points[i].value) / span * plotH;
      xs.push(x);
      ys.push(y);
    }

    ctx.lineWidth = 1;
    ctx.strokeStyle = "#E3EDF1";
    ctx.fillStyle = "#A0AEB8";
    ctx.font = "10px sans-serif";
    ctx.textAlign = "right";
    const midVal = (minVal + maxVal) / 2;
    for (let i = 0; i < 3; i++) {
      let val = minVal;
      if (i === 0) {
        val = maxVal;
      } else if (i === 1) {
        val = midVal;
      }
      const gy = top + (maxVal - val) / span * plotH;
      ctx.beginPath();
      ctx.moveTo(left, gy);
      ctx.lineTo(left + plotW, gy);
      ctx.stroke();
      ctx.fillText(NumUtil.fmt(val, 1), left - 4, gy + 3);
    }

    ctx.setLineDash([4, 4]);
    ctx.lineWidth = 1;
    if (this.warnLine > 0 && this.warnLine >= minVal && this.warnLine <= maxVal) {
      const wy = top + (maxVal - this.warnLine) / span * plotH;
      ctx.strokeStyle = "#D98C1F";
      ctx.beginPath();
      ctx.moveTo(left, wy);
      ctx.lineTo(left + plotW, wy);
      ctx.stroke();
    }
    if (this.dangerLine > 0 && this.dangerLine >= minVal && this.dangerLine <= maxVal) {
      const dy = top + (maxVal - this.dangerLine) / span * plotH;
      ctx.strokeStyle = "#E5484D";
      ctx.beginPath();
      ctx.moveTo(left, dy);
      ctx.lineTo(left + plotW, dy);
      ctx.stroke();
    }
    ctx.setLineDash([]);

    ctx.beginPath();
    for (let i = 0; i < n; i++) {
      if (i === 0) {
        ctx.moveTo(xs[i], ys[i]);
      } else {
        ctx.lineTo(xs[i], ys[i]);
      }
    }
    ctx.strokeStyle = this.accent;
    ctx.lineWidth = 2;
    ctx.stroke();

    for (let i = 0; i < n; i++) {
      ctx.beginPath();
      ctx.arc(xs[i], ys[i], 2.5, 0, Math.PI * 2);
      ctx.fillStyle = this.accent;
      ctx.fill();
    }

    const labelIdx: number[] = [];
    if (n <= 4) {
      for (let i = 0; i < n; i++) {
        labelIdx.push(i);
      }
    } else {
      labelIdx.push(0);
      labelIdx.push(Math.round((n - 1) / 3));
      labelIdx.push(Math.round((n - 1) * 2 / 3));
      labelIdx.push(n - 1);
    }
    ctx.fillStyle = "#A0AEB8";
    ctx.font = "10px sans-serif";
    ctx.textAlign = "center";
    for (let i = 0; i < labelIdx.length; i++) {
      const idx = labelIdx[i];
      ctx.fillText(this.points[idx].label, xs[idx], h - 6);
    }
  }
}
