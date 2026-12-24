const DEFAULT_RING_COLORS: string[] = ["#7A4E2D", "#3B6FB6", "#2E9E6B", "#C0392B", "#D98C1F", "#7A52AA"];

function fmtRingNum(v: number): string {
  return (Math.round(v * 10) / 10).toString();
}

@Component
export struct StatRing {
  @Prop title: string = "";
  @Prop @Watch("onDataChange") items: string[] = [];
  @Prop @Watch("onDataChange") values: number[] = [];
  @Prop colors: string[] = [];
  @State ctx: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.ctx);
  @State tick: number = 0;

  onDataChange(propName: string): void {
    this.tick = this.tick + 1;
    this.draw();
  }

  colorAt(index: number): string {
    if (this.colors.length > 0) {
      const c: string = this.colors[index % this.colors.length];
      if (c !== undefined && c !== '') {
        return c;
      }
    }
    return DEFAULT_RING_COLORS[index % DEFAULT_RING_COLORS.length];
  }

  valueAt(index: number): string {
    if (index < this.values.length) {
      return fmtRingNum(this.values[index]);
    }
    return '';
  }

  draw(): void {
    const w: number = this.canvasCtx.width;
    const h: number = this.canvasCtx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    this.canvasCtx.clearRect(0, 0, w, h);

    const cx: number = w / 2;
    const cy: number = h / 2;
    const radius: number = Math.min(w, h) / 2 - 16;
    const lineWidth: number = 18;

    let total: number = 0;
    for (let i = 0; i < this.values.length; i++) {
      if (this.values[i] > 0) {
        total = total + this.values[i];
      }
    }

    this.canvasCtx.textAlign = 'center';
    this.canvasCtx.textBaseline = 'middle';

    if (total <= 0) {
      this.canvasCtx.beginPath();
      this.canvasCtx.lineWidth = lineWidth;
      this.canvasCtx.strokeStyle = '#ECEFF3';
      this.canvasCtx.arc(cx, cy, radius, 0, Math.PI * 2);
      this.canvasCtx.stroke();

      this.canvasCtx.fillStyle = '#7A828C';
      this.canvasCtx.font = '14px sans-serif';
      this.canvasCtx.fillText('暂无数据', cx, cy);
      return;
    }

    this.canvasCtx.beginPath();
    this.canvasCtx.lineWidth = lineWidth;
    this.canvasCtx.strokeStyle = '#ECEFF3';
    this.canvasCtx.arc(cx, cy, radius, 0, Math.PI * 2);
    this.canvasCtx.stroke();

    let start: number = -Math.PI / 2;
    for (let i = 0; i < this.values.length; i++) {
      const v: number = this.values[i];
      if (v <= 0) {
        continue;
      }
      const angle: number = Math.PI * 2 * v / total;
      this.canvasCtx.beginPath();
      this.canvasCtx.lineWidth = lineWidth;
      this.canvasCtx.strokeStyle = this.colorAt(i);
      this.canvasCtx.arc(cx, cy, radius, start, start + angle);
      this.canvasCtx.stroke();
      start = start + angle;
    }

    this.canvasCtx.fillStyle = '#1B1F24';
    this.canvasCtx.font = 'bold 24px sans-serif';
    this.canvasCtx.fillText(fmtRingNum(total), cx, cy - 8);

    if (this.title !== '') {
      this.canvasCtx.fillStyle = '#7A828C';
      this.canvasCtx.font = '12px sans-serif';
      this.canvasCtx.fillText(this.title, cx, cy + 16);
    }
  }

  build() {
    Column() {
      Canvas(this.canvasCtx)
        .width('100%')
        .height(180)
        .onReady(() => {
          this.draw();
        })

      Column() {
        ForEach(this.items, (item: string, index: number) => {
          Row() {
            Row()
              .width(12)
              .height(12)
              .borderRadius(3)
              .backgroundColor(this.colorAt(index))
              .margin({ right: 8 })
            Text(item)
              .fontSize(13)
              .fontColor('#1B1F24')
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.valueAt(index))
              .fontSize(13)
              .fontColor('#7A828C')
          }
          .width('100%')
          .margin({ top: 8 })
        }, (item: string, index: number) => item + "_" + index)
      }
      .width('100%')
      .margin({ top: 8 })
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .padding(14)
    .margin({ bottom: 12 })
  }
}
