export interface Bean {
  id: number;
  name: string;
  origin: string;
  process: string;
  roastLevel: string;
  flavorTags: string;
  roastDate: string;
  openDate: string;
  stock: number;
  notes: string;
  createdAt: number;
}

export const PROCESS_OPTIONS: string[] = ['水洗', '日晒', '蜜处理', '厌氧发酵', '湿刨', '半水洗', '其他'];
export const ROAST_OPTIONS: string[] = ['浅烘', '中浅烘', '中烘', '中深烘', '深烘'];

export const FLAVOR_TAG_OPTIONS: string[] = [
  '花香', '柑橘', '莓果', '核果', '焦糖', '坚果', '巧克力',
  '蜂蜜', '红茶', '黑加仑', '木质', '烟熏', '酒香', '香料'
];

export const EMPTY_BEAN: Bean = {
  id: 0,
  name: '',
  origin: '',
  process: PROCESS_OPTIONS[0],
  roastLevel: ROAST_OPTIONS[2],
  flavorTags: '[]',
  roastDate: '',
  openDate: '',
  stock: 0,
  notes: '',
  createdAt: 0
};

export function parseTags(json: string): string[] {
  if (!json || json.length === 0) {
    return [];
  }
  try {
    const arr: string[] = JSON.parse(json) as string[];
    return arr;
  } catch (err) {
    return [];
  }
}

export function stringifyTags(tags: string[]): string {
  return JSON.stringify(tags);
}

export function toggleTag(tags: string[], tag: string): string[] {
  const next: string[] = tags.slice();
  const idx: number = next.indexOf(tag);
  if (idx >= 0) {
    next.splice(idx, 1);
  } else {
    next.push(tag);
  }
  return next;
}
