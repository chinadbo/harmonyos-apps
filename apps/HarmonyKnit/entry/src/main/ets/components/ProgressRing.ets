@Component
export struct ProgressRing {
  @Prop percent: number = 0;
  @Prop label: string = "";
  @Prop valueText: string = "";
  @Prop size: number = 180;
  @Prop ringColor: string = "#7A4E2D";
  @State ctx: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.ctx);
  @State tick: number = 0;

  @Watch("percent")
  onPercentChange(propName: string): void {
    this.draw();
  }

  aboutToAppear(): void {
    this.tick = this.tick + 1;
    this.draw();
  }

  draw(): void {
    const c: number = this.size / 2;
    const radius: number = this.size / 2 - 10;
    const lineWidth: number = 14;
    this.canvasCtx.clearRect(0, 0, this.size, this.size);

    this.canvasCtx.beginPath();
    this.canvasCtx.lineWidth = lineWidth;
    this.canvasCtx.strokeStyle = '#ECEFF3';
    this.canvasCtx.arc(c, c, radius, -Math.PI / 2, Math.PI * 1.5);
    this.canvasCtx.stroke();

    const pct: number = Math.min(100, Math.max(0, this.percent));
    if (pct > 0) {
      this.canvasCtx.beginPath();
      this.canvasCtx.lineWidth = lineWidth;
      this.canvasCtx.strokeStyle = this.ringColor;
      this.canvasCtx.lineCap = 'round';
      this.canvasCtx.arc(c, c, radius, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * pct / 100);
      this.canvasCtx.stroke();
    }

    this.canvasCtx.textAlign = 'center';
    this.canvasCtx.textBaseline = 'middle';
    this.canvasCtx.fillStyle = '#1B1F24';
    this.canvasCtx.font = 'bold 28px sans-serif';
    this.canvasCtx.fillText(this.valueText, c, this.label !== '' ? c - 10 : c);

    if (this.label !== '') {
      this.canvasCtx.fillStyle = '#7A828C';
      this.canvasCtx.font = '12px sans-serif';
      this.canvasCtx.fillText(this.label, c, c + 20);
    }
  }

  build() {
    Stack() {
      Canvas(this.canvasCtx)
        .width(this.size)
        .height(this.size)
        .onReady(() => {
          this.draw();
        })
    }
    .width(this.size)
    .height(this.size)
  }
}
