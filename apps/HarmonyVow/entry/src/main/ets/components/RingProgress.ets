@Component
export struct RingProgress {
  @Prop @Watch('onProgressChange') progress: number = 0;
  @Prop size: number = 150;
  @Prop ringColor: string = '#FF6B8A';
  @Prop trackColor: string = '#F3E9EC';
  @Prop centerText: string = '';
  @Prop centerSub: string = '';

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  onProgressChange(): void {
    this.draw();
  }

  private draw(): void {
    if (!this.ready) {
      return;
    }
    const size: number = this.size;
    const lineWidth: number = size >= 140 ? 12 : 10;
    const cx: number = size / 2;
    const cy: number = size / 2;
    const r: number = size / 2 - lineWidth;
    this.ctx.clearRect(0, 0, size, size);

    this.ctx.beginPath();
    this.ctx.arc(cx, cy, r, 0, Math.PI * 2);
    this.ctx.strokeStyle = this.trackColor;
    this.ctx.lineWidth = lineWidth;
    this.ctx.lineCap = 'round';
    this.ctx.stroke();

    let p: number = this.progress;
    if (p < 0) {
      p = 0;
    }
    if (p > 1) {
      p = 1;
    }
    if (p > 0) {
      this.ctx.beginPath();
      this.ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * p);
      this.ctx.strokeStyle = this.ringColor;
      this.ctx.lineWidth = lineWidth;
      this.ctx.lineCap = 'round';
      this.ctx.stroke();
    }
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Canvas(this.ctx)
        .width(this.size)
        .height(this.size)
        .onReady(() => {
          this.ready = true;
          this.draw();
        })
      Column({ space: 2 }) {
        if (this.centerText !== '') {
          Text(this.centerText)
            .fontSize(this.size >= 140 ? 24 : 18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2C2C31')
        }
        if (this.centerSub !== '') {
          Text(this.centerSub)
            .fontSize(11)
            .fontColor('#9A9AA2')
        }
      }
    }
    .width(this.size)
    .height(this.size)
  }
}
