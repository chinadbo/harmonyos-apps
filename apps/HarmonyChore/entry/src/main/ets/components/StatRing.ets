export interface RingItem {
  label: string;
  value: number;
  color: string;
}

@Component
export struct StatRing {
  @Prop @Watch('onDataChange') items: RingItem[] = [];
  @Prop ringSize: number = 170;
  @Prop centerText: string = '';
  @Prop centerSub: string = '';

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;

  onDataChange(propName: string): void {
    if (this.ready) {
      this.draw();
    }
  }

  private draw(): void {
    if (!this.ready) {
      return;
    }
    const size: number = this.ringSize;
    const cx: number = size / 2;
    const cy: number = size / 2;
    const lineW: number = size * 0.15;
    const r: number = size / 2 - lineW / 2 - 4;
    const ctx: CanvasRenderingContext2D = this.ctx;
    ctx.clearRect(0, 0, size, size);

    let total: number = 0;
    for (let i = 0; i < this.items.length; i++) {
      if (this.items[i].value > 0) {
        total += this.items[i].value;
      }
    }

    ctx.lineWidth = lineW;
    if (total <= 0) {
      ctx.beginPath();
      ctx.strokeStyle = '#E9EFEE';
      ctx.arc(cx, cy, r, 0, Math.PI * 2);
      ctx.stroke();
      return;
    }

    let start: number = -Math.PI / 2;
    for (let i = 0; i < this.items.length; i++) {
      const item: RingItem = this.items[i];
      if (item.value <= 0) {
        continue;
      }
      const sweep: number = Math.PI * 2 * (item.value / total);
      ctx.beginPath();
      ctx.strokeStyle = item.color;
      ctx.arc(cx, cy, r, start, start + sweep);
      ctx.stroke();
      start += sweep;
    }
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Canvas(this.ctx)
        .width(this.ringSize)
        .height(this.ringSize)
        .onReady(() => {
          this.ready = true;
          this.draw();
        })
      Column({ space: 2 }) {
        if (this.centerText !== '') {
          Text(this.centerText)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2A2E')
        }
        if (this.centerSub !== '') {
          Text(this.centerSub)
            .fontSize(11)
            .fontColor('#8A979B')
        }
      }
    }
    .width(this.ringSize)
    .height(this.ringSize)
  }
}
