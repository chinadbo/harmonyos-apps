/**
 * ScriptSplitter —— 稿件分句工具
 *
 * 规则：
 * 1. 遇到句末标点（。！？； ! ? ;）时切分，标点保留在句尾；
 *    英文句点 . 不参与切分，避免误切 1.5、e.g. 等；
 * 2. 连续句末标点（如“？！”、“……”“!!!”）并入同一句；
 * 3. 紧跟在句末标点后的收尾引号/括号（”’」』）】》等）并入同一句；
 * 4. 换行（\n / \r\n）视为强制分段；
 * 5. 每句去除首尾空白，空白句丢弃。
 */
const TERMINATORS: string = '。！？；!?;';
const CLOSERS: string = '”’」』）)】》〉"';

export class ScriptSplitter {
  /** 将整篇稿子切分为句子数组 */
  static split(content: string): string[] {
    const result: string[] = [];
    if (!content || content.length === 0) {
      return result;
    }
    const text: string = content;
    let buffer: string = '';
    let i: number = 0;

    while (i < text.length) {
      const ch: string = text.charAt(i);

      if (ch === '\r') {
        i++;
        continue;
      }

      if (ch === '\n') {
        ScriptSplitter.pushSentence(result, buffer);
        buffer = '';
        i++;
        continue;
      }

      buffer += ch;

      if (ScriptSplitter.isTerminator(ch)) {
        // 吸收紧随其后的句末标点与收尾引号，避免出现 “你好。” ” 这样的残句
        let j: number = i + 1;
        while (j < text.length) {
          const next: string = text.charAt(j);
          if (next === '\r' || next === '\n') {
            break;
          }
          if (ScriptSplitter.isTerminator(next) || ScriptSplitter.isCloser(next)) {
            buffer += next;
            j++;
            continue;
          }
          break;
        }
        i = j;
        ScriptSplitter.pushSentence(result, buffer);
        buffer = '';
        continue;
      }

      i++;
    }

    ScriptSplitter.pushSentence(result, buffer);
    return result;
  }

  /** 一句话的预览（列表卡片用），超出长度追加省略号 */
  static preview(content: string, maxLength: number): string {
    if (!content) {
      return '';
    }
    const flat: string = content.replace(/\s+/g, ' ').trim();
    if (flat.length <= maxLength) {
      return flat;
    }
    return flat.substring(0, maxLength) + '…';
  }

  /** 重新拼接为整段（导出/复制用） */
  static join(sentences: string[]): string {
    return sentences.join('');
  }

  /** 句子数量（空文本返回 0） */
  static countSentences(content: string): number {
    return ScriptSplitter.split(content).length;
  }

  private static pushSentence(target: string[], raw: string): void {
    const sentence: string = raw.trim();
    if (sentence.length > 0) {
      target.push(sentence);
    }
  }

  private static isTerminator(ch: string): boolean {
    return TERMINATORS.indexOf(ch) >= 0;
  }

  private static isCloser(ch: string): boolean {
    return CLOSERS.indexOf(ch) >= 0;
  }
}
