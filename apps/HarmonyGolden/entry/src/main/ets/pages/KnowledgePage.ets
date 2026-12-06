/**
 * KnowledgePage —— 光照知识科普（入口在“更多”Tab）
 */

import router from '@ohos.router'
import { UiColors } from '../model/UiTheme'
import { KnowledgeCard } from '../components/KnowledgeCard'

@Entry
@Component
struct KnowledgePage {
  @StorageProp('theme') theme: string = 'dark'

  private goldenParagraphs: string[] = [
    '黄金时刻是日出后与日落前的一小段时间，阳光穿过更厚的大气层，蓝光被散射，画面呈现温暖的金橙色调。',
    '本应用采用太阳高度角 -4° ~ +6° 作为黄金时刻的经验区间：日出前 4° 到日出后 6° 称为晨光黄金时刻，日落前 6° 到日落后 4° 称为暮光黄金时刻。',
    '此时光线方向性强、明暗过渡柔和，适合拍人像、建筑立面、逆光剪影与风光。逆光时适当提高曝光补偿，并用遮光罩减少眩光。',
    '黄金时刻时长随纬度与季节变化：低纬度地区较短，中高纬度地区在特定季节可持续一小时以上。App 首页的倒计时会给出准确剩余时间。'
  ]

  private blueParagraphs: string[] = [
    '蓝调时刻位于黄金时刻之外，太阳高度角约 -6° ~ -4°，天空呈深邃蓝色，环境光均匀而柔和。',
    '这是拍摄城市夜景、车流灯轨与建筑灯光的好时机：天空还有层次，灯光不会过曝，冷蓝天空与暖色灯光形成漂亮的冷暖对比。',
    '建议使用三脚架与低 ISO，白平衡可略偏冷以强化蓝色氛围；若想保留灯光暖调，可使用 RAW 格式后期调整。',
    '本应用把蓝调时刻进一步分为晨光蓝调与暮光蓝调，并给出精确起止时间。'
  ]

  private twilightParagraphs: string[] = [
    '晨昏蒙影（Twilight）是太阳位于地平线以下的过渡阶段，按太阳高度角分为三级：民用蒙影 -6°、航海蒙影 -12°、天文蒙影 -18°。',
    '民用蒙影内天空仍足够明亮，可进行手持拍摄；航海蒙影时地平线仍可辨认，适合长曝光；天文蒙影结束后天空才真正变黑。',
    '本应用的蓝调时刻（-6° ~ -4°）位于民用蒙影的上半段，与日出日落时间紧密相关。',
    '阴天时蒙影的层次会减弱，但方向性光线更柔和，依然适合拍摄人文与街景。'
  ]

  private azimuthParagraphs: string[] = [
    '方位角描述太阳在地平线上的方向，自正北顺时针度量：0° 为正北，90° 为正东，180° 为正南，270° 为正西。',
    '在“轨迹”页，罗盘指针实时指向太阳方位，轨迹弧线则可预判一天中阳光的运动路径。',
    '拍摄前先确定机位朝向：想要侧光就让太阳位于画面左/右 90° 附近；想要逆光剪影就让太阳正对镜头；想要顺光则背对太阳。',
    '太阳高度角越低，光线越暖、影子越长。结合方位角与高度角，可以在到达机位前就完成构图预判。'
  ]

  private forecastParagraphs: string[] = [
    '“预报”页展示未来 7 天每天的关键时刻，包括日出日落、晨光/暮光黄金时刻与昼长。',
    '点击任意一天即可展开该日完整时刻表，查看每个事件的精确时间与太阳方位角。',
    '出行前可对比多天的黄金时刻长度与时间，选择太阳角度与天气窗口更合适的日期。',
    '注意：本应用只做天文光照计算，不包含实时天气。云量、雾霾与地形遮挡仍需结合天气预报判断。'
  ]

  private polarParagraphs: string[] = [
    '在极圈内，夏季太阳可能整日不落（极昼），冬季则可能整日不升（极夜）。',
    '当太阳始终高于地平线时，常规的日出、日落与黄金时刻阈值可能不会出现，本应用会显示“极昼”并给出太阳轨迹。',
    '极昼期间光线角度依然变化，只是不一定经过黄金时刻区间；极夜期间则可能出现长时间的蓝调与极光拍摄机会。',
    '你可以切换到内置的朗伊尔城、特罗姆瑟等城市体验极地光照特征。'
  ]

  private settingsParagraphs: string[] = [
    '“更多”页可切换 12/24 小时制与深色/浅色主题，设置会通过 Preferences 保存在本机。',
    '“拍摄提醒”可为黄金时刻、日出或日落设置提前 15/30/45/60 分钟的本地提醒。',
    '提醒由系统提醒代理在后台发布；如系统限制后台运行，提醒可能无法送达，请在系统设置中允许本应用发送提醒。',
    '所有地点、收藏与设置均仅保存在本机，不会上传到任何服务器。'
  ]

  @Builder
  Header() {
    Row({ space: 10 }) {
      Text('‹')
        .fontSize(26)
        .fontColor(UiColors.text(this.theme))
        .width(36)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          router.back()
        })
      Column({ space: 2 }) {
        Text('光照知识')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(UiColors.text(this.theme))
        Text('理解黄金时刻、蓝调与蒙影，拍出更好的光')
          .fontSize(11)
          .fontColor(UiColors.faintText(this.theme))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 16 })
  }

  build() {
    Column() {
      this.Header()

      Scroll() {
        Column({ space: 12 }) {
          Column({ space: 6 }) {
            Text('用光线规划拍摄')
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor(UiColors.text(this.theme))
            Text('太阳高度角决定了光线的颜色、方向与质感。理解这几个关键区间，' +
              '你就能在正确的时间出现在正确的机位。')
              .fontSize(12)
              .lineHeight(19)
              .fontColor(UiColors.subText(this.theme))
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .borderRadius(16)
          .backgroundColor(UiColors.cardElevated(this.theme))
          .border({ width: 1, color: UiColors.border(this.theme) })

          KnowledgeCard({
            title: '黄金时刻',
            tag: 'Golden Hour · 太阳高度 -4° ~ +6°',
            accent: UiColors.GOLD,
            paragraphs: this.goldenParagraphs,
            theme: this.theme,
            defaultExpanded: true
          })
          KnowledgeCard({
            title: '蓝调时刻',
            tag: 'Blue Hour · 太阳高度 -6° ~ -4°',
            accent: UiColors.BLUE,
            paragraphs: this.blueParagraphs,
            theme: this.theme,
            defaultExpanded: false
          })
          KnowledgeCard({
            title: '晨昏蒙影',
            tag: 'Twilight · 民用 -6° / 航海 -12° / 天文 -18°',
            accent: UiColors.TWILIGHT,
            paragraphs: this.twilightParagraphs,
            theme: this.theme,
            defaultExpanded: false
          })
          KnowledgeCard({
            title: '太阳方位角与构图',
            tag: 'Azimuth & Composition',
            accent: UiColors.ORANGE,
            paragraphs: this.azimuthParagraphs,
            theme: this.theme,
            defaultExpanded: false
          })
          KnowledgeCard({
            title: '7 日预报与出行规划',
            tag: 'Forecast · 提前踩点',
            accent: UiColors.SUCCESS,
            paragraphs: this.forecastParagraphs,
            theme: this.theme,
            defaultExpanded: false
          })
          KnowledgeCard({
            title: '极昼与极夜',
            tag: 'Polar Day / Night',
            accent: UiColors.SUN,
            paragraphs: this.polarParagraphs,
            theme: this.theme,
            defaultExpanded: false
          })
          KnowledgeCard({
            title: '设置与本地提醒',
            tag: 'Preferences · Reminder',
            accent: UiColors.ACCENT,
            paragraphs: this.settingsParagraphs,
            theme: this.theme,
            defaultExpanded: false
          })

          Text('本应用基于 NOAA / SunCalc 低精度太阳位置算法，典型精度约 ±1 分钟。' +
            '实际光照还受天气、地形与大气条件影响。')
            .fontSize(10)
            .lineHeight(16)
            .fontColor(UiColors.faintText(this.theme))
            .width('100%')

          Blank().height(24)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 6 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(UiColors.background(this.theme))
  }
}
