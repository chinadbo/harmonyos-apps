/**
 * ScriptModel —— 稿件数据模型（纯数据，不依赖 UI）
 */

export interface Script {
  /** 时间戳字符串，创建后不变 */
  id: string;
  title: string;
  content: string;
  note: string;
  /** 最后编辑时间（ms） */
  updatedAt: number;
}

/** 新建一篇稿件（id 使用创建时刻的时间戳字符串） */
export function createScript(title: string, content: string, note: string, now: number = Date.now()): Script {
  return {
    id: `${now}`,
    title: title.trim(),
    content: content,
    note: note.trim(),
    updatedAt: now
  };
}

/** 更新稿件内容，返回新对象（保持 id 不变，刷新 updatedAt） */
export function updateScript(source: Script, title: string, content: string, note: string, now: number = Date.now()): Script {
  return {
    id: source.id,
    title: title.trim(),
    content: content,
    note: note.trim(),
    updatedAt: now
  };
}

/** 修复外部/旧版本 JSON 中缺失字段，保证结构完整 */
export function normalizeScript(raw: Script): Script {
  const fallbackId: string = `${Date.now()}`;
  return {
    id: typeof raw.id === 'string' && raw.id.length > 0 ? raw.id : fallbackId,
    title: typeof raw.title === 'string' ? raw.title : '',
    content: typeof raw.content === 'string' ? raw.content : '',
    note: typeof raw.note === 'string' ? raw.note : '',
    updatedAt: typeof raw.updatedAt === 'number' ? raw.updatedAt : Date.now()
  };
}

/** 反序列化；格式非法时返回空数组 */
export function parseScripts(text: string): Script[] {
  const list: Script[] = [];
  if (!text || text.length === 0) {
    return list;
  }
  try {
    const raw: Script[] = JSON.parse(text) as Script[];
    if (!Array.isArray(raw)) {
      return list;
    }
    for (let i = 0; i < raw.length; i++) {
      if (raw[i] !== null && raw[i] !== undefined && typeof raw[i] === 'object') {
        list.push(normalizeScript(raw[i]));
      }
    }
  } catch (err) {
    const e = err as Error;
    console.error(`[HarmonySpeak] parseScripts failed: ${e.message}`);
  }
  return list;
}

/** 序列化 */
export function serializeScripts(list: Script[]): string {
  return JSON.stringify(list);
}

/** 稿件展示标题（空标题回退） */
export function displayTitle(script: Script): string {
  return script.title.length > 0 ? script.title : '未命名稿件';
}

/** 按更新时间倒序（返回副本） */
export function sortScripts(list: Script[]): Script[] {
  const copy: Script[] = list.slice();
  copy.sort((a: Script, b: Script): number => b.updatedAt - a.updatedAt);
  return copy;
}
