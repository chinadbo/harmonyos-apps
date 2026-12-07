/**
 * PracticeModel —— 练习记录数据模型（纯数据，不依赖 UI）
 */

export interface Practice {
  /** 练习场次 id（时间戳字符串），同时用作录音文件名 */
  id: string;
  scriptId: string;
  /** 开始时间（ms） */
  startedAt: number;
  /** 本场练习时长（ms） */
  durationMs: number;
  /** 练习时的有效字数（分句去空白标点后） */
  charCount: number;
  note: string;
  /** 录音文件绝对路径；未录音时为空字符串 */
  audioPath: string;
}

/** 新建一条练习记录 */
export function createPractice(scriptId: string, startedAt: number, durationMs: number,
  charCount: number, audioPath: string, note: string = ''): Practice {
  return {
    id: `${startedAt}`,
    scriptId: scriptId,
    startedAt: startedAt,
    durationMs: durationMs,
    charCount: charCount,
    note: note.trim(),
    audioPath: audioPath
  };
}

/** 修复外部/旧版本 JSON 中缺失字段 */
export function normalizePractice(raw: Practice): Practice {
  const fallbackId: string = `${Date.now()}`;
  return {
    id: typeof raw.id === 'string' && raw.id.length > 0 ? raw.id : fallbackId,
    scriptId: typeof raw.scriptId === 'string' ? raw.scriptId : '',
    startedAt: typeof raw.startedAt === 'number' ? raw.startedAt : Date.now(),
    durationMs: typeof raw.durationMs === 'number' ? raw.durationMs : 0,
    charCount: typeof raw.charCount === 'number' ? raw.charCount : 0,
    note: typeof raw.note === 'string' ? raw.note : '',
    audioPath: typeof raw.audioPath === 'string' ? raw.audioPath : ''
  };
}

/** 反序列化；格式非法时返回空数组 */
export function parsePractices(text: string): Practice[] {
  const list: Practice[] = [];
  if (!text || text.length === 0) {
    return list;
  }
  try {
    const raw: Practice[] = JSON.parse(text) as Practice[];
    if (!Array.isArray(raw)) {
      return list;
    }
    for (let i = 0; i < raw.length; i++) {
      if (raw[i] !== null && raw[i] !== undefined && typeof raw[i] === 'object') {
        list.push(normalizePractice(raw[i]));
      }
    }
  } catch (err) {
    const e = err as Error;
    console.error(`[HarmonySpeak] parsePractices failed: ${e.message}`);
  }
  return list;
}

/** 序列化 */
export function serializePractices(list: Practice[]): string {
  return JSON.stringify(list);
}

/** 按练习时间倒序（返回副本） */
export function sortPractices(list: Practice[]): Practice[] {
  const copy: Practice[] = list.slice();
  copy.sort((a: Practice, b: Practice): number => b.startedAt - a.startedAt);
  return copy;
}

/** 本场语速（字/分） */
export function practiceCpm(practice: Practice): number {
  if (practice.durationMs <= 0 || practice.charCount <= 0) {
    return 0;
  }
  return Math.round((practice.charCount * 60000) / practice.durationMs);
}

/** 是否有可回放的录音 */
export function hasAudio(practice: Practice): boolean {
  return practice.audioPath.length > 0;
}
