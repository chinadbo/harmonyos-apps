import { Person } from '../model/Person';
import { KinResult } from '../model/KinResult';

interface Neighbor {
  id: number;
  sym: string;
}

export class KinService {
  static buildAdj(persons: Person[]): Map<number, Person> {
    const map: Map<number, Person> = new Map<number, Person>();
    for (let i = 0; i < persons.length; i++) {
      map.set(persons[i].id, persons[i]);
    }
    return map;
  }

  private static neighbors(curId: number, map: Map<number, Person>, persons: Person[]): Neighbor[] {
    const res: Neighbor[] = [];
    const cur: Person | undefined = map.get(curId);
    if (cur === undefined) {
      return res;
    }
    if (cur.fatherId > 0 && map.has(cur.fatherId)) {
      const nb: Neighbor = { id: cur.fatherId, sym: 'F' };
      res.push(nb);
    }
    if (cur.motherId > 0 && map.has(cur.motherId) && cur.motherId !== cur.fatherId) {
      const nb: Neighbor = { id: cur.motherId, sym: 'M' };
      res.push(nb);
    }
    for (let i = 0; i < persons.length; i++) {
      const c: Person = persons[i];
      if (c.id === curId) {
        continue;
      }
      if (c.fatherId === curId || c.motherId === curId) {
        const nb: Neighbor = { id: c.id, sym: c.gender === 2 ? 'D' : 'S' };
        res.push(nb);
      }
    }
    if (cur.spouseId > 0 && cur.spouseId !== curId && map.has(cur.spouseId)) {
      const sp: Person | undefined = map.get(cur.spouseId);
      if (sp !== undefined) {
        const nb: Neighbor = { id: sp.id, sym: sp.gender === 2 ? 'W' : 'H' };
        res.push(nb);
      }
    }
    return res;
  }

  static findPath(persons: Person[], fromId: number, toId: number): string {
    if (fromId === toId) {
      return '';
    }
    const map: Map<number, Person> = KinService.buildAdj(persons);
    if (!map.has(fromId) || !map.has(toId)) {
      return '';
    }
    const parentNode: Map<number, number> = new Map<number, number>();
    const edgeSym: Map<number, string> = new Map<number, string>();
    const visited: Set<number> = new Set<number>();
    const queue: number[] = [];
    queue.push(fromId);
    visited.add(fromId);
    let head: number = 0;
    while (head < queue.length) {
      const cur: number = queue[head];
      head++;
      const nbs: Neighbor[] = KinService.neighbors(cur, map, persons);
      for (let i = 0; i < nbs.length; i++) {
        const nb: Neighbor = nbs[i];
        if (visited.has(nb.id)) {
          continue;
        }
        visited.add(nb.id);
        parentNode.set(nb.id, cur);
        edgeSym.set(nb.id, nb.sym);
        if (nb.id === toId) {
          const pathArr: string[] = [];
          let node: number = toId;
          while (node !== fromId) {
            const sym: string | undefined = edgeSym.get(node);
            const par: number | undefined = parentNode.get(node);
            if (sym === undefined || par === undefined) {
              return '';
            }
            pathArr.push(sym);
            node = par;
          }
          pathArr.reverse();
          return pathArr.join('');
        }
        queue.push(nb.id);
      }
    }
    return '';
  }

  static kinCall(persons: Person[], fromId: number, toId: number): KinResult {
    const result: KinResult = new KinResult();
    if (fromId === toId) {
      result.ok = false;
      result.pathDesc = '同一人';
      return result;
    }
    const path: string = KinService.findPath(persons, fromId, toId);
    if (path.length === 0) {
      result.ok = false;
      result.pathDesc = '无亲属关系或关系链断开';
      return result;
    }
    const map: Map<number, Person> = KinService.buildAdj(persons);
    const syms: string[] = KinService.splitSyms(path);
    const myToThem: string = KinService.computeTerm(syms, fromId, toId, map, persons);
    let themToMe: string = '';
    const revPath: string = KinService.findPath(persons, toId, fromId);
    if (revPath.length > 0) {
      themToMe = KinService.computeTerm(KinService.splitSyms(revPath), toId, fromId, map, persons);
    }
    result.myToThem = myToThem;
    result.themToMe = themToMe;
    result.pathDesc = KinService.pathToChinese(syms);
    result.degree = syms.length;
    result.ok = myToThem.length > 0;
    return result;
  }

  private static splitSyms(path: string): string[] {
    const arr: string[] = [];
    for (let i = 0; i < path.length; i++) {
      arr.push(path.charAt(i));
    }
    return arr;
  }

  private static symToChinese(sym: string): string {
    if (sym === 'F') {
      return '父亲';
    }
    if (sym === 'M') {
      return '母亲';
    }
    if (sym === 'S') {
      return '儿子';
    }
    if (sym === 'D') {
      return '女儿';
    }
    if (sym === 'W') {
      return '妻子';
    }
    if (sym === 'H') {
      return '丈夫';
    }
    return '';
  }

  private static pathToChinese(syms: string[]): string {
    const words: string[] = [];
    for (let i = 0; i < syms.length; i++) {
      const w: string = KinService.symToChinese(syms[i]);
      if (w.length > 0) {
        words.push(w);
      }
    }
    return words.join('的');
  }

  private static isOlder(map: Map<number, Person>, aId: number, bId: number): boolean {
    const a: Person | undefined = map.get(aId);
    const b: Person | undefined = map.get(bId);
    if (a === undefined || b === undefined) {
      return aId < bId;
    }
    if (a.birth.length > 0 && b.birth.length > 0 && a.birth !== b.birth) {
      return a.birth < b.birth;
    }
    return aId < bId;
  }

  private static followPath(fromId: number, syms: string[], map: Map<number, Person>, persons: Person[]): number {
    let cur: number = fromId;
    for (let i = 0; i < syms.length; i++) {
      const p: Person | undefined = map.get(cur);
      if (p === undefined) {
        return -1;
      }
      const s: string = syms[i];
      if (s === 'F') {
        cur = p.fatherId;
      } else if (s === 'M') {
        cur = p.motherId;
      } else if (s === 'W' || s === 'H') {
        cur = p.spouseId;
      } else if (s === 'S' || s === 'D') {
        let found: number = -1;
        for (let j = 0; j < persons.length; j++) {
          const c: Person = persons[j];
          if (c.fatherId !== cur && c.motherId !== cur) {
            continue;
          }
          const male: boolean = c.gender !== 2;
          if ((s === 'S' && male) || (s === 'D' && !male)) {
            found = c.id;
            break;
          }
        }
        cur = found;
      } else {
        return -1;
      }
      if (cur <= 0 || !map.has(cur)) {
        return -1;
      }
    }
    return cur;
  }

  private static computeTerm(syms: string[], fromId: number, toId: number,
    map: Map<number, Person>, persons: Person[]): string {
    if (syms.length === 0) {
      return '';
    }
    const first: string = syms[0];
    if (first === 'W' || first === 'H') {
      if (syms.length === 1) {
        return first === 'W' ? '妻子' : '丈夫';
      }
      const self: Person | undefined = map.get(fromId);
      const spouseId: number = self !== undefined ? self.spouseId : 0;
      if (spouseId <= 0 || !map.has(spouseId)) {
        return KinService.pathToChinese(syms);
      }
      const rest: string[] = syms.slice(1);
      if (rest.length === 1) {
        if (rest[0] === 'F') {
          return first === 'W' ? '岳父' : '公公';
        }
        if (rest[0] === 'M') {
          return first === 'W' ? '岳母' : '婆婆';
        }
      }
      const sub: string = KinService.computeTerm(rest, spouseId, toId, map, persons);
      if (sub.length === 0) {
        return first === 'W' ? '妻子' : '丈夫';
      }
      return (first === 'W' ? '妻子的' : '丈夫的') + sub;
    }
    const last: string = syms[syms.length - 1];
    if (last === 'W' || last === 'H') {
      const blood: string[] = syms.slice(0, syms.length - 1);
      const target: Person | undefined = map.get(toId);
      let bloodEnd: number = target !== undefined ? target.spouseId : 0;
      if (bloodEnd <= 0 || !map.has(bloodEnd)) {
        for (let i = 0; i < persons.length; i++) {
          if (persons[i].spouseId === toId) {
            bloodEnd = persons[i].id;
            break;
          }
        }
      }
      if (bloodEnd <= 0 || !map.has(bloodEnd)) {
        return KinService.pathToChinese(syms);
      }
      const bloodTerm: string = KinService.computeTerm(blood, fromId, bloodEnd, map, persons);
      const bp: Person | undefined = map.get(bloodEnd);
      const gender: number = bp !== undefined ? bp.gender : 1;
      return KinService.spouseTerm(bloodTerm, gender, last);
    }
    let spouseIdx: number = -1;
    for (let i = 0; i < syms.length; i++) {
      if (syms[i] === 'W' || syms[i] === 'H') {
        spouseIdx = i;
        break;
      }
    }
    if (spouseIdx > 0) {
      const prefix: string[] = syms.slice(0, spouseIdx);
      const spouseSym: string = syms[spouseIdx];
      const suffix: string[] = syms.slice(spouseIdx + 1);
      const prefixEnd: number = KinService.followPath(fromId, prefix, map, persons);
      if (prefixEnd < 0) {
        return KinService.pathToChinese(syms);
      }
      const prefixTerm: string = KinService.computeTerm(prefix, fromId, prefixEnd, map, persons);
      const spWord: string = spouseSym === 'W' ? '的妻子' : '的丈夫';
      const pe: Person | undefined = map.get(prefixEnd);
      const spouseId: number = pe !== undefined ? pe.spouseId : 0;
      if (spouseId <= 0 || !map.has(spouseId)) {
        return prefixTerm + spWord;
      }
      const tail: string = KinService.computeTerm(suffix, spouseId, toId, map, persons);
      if (tail.length === 0) {
        return prefixTerm + spWord;
      }
      return prefixTerm + spWord + '的' + tail;
    }
    return KinService.computeBlood(syms, fromId, toId, map);
  }

  private static spouseTerm(bloodTerm: string, bloodGender: number, spouseSym: string): string {
    if (bloodTerm.length === 0) {
      return spouseSym === 'W' ? '妻子' : '丈夫';
    }
    if (spouseSym === 'W') {
      if (bloodTerm === '儿子') {
        return '儿媳';
      }
      if (bloodTerm === '父亲') {
        return '继母';
      }
      if (bloodTerm === '兄') {
        return '嫂子';
      }
      if (bloodTerm === '弟') {
        return '弟媳';
      }
      if (bloodTerm === '伯父') {
        return '伯母';
      }
      if (bloodTerm === '叔父') {
        return '婶婶';
      }
      if (bloodTerm === '舅父') {
        return '舅妈';
      }
      if (bloodTerm === '祖父') {
        return '祖母';
      }
      if (bloodTerm === '外祖父') {
        return '外祖母';
      }
      if (bloodTerm === '孙子') {
        return '孙媳';
      }
      if (bloodTerm === '外孙') {
        return '外孙媳';
      }
      if (bloodTerm === '堂兄') {
        return '堂嫂';
      }
      if (bloodTerm === '堂弟') {
        return '堂弟媳';
      }
      if (bloodTerm === '表兄') {
        return '表嫂';
      }
      if (bloodTerm === '表弟') {
        return '表弟媳';
      }
      if (bloodTerm === '侄子') {
        return '侄媳';
      }
      if (bloodTerm === '外甥') {
        return '外甥媳';
      }
      if (bloodTerm === '女婿') {
        return '女婿';
      }
      return bloodTerm + '的配偶';
    }
    if (bloodTerm === '女儿') {
      return '女婿';
    }
    if (bloodTerm === '姐') {
      return '姐夫';
    }
    if (bloodTerm === '妹') {
      return '妹夫';
    }
    if (bloodTerm === '姑母') {
      return '姑父';
    }
    if (bloodTerm === '姨母') {
      return '姨父';
    }
    if (bloodTerm === '孙女') {
      return '孙女婿';
    }
    if (bloodTerm === '外孙女') {
      return '外孙女婿';
    }
    if (bloodTerm === '侄女') {
      return '侄女婿';
    }
    if (bloodTerm === '外甥女') {
      return '外甥女婿';
    }
    if (bloodTerm === '堂姐') {
      return '堂姐夫';
    }
    if (bloodTerm === '堂妹') {
      return '堂妹夫';
    }
    if (bloodTerm === '表姐') {
      return '表姐夫';
    }
    if (bloodTerm === '表妹') {
      return '表妹夫';
    }
    if (bloodTerm === '妻子') {
      return '妻子';
    }
    return bloodTerm + '的配偶';
  }

  private static isPurePaternalUp(syms: string[], upCount: number): boolean {
    for (let i = 0; i < upCount; i++) {
      if (syms[i] !== 'F') {
        return false;
      }
    }
    return true;
  }

  private static isTang(syms: string[], upCount: number): boolean {
    if (!KinService.isPurePaternalUp(syms, upCount)) {
      return false;
    }
    return syms[upCount] === 'S';
  }

  private static computeBlood(syms: string[], fromId: number, toId: number, map: Map<number, Person>): string {
    let upCount: number = 0;
    while (upCount < syms.length && (syms[upCount] === 'F' || syms[upCount] === 'M')) {
      upCount++;
    }
    for (let i = upCount; i < syms.length; i++) {
      if (syms[i] !== 'S' && syms[i] !== 'D') {
        return KinService.pathToChinese(syms);
      }
    }
    const u: number = upCount;
    const d: number = syms.length - upCount;
    const target: Person | undefined = map.get(toId);
    const male: boolean = target === undefined || target.gender !== 2;

    if (u === 0) {
      if (d === 1) {
        return male ? '儿子' : '女儿';
      }
      if (d === 2) {
        if (syms[0] === 'D') {
          return male ? '外孙' : '外孙女';
        }
        return male ? '孙子' : '孙女';
      }
      if (d === 3) {
        return male ? '曾孙' : '曾孙女';
      }
      return '第' + d.toString() + '代晚辈';
    }

    if (d === 0) {
      if (u === 1) {
        return syms[0] === 'F' ? '父亲' : '母亲';
      }
      if (u === 2) {
        const paternal: boolean = syms[0] === 'F';
        const lastF: boolean = syms[1] === 'F';
        if (paternal) {
          return lastF ? '祖父' : '祖母';
        }
        return lastF ? '外祖父' : '外祖母';
      }
      if (u === 3) {
        const paternal: boolean = syms[0] === 'F';
        const lastF: boolean = syms[2] === 'F';
        if (paternal) {
          return lastF ? '曾祖父' : '曾祖母';
        }
        return lastF ? '外曾祖父' : '外曾祖母';
      }
      return '第' + u.toString() + '代长辈';
    }

    const targetOlder: boolean = KinService.isOlder(map, toId, fromId);

    if (u === 1) {
      if (d === 1) {
        if (male) {
          return targetOlder ? '兄' : '弟';
        }
        return targetOlder ? '姐' : '妹';
      }
      if (d === 2) {
        const siblingMale: boolean = syms[1] === 'S';
        if (siblingMale) {
          return male ? '侄子' : '侄女';
        }
        return male ? '外甥' : '外甥女';
      }
      return '远房晚辈';
    }

    if (u === 2) {
      const paternal: boolean = syms[0] === 'F';
      if (d === 1) {
        if (paternal) {
          if (male) {
            const me: Person | undefined = map.get(fromId);
            const fatherId: number = me !== undefined ? me.fatherId : 0;
            const refId: number = fatherId > 0 && map.has(fatherId) ? fatherId : fromId;
            const olderThanFather: boolean = KinService.isOlder(map, toId, refId);
            return olderThanFather ? '伯父' : '叔父';
          }
          return '姑母';
        }
        return male ? '舅父' : '姨母';
      }
      if (d === 2) {
        const prefix: string = KinService.isTang(syms, u) ? '堂' : '表';
        if (male) {
          return prefix + (targetOlder ? '兄' : '弟');
        }
        return prefix + (targetOlder ? '姐' : '妹');
      }
      if (d === 3) {
        const prefix: string = KinService.isTang(syms, u) ? '堂' : '表';
        return prefix + (male ? '侄' : '侄女');
      }
      return '远房晚辈';
    }

    if (u === 3) {
      const pureF: boolean = KinService.isPurePaternalUp(syms, u);
      if (d === 1) {
        if (pureF) {
          if (male) {
            const me: Person | undefined = map.get(fromId);
            let refId: number = fromId;
            if (me !== undefined) {
              const fp: Person | undefined = map.get(me.fatherId);
              if (fp !== undefined) {
                refId = fp.fatherId > 0 && map.has(fp.fatherId) ? fp.fatherId : fp.id;
              }
            }
            const olderThanGrandpa: boolean = KinService.isOlder(map, toId, refId);
            return olderThanGrandpa ? '伯祖父' : '叔祖父';
          }
          return '姑婆';
        }
        if (syms[0] === 'M') {
          return male ? '舅公' : '姨婆';
        }
        return male ? '表祖父' : '表祖母';
      }
      if (d === 2) {
        const prefix: string = pureF ? '堂' : '表';
        if (male) {
          const me: Person | undefined = map.get(fromId);
          const fatherId: number = me !== undefined ? me.fatherId : 0;
          const refId: number = fatherId > 0 && map.has(fatherId) ? fatherId : fromId;
          const olderThanFather: boolean = KinService.isOlder(map, toId, refId);
          return prefix + (olderThanFather ? '伯父' : '叔父');
        }
        return prefix + '姑母';
      }
      if (d === 3) {
        const prefix: string = pureF && syms[u] === 'S' ? '堂' : '表';
        if (male) {
          return prefix + (targetOlder ? '兄' : '弟');
        }
        return prefix + (targetOlder ? '姐' : '妹');
      }
      return '远房晚辈';
    }

    if (d < u) {
      return '远房长辈';
    }
    if (d === u) {
      if (male) {
        return '远房' + (targetOlder ? '兄' : '弟');
      }
      return '远房' + (targetOlder ? '姐' : '妹');
    }
    return '远房晚辈';
  }
}
