export class RingSegment {
  value: number = 0;
  color: string = '#FF6B8A';
  label: string = '';
}

@Component
export struct BudgetRing {
  @Prop @Watch('onSegmentsChange') segments: RingSegment[] = [];
  @Prop size: number = 160;
  @Prop centerText: string = '';
  @Prop centerSub: string = '';

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  onSegmentsChange(): void {
    this.draw();
  }

  private draw(): void {
    if (!this.ready) {
      return;
    }
    const size: number = this.size;
    const cx: number = size / 2;
    const cy: number = size / 2;
    const r: number = size / 2 - 8;
    this.ctx.clearRect(0, 0, size, size);

    let total: number = 0;
    for (let i = 0; i < this.segments.length; i++) {
      if (this.segments[i].value > 0) {
        total += this.segments[i].value;
      }
    }

    if (total <= 0) {
      this.ctx.beginPath();
      this.ctx.arc(cx, cy, r, 0, Math.PI * 2);
      this.ctx.fillStyle = '#F1E7EA';
      this.ctx.fill();
    } else {
      let start: number = -Math.PI / 2;
      for (let i = 0; i < this.segments.length; i++) {
        const seg: RingSegment = this.segments[i];
        if (seg.value <= 0) {
          continue;
        }
        const sweep: number = Math.PI * 2 * (seg.value / total);
        this.ctx.beginPath();
        this.ctx.moveTo(cx, cy);
        this.ctx.arc(cx, cy, r, start, start + sweep);
        this.ctx.closePath();
        this.ctx.fillStyle = seg.color;
        this.ctx.fill();
        start += sweep;
      }
    }

    this.ctx.beginPath();
    this.ctx.arc(cx, cy, r * 0.58, 0, Math.PI * 2);
    this.ctx.fillStyle = '#FFFFFF';
    this.ctx.fill();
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
            .fontSize(17)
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
