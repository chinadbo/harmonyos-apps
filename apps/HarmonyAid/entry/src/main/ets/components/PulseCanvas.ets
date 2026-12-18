@Component
export struct PulseCanvas {
  @Prop @Watch('onPulse') pulse: number = 0;
  @Prop active: boolean = false;
  @Prop color: string = '#E5484D';

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  @State rev: number = 0;

  aboutToAppear(): void {
    this.settings = new RenderingContextSettings(true);
    this.ctx = new CanvasRenderingContext2D(this.settings);
  }

  onPulse(): void {
    this.rev++;
    this.draw();
  }

  private draw(): void {
    const w: number = this.ctx.width;
    const h: number = this.ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.ctx.clearRect(0, 0, w, h);

    const cx: number = w / 2;
    const cy: number = h / 2;

    if (!this.active) {
      this.ctx.globalAlpha = 0.3;
      this.ctx.strokeStyle = this.color;
      this.ctx.lineWidth = 3;
      this.ctx.beginPath();
      this.ctx.arc(cx, cy, 54, 0, Math.PI * 2);
      this.ctx.stroke();

      this.ctx.globalAlpha = 1;
      this.ctx.fillStyle = this.color;
      this.ctx.beginPath();
      this.ctx.arc(cx, cy, 34, 0, Math.PI * 2);
      this.ctx.fill();
      return;
    }

    const phase: number = this.pulse % 14;
    const r0: number = 40 + phase * 6;
    const fade: number = 1 - phase / 14 * 0.5;
    const radii: number[] = [r0, r0 - 16, r0 - 32];

    for (let i: number = 0; i < radii.length; i++) {
      const r: number = radii[i];
      if (r <= 38) {
        continue;
      }
      this.ctx.globalAlpha = (0.15 + i * 0.16) * fade;
      this.ctx.strokeStyle = this.color;
      this.ctx.lineWidth = 3;
      this.ctx.beginPath();
      this.ctx.arc(cx, cy, r, 0, Math.PI * 2);
      this.ctx.stroke();
    }

    this.ctx.globalAlpha = 1;
    this.ctx.fillStyle = this.color;
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, 34, 0, Math.PI * 2);
    this.ctx.fill();
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(200)
      .onReady(() => {
        this.draw();
      })
  }
}
