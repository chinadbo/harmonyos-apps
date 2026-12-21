import { Chore } from '../model/Chore';
import { ChoreDao } from '../db/ChoreDao';

export interface PresetChore {
  title: string;
  icon: string;
  frequency: string;
  times: number;
  perDays: number;
  category: string;
}

export const CATEGORIES: string[] = ['清洁', '厨房', '洗衣', '购物', '其他'];

export function categoryColor(category: string): string {
  if (category === '清洁') {
    return '#4FA3D1';
  }
  if (category === '厨房') {
    return '#F08A4B';
  }
  if (category === '洗衣') {
    return '#8E7CC3';
  }
  if (category === '购物') {
    return '#E5B13A';
  }
  return '#7B8A8E';
}

export const PRESET_CHORES: PresetChore[] = [
  // 清洁
  { title: '扫地', icon: '🧹', frequency: 'daily', times: 1, perDays: 1, category: '清洁' },
  { title: '拖地', icon: '🧽', frequency: 'weekly', times: 2, perDays: 7, category: '清洁' },
  { title: '倒垃圾', icon: '🗑️', frequency: 'daily', times: 1, perDays: 1, category: '清洁' },
  { title: '擦桌子', icon: '🧻', frequency: 'weekly', times: 3, perDays: 7, category: '清洁' },
  { title: '吸尘', icon: '🌪️', frequency: 'weekly', times: 2, perDays: 7, category: '清洁' },
  { title: '擦窗', icon: '🪟', frequency: 'monthly', times: 1, perDays: 30, category: '清洁' },
  { title: '整理客厅', icon: '🛋️', frequency: 'weekly', times: 2, perDays: 7, category: '清洁' },
  { title: '清理卫生间', icon: '🚿', frequency: 'weekly', times: 2, perDays: 7, category: '清洁' },
  // 厨房
  { title: '洗碗', icon: '🍽️', frequency: 'daily', times: 1, perDays: 1, category: '厨房' },
  { title: '做饭', icon: '🍳', frequency: 'daily', times: 1, perDays: 1, category: '厨房' },
  { title: '清理灶台', icon: '🔥', frequency: 'weekly', times: 3, perDays: 7, category: '厨房' },
  { title: '擦抽油烟机', icon: '💨', frequency: 'monthly', times: 1, perDays: 30, category: '厨房' },
  { title: '清理冰箱', icon: '🧊', frequency: 'monthly', times: 1, perDays: 30, category: '厨房' },
  { title: '整理橱柜', icon: '🥫', frequency: 'monthly', times: 1, perDays: 30, category: '厨房' },
  // 洗衣
  { title: '洗衣服', icon: '👕', frequency: 'weekly', times: 3, perDays: 7, category: '洗衣' },
  { title: '晾衣服', icon: '🧺', frequency: 'weekly', times: 3, perDays: 7, category: '洗衣' },
  { title: '叠衣服', icon: '🧦', frequency: 'weekly', times: 2, perDays: 7, category: '洗衣' },
  { title: '换床单', icon: '🛏️', frequency: 'monthly', times: 1, perDays: 30, category: '洗衣' },
  // 购物
  { title: '买菜', icon: '🥬', frequency: 'weekly', times: 2, perDays: 7, category: '购物' },
  { title: '采购日用品', icon: '🛒', frequency: 'weekly', times: 1, perDays: 7, category: '购物' },
  { title: '补充清洁用品', icon: '🧴', frequency: 'monthly', times: 1, perDays: 30, category: '购物' },
  // 其他
  { title: '浇花', icon: '🪴', frequency: 'weekly', times: 3, perDays: 7, category: '其他' },
  { title: '遛狗', icon: '🐕', frequency: 'daily', times: 1, perDays: 1, category: '其他' },
  { title: '喂宠物', icon: '🐱', frequency: 'daily', times: 1, perDays: 1, category: '其他' },
  { title: '整理鞋柜', icon: '👟', frequency: 'monthly', times: 1, perDays: 30, category: '其他' },
  { title: '清理阳台', icon: '🪣', frequency: 'custom', times: 1, perDays: 14, category: '其他' }
];

function buildChoreFromPreset(preset: PresetChore, index: number, now: number): Chore {
  const c: Chore = new Chore();
  c.title = preset.title;
  c.icon = preset.icon;
  c.frequency = preset.frequency;
  c.times = preset.times;
  c.perDays = preset.perDays;
  c.category = preset.category;
  c.active = true;
  // 月/自定义周期的家务按索引错开创建日，避免所有家务挤在同一天到期
  if (preset.frequency === 'monthly' || preset.frequency === 'custom') {
    c.createdAt = now - index * 2 * 24 * 60 * 60 * 1000;
  } else {
    c.createdAt = now;
  }
  return c;
}

export async function seedPresetChores(): Promise<number> {
  const dao: ChoreDao = new ChoreDao();
  const total: number = await dao.count();
  if (total > 0) {
    return 0;
  }
  return await importMissingPresets();
}

export async function importMissingPresets(): Promise<number> {
  const dao: ChoreDao = new ChoreDao();
  const existing: Chore[] = await dao.queryAll();
  const titles: string[] = [];
  for (let i = 0; i < existing.length; i++) {
    titles.push(existing[i].title);
  }
  const now: number = Date.now();
  let added: number = 0;
  for (let i = 0; i < PRESET_CHORES.length; i++) {
    const preset: PresetChore = PRESET_CHORES[i];
    if (titles.indexOf(preset.title) >= 0) {
      continue;
    }
    const chore: Chore = buildChoreFromPreset(preset, i, now);
    await dao.insert(chore);
    added++;
  }
  return added;
}
