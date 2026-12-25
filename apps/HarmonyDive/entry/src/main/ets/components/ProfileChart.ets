@Component
export struct ProfileChart {
  @Prop maxDepth: number = 0;
  @Prop durationMin: number = 0;
  @Prop safetyStop: boolean = false;
  @State ctx: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.ctx);
  @State tick: number = 0;

  private fmt(v: number): string {
    return (Math.round(v * 10) / 10).toString();
  }

  draw(): void {
    const w: number = this.canvasCtx.width;
    const h: number = this.canvasCtx.height;
    this.canvasCtx.clearRect(0, 0, w, h);

    const left: number = 28;
    const top: number = 14;
    const right: number = 10;
    const bottom: number = 22;
    const pw: number = w - left - right;
    const ph: number = h - top - bottom;
    const dmax: number = this.maxDepth > 0 ? this.maxDepth : 10;
    const tmax: number = this.durationMin > 0 ? this.durationMin : 30;

    this.canvasCtx.strokeStyle = "#E6EDF3";
    this.canvasCtx.lineWidth = 1;
    for (let i = 0; i < 5; i++) {
      const x: number = left + pw * i / 4;
      this.canvasCtx.beginPath();
      this.canvasCtx.moveTo(x, top);
      this.canvasCtx.lineTo(x, top + ph);
      this.canvasCtx.stroke();
    }
    for (let i = 0; i < 4; i++) {
      const y: number = top + ph * i / 3;
      this.canvasCtx.beginPath();
      this.canvasCtx.moveTo(left, y);
      this.canvasCtx.lineTo(left + pw, y);
      this.canvasCtx.stroke();
    }

    this.canvasCtx.fillStyle = "#7A8A99";
    this.canvasCtx.font = "9px sans-serif";
    this.canvasCtx.textAlign = "left";
    this.canvasCtx.textBaseline = "middle";
    this.canvasCtx.fillText("0", 4, top);
    this.canvasCtx.fillText(this.fmt(dmax / 2) + "m", 4, top + ph * 0.5);
    this.canvasCtx.fillText(this.fmt(dmax) + "m", 4, top + ph);

    this.canvasCtx.textBaseline = "top";
    this.canvasCtx.textAlign = "left";
    this.canvasCtx.fillText("0", left, top + ph + 6);
    this.canvasCtx.textAlign = "center";
    this.canvasCtx.fillText(this.fmt(tmax / 2) + "min", left + pw * 0.5, top + ph + 6);
    this.canvasCtx.textAlign = "right";
    this.canvasCtx.fillText(this.fmt(tmax) + "min", left + pw, top + ph + 6);

    const x0: number = left;
    const x1: number = left + pw * 0.25;
    const x2: number = left + pw * 0.80;
    const x3: number = left + pw;
    const safeY: number = top + ph * 5 / dmax;

    this.canvasCtx.beginPath();
    this.canvasCtx.moveTo(x0, top);
    this.canvasCtx.lineTo(x1, top + ph);
    this.canvasCtx.lineTo(x2, top + ph);
    if (this.safetyStop && dmax >= 12) {
      this.canvasCtx.lineTo(x2, safeY);
      this.canvasCtx.lineTo(left + pw * 0.88, safeY);
    }
    this.canvasCtx.lineTo(x3, top);
    this.canvasCtx.lineTo(x3, top + ph);
    this.canvasCtx.lineTo(x0, top + ph);
    this.canvasCtx.closePath();
    this.canvasCtx.fillStyle = "rgba(23,162,184,0.18)";
    this.canvasCtx.fill();

    this.canvasCtx.beginPath();
    this.canvasCtx.moveTo(x0, top);
    this.canvasCtx.lineTo(x1, top + ph);
    this.canvasCtx.lineTo(x2, top + ph);
    if (this.safetyStop && dmax >= 12) {
      this.canvasCtx.lineTo(x2, safeY);
      this.canvasCtx.lineTo(left + pw * 0.88, safeY);
    }
    this.canvasCtx.lineTo(x3, top);
    this.canvasCtx.strokeStyle = "#0E5C8A";
    this.canvasCtx.lineWidth = 2;
    this.canvasCtx.stroke();

    this.canvasCtx.beginPath();
    this.canvasCtx.arc(x1, top + ph, 3, 0, Math.PI * 2);
    this.canvasCtx.fillStyle = "#0E5C8A";
    this.canvasCtx.fill();
    this.canvasCtx.font = "10px sans-serif";
    this.canvasCtx.textAlign = "left";
    this.canvasCtx.textBaseline = "bottom";
    this.canvasCtx.fillText(this.fmt(dmax) + "m", x1 + 6, top + ph - 6);
  }

  build() {
    Column() {
      Canvas(this.ctx)
        .width("100%")
        .height(200)
        .onReady(() => {
          this.draw();
        })
    }
    .width("100%")
  }
}
