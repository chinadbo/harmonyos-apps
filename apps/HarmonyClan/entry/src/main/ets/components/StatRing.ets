@Component
export struct StatRing {
  @Prop title: string = '';
  @Prop items: string[] = [];
  @Prop values: number[] = [];
  @Prop colors: string[] = [];
  @State private ctx: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.ctx);

  private palette: string[] = ['#3B6FB6', '#E08BA8', '#8B5A2B', '#5E9E6E', '#D9A341', '#7E6BB0'];

  private colorAt(index: number): string {
    if (index < this.colors.length) {
      return this.colors[index];
    }
    return this.palette[index % this.palette.length];
  }

  private draw(): void {
    const c = this.canvasCtx;
    const w = c.width;
    const h = c.height;
    c.clearRect(0, 0, w, h);
    if (w <= 0 || h <= 0) {
      return;
    }

    const cx: number = w / 2;
    const cy: number = h / 2;
    const r: number = Math.min(w, h) * 0.3;
    let total: number = 0;
    for (let i = 0; i < this.values.length; i++) {
      total += this.values[i];
    }

    c.save();
    c.textAlign = 'center';
    c.textBaseline = 'middle';

    if (total <= 0) {
      c.beginPath();
      c.lineWidth = 16;
      c.strokeStyle = '#E3E7EC';
      c.arc(cx, cy, r, 0, Math.PI * 2);
      c.stroke();

      c.fillStyle = '#7A828C';
      c.font = '13px sans-serif';
      c.fillText('暂无数据', cx, cy);
    } else {
      let start: number = -Math.PI / 2;
      for (let i = 0; i < this.values.length; i++) {
        const sweep: number = this.values[i] / total * Math.PI * 2;
        if (sweep <= 0) {
          continue;
        }
        c.beginPath();
        c.lineWidth = 16;
        c.strokeStyle = this.colorAt(i);
        c.arc(cx, cy, r, start, start + sweep);
        c.stroke();
        start += sweep;
      }

      c.fillStyle = '#1B1F24';
      c.font = 'bold 22px sans-serif';
      c.fillText(`${total}`, cx, cy);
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
      Row({ space: 12 }) {
        ForEach(this.items, (item: string, index: number) => {
          Row({ space: 4 }) {
            Circle({ width: 8, height: 8 })
              .fill(this.colorAt(index))
            Text(item)
              .fontSize(11)
              .fontColor('#7A828C')
          }
          .alignItems(VerticalAlign.Center)
        }, (item: string) => item)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ top: 4 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
