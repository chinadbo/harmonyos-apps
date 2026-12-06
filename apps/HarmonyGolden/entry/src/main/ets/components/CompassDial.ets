/**
 * CompassDial —— 太阳方位角罗盘刻度
 * 指针指向当前太阳方位（自正北顺时针）。
 */

import { UiColors } from '../model/UiTheme'

@Component
export struct CompassDial {
  @Prop @Watch('onDirty') azimuth: number = 0
  @Prop @Watch('onDirty') altitude: number = 0
  @Prop @Watch('onDirty') theme: string = 'dark'

  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  private ready: boolean = false
  private measuredWidth: number = 0
  private measuredHeight: number = 0
  private readonly RAD: number = Math.PI / 180

  onDirty(changedPropertyName: string): void {
    this.redraw()
  }

  private redraw(): void {
    if (!this.ready) {
      return
    }
    let w = this.measuredWidth
    let h = this.measuredHeight
    if (w <= 1) {
      w = this.ctx.width
    }
    if (h <= 1) {
      h = this.ctx.height
    }
    if (w <= 1 || h <= 1) {
      return
    }
    const ctx = this.ctx
    const dark = UiColors.isDark(this.theme)
    const cx = w / 2
    const cy = h / 2
    const radius = Math.min(w, h) / 2 - 8

    ctx.clearRect(0, 0, w, h)

    // 外圈
    ctx.beginPath()
    ctx.arc(cx, cy, radius, 0, Math.PI * 2)
    ctx.strokeStyle = dark ? 'rgba(255,255,255,0.14)' : 'rgba(20,30,50,0.14)'
    ctx.lineWidth = 1.5
    ctx.stroke()

    // 刻度
    for (let deg = 0; deg < 360; deg += 10) {
      const rad = deg * this.RAD
      let inner = radius - 5
      if (deg % 90 === 0) {
        inner = radius - 15
      } else if (deg % 30 === 0) {
        inner = radius - 9
      }
      const x1 = cx + Math.sin(rad) * radius
      const y1 = cy - Math.cos(rad) * radius
      const x2 = cx + Math.sin(rad) * inner
      const y2 = cy - Math.cos(rad) * inner
      ctx.beginPath()
      ctx.moveTo(x1, y1)
      ctx.lineTo(x2, y2)
      ctx.strokeStyle = deg % 90 === 0
        ? (dark ? 'rgba(246,185,75,0.8)' : 'rgba(208,140,30,0.85)')
        : (dark ? 'rgba(255,255,255,0.24)' : 'rgba(20,30,50,0.24)')
      ctx.lineWidth = deg % 90 === 0 ? 2 : 1
      ctx.stroke()
    }

    // 方位文字
    const labels: string[] = ['北', '东', '南', '西']
    ctx.font = '13px sans-serif'
    ctx.textAlign = 'center'
    ctx.textBaseline = 'middle'
    for (let i = 0; i < 4; i++) {
      const rad = i * 90 * this.RAD
      const lr = radius * 0.76
      const lx = cx + Math.sin(rad) * lr
      const ly = cy - Math.cos(rad) * lr
      ctx.fillStyle = i === 0 ? UiColors.GOLD : UiColors.subText(this.theme)
      ctx.fillText(labels[i], lx, ly)
    }

    // 指针
    const azRad = ((this.azimuth % 360) + 360) % 360 * this.RAD
    const tipR = radius * 0.58
    const tailR = radius * 0.30
    const tipX = cx + Math.sin(azRad) * tipR
    const tipY = cy - Math.cos(azRad) * tipR
    const tailX = cx - Math.sin(azRad) * tailR
    const tailY = cy + Math.cos(azRad) * tailR

    ctx.beginPath()
    ctx.moveTo(tailX, tailY)
    ctx.lineTo(tipX, tipY)
    ctx.strokeStyle = UiColors.GOLD
    ctx.lineWidth = 3
    ctx.lineCap = 'round'
    ctx.stroke()

    // 箭头
    const perp = azRad + Math.PI / 2
    const baseR = tipR - 12
    const bx = cx + Math.sin(azRad) * baseR
    const by = cy - Math.cos(azRad) * baseR
    const half = 5
    ctx.beginPath()
    ctx.moveTo(tipX, tipY)
    ctx.lineTo(bx + Math.sin(perp) * half, by - Math.cos(perp) * half)
    ctx.lineTo(bx - Math.sin(perp) * half, by + Math.cos(perp) * half)
    ctx.closePath()
    ctx.fillStyle = UiColors.GOLD
    ctx.fill()

    // 太阳光点
    ctx.beginPath()
    ctx.arc(tipX, tipY, 7, 0, Math.PI * 2)
    ctx.fillStyle = UiColors.SUN
    ctx.fill()
    ctx.beginPath()
    ctx.arc(tipX, tipY, 3, 0, Math.PI * 2)
    ctx.fillStyle = '#FFF6DA'
    ctx.fill()

    // 中心点
    ctx.beginPath()
    ctx.arc(cx, cy, 6, 0, Math.PI * 2)
    ctx.fillStyle = dark ? '#0B0F14' : '#FFFFFF'
    ctx.fill()
    ctx.strokeStyle = UiColors.GOLD
    ctx.lineWidth = 2
    ctx.stroke()

    // 高度角提示（罗盘下沿）
    ctx.font = '11px sans-serif'
    ctx.textAlign = 'center'
    ctx.textBaseline = 'middle'
    ctx.fillStyle = UiColors.faintText(this.theme)
    ctx.fillText(`高度角 ${Math.round(this.altitude)}°`, cx, cy + radius * 0.46)
  }

  build() {
    Canvas(this.ctx)
      .width('100%')
      .height('100%')
      .onReady(() => {
        this.ready = true
        this.redraw()
      })
      .onAreaChange((oldArea: Area, newArea: Area) => {
        const width = Number.parseFloat(newArea.width.toString())
        const height = Number.parseFloat(newArea.height.toString())
        if (!Number.isFinite(width) || !Number.isFinite(height)) {
          return
        }
        if (Math.abs(width - this.measuredWidth) < 0.5 &&
          Math.abs(height - this.measuredHeight) < 0.5) {
          return
        }
        this.measuredWidth = width
        this.measuredHeight = height
        this.redraw()
      })
  }
}
