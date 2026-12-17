export interface PointData {
  label: string;
  value: number;
}

@Component
export struct TrendLine {
  @Prop points: PointData[] = [];
  @Prop unit: string = '';
  @Prop lineColor: string = '#3B6FB6';
  @State rev: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  aboutToAppear(): void {
    this.settings = new RenderingContextSettings(true);
    this.ctx = new CanvasRenderingContext2D(this.settings);
  }

  refresh(): void {
    this.rev++;
    this.draw();
  }

  private draw(): void {
    const ctx = this.ctx;
    const w = ctx.width;
    const h = ctx.height;
    ctx.clearRect(0, 0, w, h);

    const n = this.points.length;
    if (n === 0) {
      ctx.fillStyle = '#7A828C';
      ctx.font = '14vp sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText('暂无数据', w / 2, h / 2);
      return;
    }

    const left = 42;
    const right = 14;
    const top = 20;
    const bottom = 26;
    const chartW = w - left - right;
    const chartH = h - top - bottom;

    let minVal = this.points[0].value;
    let maxVal = this.points[0].value;
    let total = 0;
    for (let i = 0; i < n; i++) {
      const v = this.points[i].value;
      total += v;
      if (v < minVal) {
        minVal = v;
      }
      if (v > maxVal) {
        maxVal = v;
      }
    }
    const avg = total / n;
    let rangeMin = minVal;
    let rangeMax = maxVal;
    if (rangeMax === rangeMin) {
      rangeMax = rangeMin + 1;
      if (rangeMin > 0) {
        rangeMin = rangeMin - 1;
      }
    }
    const pad = (rangeMax - rangeMin) * 0.1;
    const axisMin = rangeMin - pad;
    const axisMax = rangeMax + pad;
    const span = axisMax - axisMin;

    ctx.textAlign = 'right';
    ctx.textBaseline = 'middle';
    ctx.font = '11vp sans-serif';

    // Grid lines and y-axis labels
    ctx.strokeStyle = '#E8EBF0';
    ctx.lineWidth = 1;
    for (let g = 0; g <= 2; g++) {
      const y = top + (chartH / 2) * g;
      ctx.beginPath();
      ctx.moveTo(left, y);
      ctx.lineTo(left + chartW, y);
      ctx.stroke();
      const tickVal = axisMax - span * g / 2;
      ctx.fillStyle = '#9AA3AD';
      ctx.fillText(tickVal.toFixed(1) + this.unit, left - 6, y);
    }

    const stepX = n > 1 ? chartW / (n - 1) : 0;
    const xAt = (i: number): number => {
      return n > 1 ? left + stepX * i : left + chartW / 2;
    };
    const yAt = (v: number): number => {
      return top + chartH - ((v - axisMin) / span) * chartH;
    };

    // Average dashed line
    const avgY = yAt(avg);
    ctx.save();
    ctx.setLineDash([4, 4]);
    ctx.strokeStyle = '#F5A623';
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(left, avgY);
    ctx.lineTo(left + chartW, avgY);
    ctx.stroke();
    ctx.setLineDash([]);
    ctx.restore();

    // Polyline
    ctx.strokeStyle = this.lineColor;
    ctx.lineWidth = 2;
    ctx.beginPath();
    for (let i = 0; i < n; i++) {
      const px = xAt(i);
      const py = yAt(this.points[i].value);
      if (i === 0) {
        ctx.moveTo(px, py);
      } else {
        ctx.lineTo(px, py);
      }
    }
    ctx.stroke();

    // Data points
    for (let i = 0; i < n; i++) {
      const px = xAt(i);
      const py = yAt(this.points[i].value);
      ctx.beginPath();
      ctx.arc(px, py, 3, 0, Math.PI * 2);
      ctx.fillStyle = this.lineColor;
      ctx.fill();
    }

    // X labels, sampled to at most 6
    const labelStep = Math.max(1, Math.ceil(n / 6));
    ctx.fillStyle = '#7A828C';
    ctx.textAlign = 'center';
    for (let i = 0; i < n; i++) {
      if (i % labelStep === 0 || i === n - 1) {
        ctx.fillText(this.points[i].label, xAt(i), h - bottom / 2);
      }
    }
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height(180)
      .onReady(() => {
        this.draw();
      })
  }
}
