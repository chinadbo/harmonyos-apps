/**
 * SunPathCanvas —— 太阳全天轨迹弧线 + 当前太阳位置
 *
 * 投影方式：以“面向南方”的天空为参照，横轴为太阳方位角（东→南→西），
 * 纵轴为太阳高度角。轨迹采样步长 10 分钟，覆盖完整 24 小时，
 * 地平线以上为金色实线，蓝调/暮光段为蓝色，夜间为淡色虚线。
 */

import { SolarDay } from '../model/SolarTypes'
import { SolarCalculator } from '../core/SolarCalculator'
import { SolarTimeEngine } from '../core/SolarTimeEngine'
import { UiColors } from '../model/UiTheme'
import { SolarAngles } from '../model/Constants'

interface PathSample {
  minute: number
  az: number
  unwrappedAz: number
  alt: number
}

interface MapPoint {
  x: number
  y: number
  alt: number
}

@Component
export struct SunPathCanvas {
  @Prop @Watch('onDirty') day: SolarDay = SolarTimeEngine.emptyDay('')
  @Prop @Watch('onDirty') lat: number = 39.9042
  @Prop @Watch('onDirty') lon: number = 116.4074
  @Prop @Watch('onDirty') tzOffsetMin: number = 480
  @Prop @Watch('onDirty') nowMinutes: number = 720
  @Prop @Watch('onDirty') timeFormat: string = '24h'
  @Prop @Watch('onDirty') theme: string = 'dark'

  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  private ready: boolean = false
  private measuredWidth: number = 0
  private measuredHeight: number = 0

  onDirty(changedPropertyName: string): void {
    this.redraw()
  }

  private dayStartMs(): number {
    const parts = this.day.date.split('-')
    if (parts.length !== 3) {
      return Date.now()
    }
    const y = Number.parseInt(parts[0])
    const m = Number.parseInt(parts[1]) - 1
    const d = Number.parseInt(parts[2])
    return SolarTimeEngine.dayStartUtcMs(y, m, d, this.tzOffsetMin)
  }

  private samplePath(startMs: number): PathSample[] {
    const list: PathSample[] = []
    let prevAz = -1
    let unwrapped = 0
    for (let minute = 0; minute <= 1440; minute += 10) {
      const pos = SolarCalculator.getSunPositionByMs(startMs + minute * 60000, this.lat, this.lon)
      const az = pos.azimuth
      if (prevAz < 0) {
        unwrapped = az
      } else {
        let diff = az - prevAz
        if (diff > 180) {
          diff -= 360
        }
        if (diff < -180) {
          diff += 360
        }
        unwrapped += diff
      }
      prevAz = az
      const sample: PathSample = {
        minute: minute,
        az: az,
        unwrappedAz: unwrapped,
        alt: pos.altitude
      }
      list.push(sample)
    }
    return list
  }

  private xForDelta(delta: number, w: number): number {
    const cx = w / 2
    const radius = w * 0.42
    let x = cx + (delta / 90) * radius
    if (x < 12) {
      x = 12
    }
    if (x > w - 12) {
      x = w - 12
    }
    return x
  }

  private shortestDelta(azimuth: number, reference: number): number {
    let delta = azimuth - reference
    while (delta > 180) {
      delta -= 360
    }
    while (delta < -180) {
      delta += 360
    }
    return delta
  }

  private xForAzimuth(azimuth: number, reference: number, w: number): number {
    return this.xForDelta(this.shortestDelta(azimuth, reference), w)
  }

  private referenceAzimuth(startMs: number): number {
    const noonMinute = this.day.solarNoon === null ? 720 : this.day.solarNoon
    return SolarCalculator.getSunPositionByMs(
      startMs + noonMinute * 60000, this.lat, this.lon).azimuth
  }

  private yFor(alt: number, maxAlt: number, horizonY: number, topY: number,
    bottomLimit: number): number {
    const span = horizonY - topY
    let y = 0
    if (alt >= 0) {
      y = horizonY - (Math.min(alt, maxAlt) / maxAlt) * span
    } else {
      y = horizonY + (Math.min(-alt, 20) / maxAlt) * span * 0.6
    }
    if (y < topY - 8) {
      y = topY - 8
    }
    if (y > bottomLimit) {
      y = bottomLimit
    }
    return y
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
    const dark = UiColors.isDark(this.theme)
    const ctx = this.ctx
    const horizonY = h - 52
    const topY = 26
    const bottomLimit = h - 34
    const startMs = this.dayStartMs()
    const refAz = this.referenceAzimuth(startMs)

    ctx.clearRect(0, 0, w, h)

    // 天空背景
    const sky = ctx.createLinearGradient(0, 0, 0, horizonY)
    if (dark) {
      sky.addColorStop(0, '#0A1224')
      sky.addColorStop(0.55, '#141B31')
      sky.addColorStop(1, '#2C2436')
    } else {
      sky.addColorStop(0, '#DCEBFF')
      sky.addColorStop(0.55, '#F5EAD8')
      sky.addColorStop(1, '#FFE6C0')
    }
    ctx.fillStyle = sky
    ctx.fillRect(0, 0, w, horizonY)
    ctx.fillStyle = dark ? '#0B0F14' : '#F1F4F8'
    ctx.fillRect(0, horizonY, w, h - horizonY)

    const samples = this.samplePath(startMs)
    // 以正午太阳方位作为画布中心，兼容南半球“太阳过北天”的情形
    const refineMinute = this.day.solarNoon === null ? 720 : this.day.solarNoon
    let refUnwrapped = samples.length > 0 ? samples[0].unwrappedAz : 180
    let bestDiff = Number.MAX_VALUE
    for (let i = 0; i < samples.length; i++) {
      const diff = Math.abs(samples[i].minute - refineMinute)
      if (diff < bestDiff) {
        bestDiff = diff
        refUnwrapped = samples[i].unwrappedAz
      }
    }
    let maxAlt = 60
    for (let i = 0; i < samples.length; i++) {
      if (samples[i].alt > maxAlt) {
        maxAlt = samples[i].alt
      }
    }
    maxAlt = Math.ceil(maxAlt / 10) * 10
    if (maxAlt < 30) {
      maxAlt = 30
    }

    // 高度角网格
    ctx.font = '10px sans-serif'
    ctx.textAlign = 'left'
    ctx.textBaseline = 'middle'
    ctx.lineWidth = 1
    ctx.setLineDash([4, 4])
    const gridAngles: number[] = [30, 60]
    for (let i = 0; i < gridAngles.length; i++) {
      const alt = gridAngles[i]
      if (alt <= maxAlt) {
        const gy = this.yFor(alt, maxAlt, horizonY, topY, bottomLimit)
        ctx.strokeStyle = dark ? 'rgba(255,255,255,0.08)' : 'rgba(20,30,50,0.10)'
        ctx.beginPath()
        ctx.moveTo(8, gy)
        ctx.lineTo(w - 8, gy)
        ctx.stroke()
        ctx.fillStyle = dark ? 'rgba(255,255,255,0.32)' : 'rgba(20,30,50,0.35)'
        ctx.fillText(`${alt}°`, 8, gy - 8)
      }
    }
    ctx.setLineDash([])

    // 地平线
    ctx.strokeStyle = dark ? 'rgba(246,185,75,0.45)' : 'rgba(208,140,30,0.55)'
    ctx.lineWidth = 1.5
    ctx.beginPath()
    ctx.moveTo(8, horizonY)
    ctx.lineTo(w - 8, horizonY)
    ctx.stroke()

    // 轨迹点坐标
    const points: MapPoint[] = []
    for (let i = 0; i < samples.length; i++) {
      const s = samples[i]
      const p: MapPoint = {
        x: this.xForDelta(s.unwrappedAz - refUnwrapped, w),
        y: this.yFor(s.alt, maxAlt, horizonY, topY, bottomLimit),
        alt: s.alt
      }
      points.push(p)
    }

    // 分段绘制轨迹
    for (let i = 1; i < points.length; i++) {
      const a = points[i - 1]
      const b = points[i]
      const midAlt = (a.alt + b.alt) / 2
      let color = dark ? '#4A5872' : '#A8B5C7'
      let width = 1.5
      let dash: number[] = [4, 5]
      if (midAlt >= SolarAngles.BLUE_LOW) {
        color = UiColors.BLUE
        width = 2
        dash = []
      }
      if (midAlt >= SolarAngles.HORIZON) {
        color = UiColors.GOLD
        width = 3
        dash = []
      }
      ctx.strokeStyle = color
      ctx.lineWidth = width
      ctx.setLineDash(dash)
      ctx.lineCap = 'round'
      ctx.beginPath()
      ctx.moveTo(a.x, a.y)
      ctx.lineTo(b.x, b.y)
      ctx.stroke()
    }
    ctx.setLineDash([])

    // 方位角标注
    ctx.font = '11px sans-serif'
    ctx.textAlign = 'center'
    ctx.textBaseline = 'middle'
    ctx.fillStyle = UiColors.subText(this.theme)
    const labelY = h - 22
    const leftLabel = this.lat >= 0 ? '东' : '西'
    const centerLabel = this.lat >= 0 ? '南' : '北'
    const rightLabel = this.lat >= 0 ? '西' : '东'
    ctx.fillText(leftLabel, this.xForDelta(-90, w), labelY)
    ctx.fillText(centerLabel, this.xForDelta(0, w), labelY)
    ctx.fillText(rightLabel, this.xForDelta(90, w), labelY)

    // 日出 / 日落标记
    this.drawMarker(ctx, this.day.sunrise, '日出', startMs, w, horizonY, dark, refAz)
    this.drawMarker(ctx, this.day.sunset, '日落', startMs, w, horizonY, dark, refAz)

    // 当前太阳
    const nowPos = SolarCalculator.getSunPositionByMs(startMs + this.nowMinutes * 60000,
      this.lat, this.lon)
    const cx = this.xForAzimuth(nowPos.azimuth, refAz, w)
    const cy = this.yFor(nowPos.altitude, maxAlt, horizonY, topY, bottomLimit)
    if (nowPos.altitude >= SolarAngles.BLUE_LOW) {
      ctx.beginPath()
      ctx.arc(cx, cy, 18, 0, Math.PI * 2)
      ctx.fillStyle = dark ? 'rgba(255,196,84,0.14)' : 'rgba(255,176,48,0.20)'
      ctx.fill()
      ctx.beginPath()
      ctx.arc(cx, cy, 10, 0, Math.PI * 2)
      ctx.fillStyle = dark ? 'rgba(255,196,84,0.34)' : 'rgba(255,176,48,0.38)'
      ctx.fill()
      ctx.beginPath()
      ctx.arc(cx, cy, 5.5, 0, Math.PI * 2)
      ctx.fillStyle = UiColors.SUN
      ctx.fill()
    } else {
      ctx.beginPath()
      ctx.arc(cx, cy, 4.5, 0, Math.PI * 2)
      ctx.fillStyle = dark ? '#6C7C90' : '#8796A8'
      ctx.fill()
    }
    ctx.font = '11px sans-serif'
    ctx.textAlign = 'center'
    ctx.textBaseline = 'bottom'
    ctx.fillStyle = nowPos.altitude >= SolarAngles.HORIZON ? UiColors.GOLD :
      UiColors.subText(this.theme)
    ctx.fillText(`现在 ${SolarTimeEngine.formatTime(this.nowMinutes, this.timeFormat)}`,
      cx, Math.max(topY + 4, cy - 24))

    // 极昼 / 极夜提示
    const polarNote = SolarTimeEngine.polarNote(this.day)
    if (polarNote.length > 0) {
      ctx.font = '12px sans-serif'
      ctx.textAlign = 'center'
      ctx.textBaseline = 'middle'
      ctx.fillStyle = UiColors.GOLD
      ctx.fillText(polarNote, w / 2, topY + 14)
    }
  }

  private drawMarker(ctx: CanvasRenderingContext2D, minute: number | null, label: string,
    startMs: number, w: number, horizonY: number, dark: boolean, refAz: number): void {
    if (minute === null) {
      return
    }
    const pos = SolarCalculator.getSunPositionByMs(startMs + minute * 60000, this.lat, this.lon)
    const x = this.xForAzimuth(pos.azimuth, refAz, w)
    const color = label === '日出' ? UiColors.ORANGE : UiColors.RED
    ctx.beginPath()
    ctx.arc(x, horizonY, 4, 0, Math.PI * 2)
    ctx.fillStyle = color
    ctx.fill()
    ctx.beginPath()
    ctx.moveTo(x, horizonY - 7)
    ctx.lineTo(x, horizonY + 7)
    ctx.strokeStyle = color
    ctx.lineWidth = 1.5
    ctx.stroke()
    ctx.font = '10px sans-serif'
    ctx.textAlign = 'center'
    ctx.textBaseline = 'top'
    ctx.fillStyle = dark ? 'rgba(230,237,243,0.72)' : 'rgba(31,42,55,0.72)'
    ctx.fillText(`${label} ${SolarTimeEngine.formatTime(minute, this.timeFormat)}`, x, horizonY + 10)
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
