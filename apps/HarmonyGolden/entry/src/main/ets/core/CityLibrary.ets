/**
 * CityLibrary —— 内置城市库
 *
 * 提供全国主要城市与部分世界城市（含极地城市，便于体验极昼/极夜），
 * 以及“最近城市反查”“时区估算”“默认收藏”等纯数据能力。
 * 全部离线内置，不依赖网络。
 */

import { City, SavedLocation } from '../model/SolarTypes'
import { AppConst } from '../model/Constants'

function buildCity(id: string, name: string, region: string,
  lat: number, lon: number, tzOffsetMin: number): City {
  const city: City = {
    id: id,
    name: name,
    region: region,
    lat: lat,
    lon: lon,
    tzOffsetMin: tzOffsetMin
  }
  return city
}

export class CityLibrary {
  static readonly CITIES: City[] = [
    // ---------------- 中国主要城市 ----------------
    buildCity('beijing', '北京', '北京市', 39.9042, 116.4074, 480),
    buildCity('shanghai', '上海', '上海市', 31.2304, 121.4737, 480),
    buildCity('guangzhou', '广州', '广东省', 23.1291, 113.2644, 480),
    buildCity('shenzhen', '深圳', '广东省', 22.5431, 114.0579, 480),
    buildCity('hangzhou', '杭州', '浙江省', 30.2741, 120.1551, 480),
    buildCity('nanjing', '南京', '江苏省', 32.0603, 118.7969, 480),
    buildCity('chengdu', '成都', '四川省', 30.5728, 104.0668, 480),
    buildCity('chongqing', '重庆', '重庆市', 29.5630, 106.5516, 480),
    buildCity('wuhan', '武汉', '湖北省', 30.5928, 114.3055, 480),
    buildCity('xian', '西安', '陕西省', 34.3416, 108.9398, 480),
    buildCity('tianjin', '天津', '天津市', 39.3434, 117.3616, 480),
    buildCity('suzhou', '苏州', '江苏省', 31.2989, 120.5853, 480),
    buildCity('changsha', '长沙', '湖南省', 28.2282, 112.9388, 480),
    buildCity('zhengzhou', '郑州', '河南省', 34.7466, 113.6254, 480),
    buildCity('qingdao', '青岛', '山东省', 36.0671, 120.3826, 480),
    buildCity('dalian', '大连', '辽宁省', 38.9140, 121.6147, 480),
    buildCity('xiamen', '厦门', '福建省', 24.4798, 118.0894, 480),
    buildCity('fuzhou', '福州', '福建省', 26.0745, 119.2965, 480),
    buildCity('jinan', '济南', '山东省', 36.6512, 117.1201, 480),
    buildCity('hefei', '合肥', '安徽省', 31.8206, 117.2272, 480),
    buildCity('kunming', '昆明', '云南省', 25.0389, 102.7183, 480),
    buildCity('lijiang', '丽江', '云南省', 26.8721, 100.2299, 480),
    buildCity('lhasa', '拉萨', '西藏自治区', 29.6520, 91.1721, 480),
    buildCity('urumqi', '乌鲁木齐', '新疆维吾尔自治区', 43.8256, 87.6168, 480),
    buildCity('kashgar', '喀什', '新疆维吾尔自治区', 39.4704, 75.9898, 480),
    buildCity('harbin', '哈尔滨', '黑龙江省', 45.8038, 126.5350, 480),
    buildCity('changchun', '长春', '吉林省', 43.8171, 125.3235, 480),
    buildCity('shenyang', '沈阳', '辽宁省', 41.8057, 123.4315, 480),
    buildCity('hohhot', '呼和浩特', '内蒙古自治区', 40.8426, 111.7492, 480),
    buildCity('lanzhou', '兰州', '甘肃省', 36.0611, 103.8343, 480),
    buildCity('xining', '西宁', '青海省', 36.6171, 101.7782, 480),
    buildCity('yinchuan', '银川', '宁夏回族自治区', 38.4872, 106.2309, 480),
    buildCity('haikou', '海口', '海南省', 20.0442, 110.1999, 480),
    buildCity('sanya', '三亚', '海南省', 18.2528, 109.5119, 480),
    buildCity('nanning', '南宁', '广西壮族自治区', 22.8170, 108.3665, 480),
    buildCity('guilin', '桂林', '广西壮族自治区', 25.2736, 110.2900, 480),
    buildCity('guiyang', '贵阳', '贵州省', 26.6470, 106.6302, 480),
    buildCity('nanchang', '南昌', '江西省', 28.6820, 115.8579, 480),
    buildCity('taiyuan', '太原', '山西省', 37.8706, 112.5489, 480),
    buildCity('shijiazhuang', '石家庄', '河北省', 38.0428, 114.5149, 480),
    buildCity('luoyang', '洛阳', '河南省', 34.6197, 112.4540, 480),
    buildCity('yantai', '烟台', '山东省', 37.4638, 121.4479, 480),
    buildCity('wenzhou', '温州', '浙江省', 27.9938, 120.6994, 480),
    buildCity('wuxi', '无锡', '江苏省', 31.4912, 120.3119, 480),
    buildCity('ningbo', '宁波', '浙江省', 29.8683, 121.5440, 480),
    buildCity('dongguan', '东莞', '广东省', 23.0207, 113.7518, 480),
    buildCity('foshan', '佛山', '广东省', 23.0219, 113.1214, 480),
    buildCity('quanzhou', '泉州', '福建省', 24.8741, 118.6757, 480),
    buildCity('zhuhai', '珠海', '广东省', 22.2707, 113.5767, 480),
    buildCity('hongkong', '香港', '香港特别行政区', 22.3193, 114.1694, 480),
    buildCity('macau', '澳门', '澳门特别行政区', 22.1987, 113.5439, 480),
    buildCity('taipei', '台北', '台湾省', 25.0330, 121.5654, 480),
    // ---------------- 摄影目的地 ----------------
    buildCity('dunhuang', '敦煌', '甘肃省', 40.1421, 94.6619, 480),
    buildCity('zhangjiajie', '张家界', '湖南省', 29.1170, 110.4790, 480),
    buildCity('huangshan', '黄山', '安徽省', 29.7141, 118.3376, 480),
    buildCity('qinghaihu', '青海湖', '青海省', 36.9000, 100.2000, 480),
    buildCity('hulunbuir', '呼伦贝尔', '内蒙古自治区', 49.2122, 119.7658, 480),
    buildCity('daochengyading', '稻城亚丁', '四川省', 28.4350, 100.3300, 480),
    // ---------------- 亚洲 ----------------
    buildCity('tokyo', '东京', '日本', 35.6762, 139.6503, 540),
    buildCity('osaka', '大阪', '日本', 34.6937, 135.5023, 540),
    buildCity('seoul', '首尔', '韩国', 37.5665, 126.9780, 540),
    buildCity('singapore', '新加坡', '新加坡', 1.3521, 103.8198, 480),
    buildCity('bangkok', '曼谷', '泰国', 13.7563, 100.5018, 420),
    buildCity('kualalumpur', '吉隆坡', '马来西亚', 3.1390, 101.6869, 480),
    buildCity('bali', '巴厘岛', '印度尼西亚', -8.4095, 115.1889, 480),
    buildCity('dubai', '迪拜', '阿联酋', 25.2048, 55.2708, 240),
    buildCity('mumbai', '孟买', '印度', 19.0760, 72.8777, 330),
    // ---------------- 欧洲 ----------------
    buildCity('london', '伦敦', '英国', 51.5074, -0.1278, 0),
    buildCity('paris', '巴黎', '法国', 48.8566, 2.3522, 60),
    buildCity('rome', '罗马', '意大利', 41.9028, 12.4964, 60),
    buildCity('reykjavik', '雷克雅未克', '冰岛', 64.1466, -21.9426, 0),
    buildCity('tromso', '特罗姆瑟', '挪威', 69.6492, 18.9553, 60),
    buildCity('longyearbyen', '朗伊尔城', '挪威', 78.2232, 15.6469, 60),
    // ---------------- 美洲 ----------------
    buildCity('newyork', '纽约', '美国', 40.7128, -74.0060, -300),
    buildCity('sanfrancisco', '旧金山', '美国', 37.7749, -122.4194, -480),
    buildCity('losangeles', '洛杉矶', '美国', 34.0522, -118.2437, -480),
    buildCity('honolulu', '檀香山', '美国', 21.3069, -157.8583, -600),
    buildCity('vancouver', '温哥华', '加拿大', 49.2827, -123.1207, -480),
    // ---------------- 大洋洲 / 非洲 ----------------
    buildCity('sydney', '悉尼', '澳大利亚', -33.8688, 151.2093, 600),
    buildCity('melbourne', '墨尔本', '澳大利亚', -37.8136, 144.9631, 600),
    buildCity('auckland', '奥克兰', '新西兰', -36.8485, 174.7633, 720),
    buildCity('capetown', '开普敦', '南非', -33.9249, 18.4241, 120)
  ]

  static all(): City[] {
    return CityLibrary.CITIES
  }

  static count(): number {
    return CityLibrary.CITIES.length
  }

  static findById(id: string): City | null {
    for (let i = 0; i < CityLibrary.CITIES.length; i++) {
      if (CityLibrary.CITIES[i].id === id) {
        return CityLibrary.CITIES[i]
      }
    }
    return null
  }

  static findByName(name: string): City | null {
    for (let i = 0; i < CityLibrary.CITIES.length; i++) {
      if (CityLibrary.CITIES[i].name === name) {
        return CityLibrary.CITIES[i]
      }
    }
    return null
  }

  /** 按名称 / 地区模糊搜索；空关键字返回全部城市 */
  static search(keyword: string): City[] {
    const key = keyword.trim().toLowerCase()
    if (key.length === 0) {
      return CityLibrary.CITIES
    }
    const result: City[] = []
    for (let i = 0; i < CityLibrary.CITIES.length; i++) {
      const c = CityLibrary.CITIES[i]
      if (c.name.toLowerCase().indexOf(key) >= 0 ||
        c.region.toLowerCase().indexOf(key) >= 0 ||
        c.id.indexOf(key) >= 0) {
        result.push(c)
      }
    }
    return result
  }

  private static distanceKm(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const r = 6371
    const dLat = (lat2 - lat1) * Math.PI / 180
    const dLon = (lon2 - lon1) * Math.PI / 180
    const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
      Math.sin(dLon / 2) * Math.sin(dLon / 2)
    return r * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))
  }

  /** 反查最近的内置城市 */
  static nearest(lat: number, lon: number): City {
    let best = CityLibrary.CITIES[0]
    let bestDistance = Number.MAX_VALUE
    for (let i = 0; i < CityLibrary.CITIES.length; i++) {
      const c = CityLibrary.CITIES[i]
      const d = CityLibrary.distanceKm(lat, lon, c.lat, c.lon)
      if (d < bestDistance) {
        bestDistance = d
        best = c
      }
    }
    return best
  }

  static distanceToCityKm(lat: number, lon: number, city: City): number {
    return CityLibrary.distanceKm(lat, lon, city.lat, city.lon)
  }

  /** 由经度粗略估算时区偏移（分钟），用于自定义坐标 */
  static estimateTz(lon: number): number {
    return Math.round(lon / 15) * 60
  }

  static toSaved(city: City): SavedLocation {
    const saved: SavedLocation = {
      id: city.id,
      name: city.name,
      region: city.region,
      lat: city.lat,
      lon: city.lon,
      tzOffsetMin: city.tzOffsetMin
    }
    return saved
  }

  static defaultSaved(): SavedLocation {
    const saved: SavedLocation = {
      id: AppConst.DEFAULT_CITY_ID,
      name: AppConst.DEFAULT_CITY_NAME,
      region: AppConst.DEFAULT_CITY_REGION,
      lat: AppConst.DEFAULT_LAT,
      lon: AppConst.DEFAULT_LON,
      tzOffsetMin: AppConst.DEFAULT_TZ
    }
    return saved
  }

  /** 首次启动时的默认收藏（多城市拍摄点） */
  static seedFavorites(): SavedLocation[] {
    const favorites: SavedLocation[] = []
    const ids: string[] = ['beijing', 'shanghai', 'guangzhou', 'chengdu', 'lhasa']
    for (let i = 0; i < ids.length; i++) {
      const city = CityLibrary.findById(ids[i])
      if (city !== null) {
        favorites.push(CityLibrary.toSaved(city))
      }
    }
    return favorites
  }
}
