@Component
export struct StatBar {
  @Prop title: string = '';
  @Prop labels: string[] = [];
  @Prop values: number[] = [];
  @Prop color: string = '#8B5A2B';
  @State private ctx: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.ctx);

  private draw(): void {
    const c = this.canvasCtx;
    const w = c.width;
    const h = c.height;
    const n = this.values.length;
    c.clearRect(0, 0, w, h);
    if (n === 0 || w <= 0 || h <= 0) {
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

    const topPad: number = 22;
    const bottomH: number = 22;
    const chartH: number = h - topPad - bottomH;
    const slot: number = w / n;
    const barW: number = slot * 0.6;

    c.save();
    for (let i = 0; i < n; i++) {
      const x: number = slot * i + (slot - barW) / 2;
      const barH: number = this.values[i] / max * chartH;
      const y: number = topPad + chartH - barH;

      c.fillStyle = this.color;
      c.fillRect(x, y, barW, barH);

      c.textAlign = 'center';
      c.fillStyle = '#1B1F24';
      c.font = '11px sans-serif';
      c.fillText(`${this.values[i]}`, x + barW / 2, y - 5);

      const label: string = i < this.labels.length ? this.labels[i] : '';
      c.fillStyle = '#7A828C';
      c.fillText(label, x + barW / 2, h - 6);
    }
    c.restore();
  }

  build() {
    Column() {
      if (this.title !== '') {
        Row() {
          Text(this.title)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1B1F24')
        }
        .width('100%')
        .margin({ bottom: 6 })
      }
      Canvas(this.canvasCtx)
        .width('100%')
        .height(180)
        .onReady(() => {
          this.draw();
        })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
