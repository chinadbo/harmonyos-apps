export interface TestResult {
  wpm: number;
  kpm: number;
  accuracy: number;
  durationMs: number;
  charTotal: number;
  charCorrect: number;
  typedCount: number;
  wrongKeys: number;
}

export interface HandleResult {
  mismatch: boolean;
  finished: boolean;
  typedIndex: number;
  acceptedText: string;
}

export interface KeyDelta {
  key: string;
  hit: number;
  err: number;
}

const STATE_PENDING: number = 0;
const STATE_CORRECT: number = 1;
const STATE_WRONG: number = 2;

export class TestEngine {
  private text: string = '';
  private chars: string[] = [];
  private states: number[] = [];
  private typedCount: number = 0;
  private correctKeys: number = 0;
  private wrongKeys: number = 0;
  private totalKeys: number = 0;
  private startTs: number = 0;
  private endTs: number = 0;
  private started: boolean = false;
  private finished: boolean = false;
  private tolerant: boolean = false;
  private limitMs: number = 0;
  private hits: Map<string, number> = new Map<string, number>();
  private errs: Map<string, number> = new Map<string, number>();

  reset(text: string, tolerant: boolean, limitMs: number): void {
    this.text = text;
    this.chars = text.split('');
    this.states = [];
    for (let i = 0; i < this.chars.length; i++) {
      this.states.push(STATE_PENDING);
    }
    this.typedCount = 0;
    this.correctKeys = 0;
    this.wrongKeys = 0;
    this.totalKeys = 0;
    this.startTs = 0;
    this.endTs = 0;
    this.started = false;
    this.finished = false;
    this.tolerant = tolerant;
    this.limitMs = limitMs;
    this.hits = new Map<string, number>();
    this.errs = new Map<string, number>();
  }

  start(): void {
    if (this.started) {
      return;
    }
    this.started = true;
    this.startTs = Date.now();
  }

  isStarted(): boolean {
    return this.started;
  }

  isFinished(): boolean {
    return this.finished;
  }

  getText(): string {
    return this.text;
  }

  getTypedIndex(): number {
    return this.typedCount;
  }

  getCurrentChar(): string {
    if (this.typedCount >= this.chars.length) {
      return '';
    }
    return this.chars[this.typedCount];
  }

  getStates(): number[] {
    return this.states.slice();
  }

  getElapsedMs(): number {
    if (!this.started) {
      return 0;
    }
    const end: number = this.finished ? this.endTs : Date.now();
    const elapsed: number = end - this.startTs;
    return elapsed > 0 ? elapsed : 0;
  }

  getLimitMs(): number {
    return this.limitMs;
  }

  handleInput(value: string): HandleResult {
    if (this.chars.length === 0) {
      return this.makeResult(false, true, value);
    }
    if (this.finished) {
      return this.makeResult(false, true, value);
    }
    if (!this.started) {
      this.start();
    }
    this.syncPrefix(value);
    let cursor: number = this.typedCount;
    while (cursor < value.length && this.typedCount < this.chars.length) {
      const typedChar: string = value.charAt(cursor);
      const expected: string = this.chars[this.typedCount];
      this.totalKeys++;
      if (typedChar === expected) {
        this.states[this.typedCount] = STATE_CORRECT;
        this.typedCount++;
        this.correctKeys++;
        this.addHit(expected);
        cursor++;
      } else {
        this.wrongKeys++;
        this.addErr(expected);
        this.states[this.typedCount] = STATE_WRONG;
        if (this.tolerant) {
          this.typedCount++;
          cursor++;
        } else {
          const result: HandleResult = {
            mismatch: true,
            finished: false,
            typedIndex: this.typedCount,
            acceptedText: this.text.substring(0, this.typedCount)
          };
          return result;
        }
      }
    }
    if (this.typedCount >= this.chars.length && this.chars.length > 0) {
      this.finish();
    }
    const result: HandleResult = {
      mismatch: false,
      finished: this.finished,
      typedIndex: this.typedCount,
      acceptedText: value
    };
    return result;
  }

  private makeResult(mismatch: boolean, finished: boolean, acceptedText: string): HandleResult {
    const result: HandleResult = {
      mismatch: mismatch,
      finished: finished,
      typedIndex: this.typedCount,
      acceptedText: acceptedText
    };
    return result;
  }

  private syncPrefix(value: string): void {
    const limit: number = Math.min(value.length, this.typedCount);
    for (let i = 0; i < limit; i++) {
      if (value.charAt(i) !== this.chars[i]) {
        this.typedCount = i;
        break;
      }
    }
    if (value.length < this.typedCount) {
      this.typedCount = value.length;
    }
    for (let j = this.typedCount; j < this.states.length; j++) {
      this.states[j] = STATE_PENDING;
    }
    let correct: number = 0;
    for (let k = 0; k < this.typedCount; k++) {
      if (this.states[k] === STATE_CORRECT) {
        correct++;
      }
    }
    this.correctKeys = correct;
  }

  private addHit(key: string): void {
    const normalized: string = key.toLowerCase();
    const stored: number | undefined = this.hits.get(normalized);
    const current: number = stored !== undefined ? stored : 0;
    this.hits.set(normalized, current + 1);
  }

  private addErr(key: string): void {
    const normalized: string = key.toLowerCase();
    const stored: number | undefined = this.errs.get(normalized);
    const current: number = stored !== undefined ? stored : 0;
    this.errs.set(normalized, current + 1);
  }

  finish(): void {
    if (this.finished) {
      return;
    }
    this.finished = true;
    this.endTs = Date.now();
  }

  correctCharCount(): number {
    let count: number = 0;
    for (let i = 0; i < this.states.length; i++) {
      if (this.states[i] === STATE_CORRECT) {
        count++;
      }
    }
    return count;
  }

  snapshot(): TestResult {
    const elapsed: number = this.getElapsedMs();
    const minutes: number = elapsed > 0 ? elapsed / 60000 : 0;
    const correctChars: number = this.correctCharCount();
    const wpm: number = minutes > 0 ? (correctChars / 5) / minutes : 0;
    const kpm: number = minutes > 0 ? this.correctKeys / minutes : 0;
    const accuracy: number = this.totalKeys > 0 ? (this.correctKeys / this.totalKeys) * 100 : 100;
    const result: TestResult = {
      wpm: round1(wpm),
      kpm: round1(kpm),
      accuracy: round1(accuracy),
      durationMs: elapsed,
      charTotal: this.chars.length,
      charCorrect: correctChars,
      typedCount: this.typedCount,
      wrongKeys: this.wrongKeys
    };
    return result;
  }

  getKeyDeltas(): KeyDelta[] {
    const merged: Map<string, KeyDelta> = new Map<string, KeyDelta>();
    this.hits.forEach((count: number, key: string) => {
      const delta: KeyDelta = {
        key: key,
        hit: count,
        err: 0
      };
      merged.set(key, delta);
    });
    this.errs.forEach((count: number, key: string) => {
      const existing: KeyDelta | undefined = merged.get(key);
      if (existing !== undefined) {
        existing.err = count;
      } else {
        const delta: KeyDelta = {
          key: key,
          hit: 0,
          err: count
        };
        merged.set(key, delta);
      }
    });
    const list: KeyDelta[] = [];
    merged.forEach((delta: KeyDelta) => {
      list.push(delta);
    });
    return list;
  }
}

export function round1(value: number): number {
  return Math.round(value * 10) / 10;
}
