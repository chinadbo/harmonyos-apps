function fmtBarNum(v: number): string {
  return (Math.round(v * 10) / 10).toString();
}

@Component
export struct StatBar {
  @Prop title: string = "";
  @Prop @Watch("onDataChange") labels: string[] = [];
  @Prop @Watch("onDataChange") values: number[] = [];
  @Prop color: string = "#7A4E2D";
  @State ctx: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.ctx);
  @State tick: number = 0;

  onDataChange(propName: string): void {
    this.tick = this.tick + 1;
    this.draw();
  }

  shortLabel(label: string): string {
    if (label === '') {
      return '';
    }
    const parts: string[] = label.split("-");
    if (parts.length === 2 && parts[0].length === 2 && parts[1].length === 2) {
      return parts[0];
    }
    if (label.length <= 5) {
      return label;
    }
    if (parts.length >= 3) {
      return parts[1] + "-" + parts[2];
    }
    if (parts.length === 2) {
      return parts[1];
    }
    return label.substring(label.length - 5);
  }

  draw(): void {
    const w: number = this.canvasCtx.width;
    const h: number = this.canvasCtx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.canvasCtx.clearRect(0, 0, w, h);

    this.canvasCtx.textAlign = 'center';
    this.canvasCtx.textBaseline = 'middle';

    const n: number = this.values.length;
    if (n <= 0) {
      this.canvasCtx.fillStyle = '#7A828C';
      this.canvasCtx.font = '14px sans-serif';
      this.canvasCtx.fillText('暂无数据', w / 2, h / 2);
      return;
    }

    let max: number = 0;
    for (let i = 0; i < n; i++) {
      if (this.values[i] > max) {
        max = this.values[i];
      }
    }
    if (max <= 0) {
      max = 1;
    }

    const baseY: number = h - 24;
    const slot: number = w / n;
    const barW: number = slot * 0.55;

    for (let i = 0; i < n; i++) {
      const v: number = this.values[i];
      const barH: number = v > 0 ? v / max * (h - 40) : 0;
      const x: number = i * slot + (slot - barW) / 2;

      if (barH > 0) {
        this.canvasCtx.fillStyle = this.color;
        this.canvasCtx.fillRect(x, baseY - barH, barW, barH);
      }

      this.canvasCtx.fillStyle = '#7A828C';
      this.canvasCtx.font = '11px sans-serif';
      this.canvasCtx.fillText(fmtBarNum(v), x + barW / 2, baseY - barH - 8);

      const lbl: string = i < this.labels.length ? this.labels[i] : '';
      this.canvasCtx.font = '10px sans-serif';
      this.canvasCtx.fillText(this.shortLabel(lbl), x + barW / 2, h - 8);
    }
  }

  build() {
    Column() {
      if (this.title !== '') {
        Text(this.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .width('100%')
          .margin({ bottom: 8 })
      }

      Canvas(this.canvasCtx)
        .width('100%')
        .height(180)
        .onReady(() => {
          this.draw();
        })
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .padding(14)
    .margin({ bottom: 12 })
  }
}
