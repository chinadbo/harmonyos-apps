@Component
export struct BarRank {
  @Prop @Watch('redraw') names: string[] = [];
  @Prop @Watch('redraw') values: number[] = [];
  @Prop chartWidth: number = 300;
  @Prop color: string = '#2F7E86';
  @Prop unit: string = '尾';
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  redraw(): void {
    if (this.ready) {
      this.draw();
    }
  }

  chartHeight(): number {
    if (this.names.length === 0) {
      return 64;
    }
    return this.names.length * 32 + 14;
  }

  build() {
    Canvas(this.ctx)
      .width(this.chartWidth)
      .height(this.chartHeight())
      .onReady(() => {
        this.ready = true;
        this.draw();
      })
      .onAreaChange(() => {
        this.redraw();
      })
  }

  private draw(): void {
    const width = this.chartWidth;
    const height = this.chartHeight();
    const ctx = this.ctx;
    ctx.clearRect(0, 0, width, height);

    const n = this.names.length;
    if (n === 0) {
      ctx.font = '13px sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillStyle = '#A9BABF';
      ctx.fillText('暂无排行数据', width / 2, height / 2);
      return;
    }

    let max = 0;
    for (let i = 0; i < this.values.length; i++) {
      if (this.values[i] > max) {
        max = this.values[i];
      }
    }
    if (max <= 0) {
      max = 1;
    }

    const rowH = 32;
    const left = 8;
    const rankW = 18;
    const nameW = 62;
    const valueW = 42;
    const barX = left + rankW + nameW;
    const barW = width - barX - valueW;

    for (let i = 0; i < n; i++) {
      const y = 7 + i * rowH;
      const centerY = y + 14;

      ctx.textBaseline = 'middle';
      ctx.textAlign = 'left';
      ctx.font = '11px sans-serif';
      ctx.fillStyle = '#A9BABF';
      ctx.fillText((i + 1).toString(), left, centerY);

      ctx.font = '12px sans-serif';
      ctx.fillStyle = '#445C63';
      ctx.fillText(this.shortName(this.names[i]), left + rankW, centerY);

      ctx.fillStyle = '#EDF4F5';
      ctx.fillRect(barX, y + 6, barW, 14);

      const ratio = Math.max(0, Math.min(1, this.values[i] / max));
      ctx.fillStyle = this.color;
      ctx.fillRect(barX, y + 6, Math.max(2, barW * ratio), 14);

      ctx.textAlign = 'right';
      ctx.font = '11px sans-serif';
      ctx.fillStyle = '#1E3A43';
      ctx.fillText(`${this.values[i]}${this.unit}`, width - 4, centerY);
    }
  }

  private shortName(name: string): string {
    if (name.length <= 5) {
      return name;
    }
    return `${name.substring(0, 5)}…`;
  }
}
