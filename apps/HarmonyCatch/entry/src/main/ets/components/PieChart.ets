@Component
export struct PieChart {
  @Prop @Watch('redraw') names: string[] = [];
  @Prop @Watch('redraw') values: number[] = [];
  @Prop @Watch('redraw') colors: string[] = [];
  @Prop size: number = 190;
  @Prop centerTitle: string = '总计';
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  redraw(): void {
    if (this.ready) {
      this.draw();
    }
  }

  build() {
    Canvas(this.ctx)
      .width(this.size)
      .height(this.size)
      .onReady(() => {
        this.ready = true;
        this.draw();
      })
      .onAreaChange(() => {
        this.redraw();
      })
  }

  private draw(): void {
    const size = this.size;
    const cx = size / 2;
    const cy = size / 2;
    const radius = size / 2 - 8;
    const inner = radius * 0.56;
    const ctx = this.ctx;
    ctx.clearRect(0, 0, size, size);

    let total = 0;
    for (let i = 0; i < this.values.length; i++) {
      total += this.values[i];
    }

    if (total <= 0) {
      ctx.font = '13px sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillStyle = '#A9BABF';
      ctx.fillText('暂无数据', cx, cy);
      return;
    }

    let start = -Math.PI / 2;
    for (let i = 0; i < this.values.length; i++) {
      const sweep = this.values[i] / total * Math.PI * 2;
      if (sweep <= 0) {
        continue;
      }
      ctx.beginPath();
      ctx.moveTo(cx, cy);
      ctx.arc(cx, cy, radius, start, start + sweep);
      ctx.closePath();
      ctx.fillStyle = this.colors.length > 0 ? this.colors[i % this.colors.length] : '#2F7E86';
      ctx.fill();
      start += sweep;
    }

    ctx.beginPath();
    ctx.arc(cx, cy, inner, 0, Math.PI * 2);
    ctx.fillStyle = '#FFFFFF';
    ctx.fill();

    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillStyle = '#1E3A43';
    ctx.font = 'bold 20px sans-serif';
    ctx.fillText(Math.round(total).toString(), cx, cy - 6);
    ctx.fillStyle = '#8AA0A6';
    ctx.font = '10px sans-serif';
    ctx.fillText(this.centerTitle, cx, cy + 14);
  }
}
