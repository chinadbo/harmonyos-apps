import { Person } from '../model/Person';

export interface TreeNode {
  id: number;
  name: string;
  x: number;
  y: number;
  gender: number;
  gen: number;
  hasSpouse: boolean;
}

export interface TreeEdge {
  fromId: number;
  toId: number;
  kind: string;
}

export interface TreeLayoutResult {
  nodes: TreeNode[];
  edges: TreeEdge[];
  width: number;
  height: number;
}

interface LayoutContext {
  map: Map<number, Person>;
  children: Map<number, Person[]>;
  spouseOfMain: Map<number, number>;
  nodes: TreeNode[];
  edges: TreeEdge[];
  cursor: number;
  visited: Set<number>;
}

const NODE_GAP: number = 120;
const GEN_GAP: number = 160;
const SPOUSE_OFFSET: number = 110;
const MARGIN: number = 80;

export class TreeLayout {
  static layout(persons: Person[]): TreeLayoutResult {
    const nodes: TreeNode[] = [];
    const edges: TreeEdge[] = [];
    if (persons.length === 0) {
      const empty: TreeLayoutResult = { nodes: nodes, edges: edges, width: 0, height: 0 };
      return empty;
    }
    const map: Map<number, Person> = new Map<number, Person>();
    for (let i = 0; i < persons.length; i++) {
      map.set(persons[i].id, persons[i]);
    }
    const sorted: Person[] = persons.slice().sort((a: Person, b: Person): number => a.id - b.id);
    const excluded: Set<number> = new Set<number>();
    const spouseOfMain: Map<number, number> = new Map<number, number>();
    for (let i = 0; i < sorted.length; i++) {
      const p: Person = sorted[i];
      if (p.spouseId <= 0 || p.spouseId === p.id) {
        continue;
      }
      const sp: Person | undefined = map.get(p.spouseId);
      if (sp === undefined || sp.id === p.id) {
        continue;
      }
      if (sp.spouseId !== p.id) {
        continue;
      }
      if (excluded.has(p.id) || excluded.has(sp.id)) {
        continue;
      }
      if (p.id < sp.id) {
        excluded.add(sp.id);
        spouseOfMain.set(p.id, sp.id);
      } else {
        excluded.add(p.id);
        spouseOfMain.set(sp.id, p.id);
      }
    }
    const children: Map<number, Person[]> = new Map<number, Person[]>();
    for (let i = 0; i < sorted.length; i++) {
      const p: Person = sorted[i];
      if (excluded.has(p.id)) {
        continue;
      }
      if (p.fatherId <= 0 || p.fatherId === p.id) {
        continue;
      }
      if (!map.has(p.fatherId) || excluded.has(p.fatherId)) {
        continue;
      }
      const list: Person[] | undefined = children.get(p.fatherId);
      if (list === undefined) {
        const created: Person[] = [];
        created.push(p);
        children.set(p.fatherId, created);
      } else {
        list.push(p);
      }
    }
    const ctx: LayoutContext = {
      map: map,
      children: children,
      spouseOfMain: spouseOfMain,
      nodes: nodes,
      edges: edges,
      cursor: 0,
      visited: new Set<number>()
    };
    const roots: Person[] = [];
    for (let i = 0; i < sorted.length; i++) {
      const p: Person = sorted[i];
      if (excluded.has(p.id)) {
        continue;
      }
      if (p.fatherId <= 0 || !map.has(p.fatherId) || excluded.has(p.fatherId) || p.fatherId === p.id) {
        roots.push(p);
      }
    }
    for (let i = 0; i < roots.length; i++) {
      if (!ctx.visited.has(roots[i].id)) {
        TreeLayout.layoutNode(ctx, roots[i]);
      }
    }
    for (let i = 0; i < sorted.length; i++) {
      const p: Person = sorted[i];
      if (excluded.has(p.id) || ctx.visited.has(p.id)) {
        continue;
      }
      TreeLayout.layoutNode(ctx, p);
    }
    let maxX: number = 0;
    let maxY: number = 0;
    for (let i = 0; i < nodes.length; i++) {
      if (nodes[i].x > maxX) {
        maxX = nodes[i].x;
      }
      if (nodes[i].y > maxY) {
        maxY = nodes[i].y;
      }
    }
    const result: TreeLayoutResult = {
      nodes: nodes,
      edges: edges,
      width: nodes.length > 0 ? maxX + MARGIN : 0,
      height: nodes.length > 0 ? maxY + MARGIN : 0
    };
    return result;
  }

  private static layoutNode(ctx: LayoutContext, p: Person): number {
    ctx.visited.add(p.id);
    const genRaw: number = p.generation > 0 ? p.generation : 1;
    const childListRaw: Person[] | undefined = ctx.children.get(p.id);
    const childList: Person[] = childListRaw !== undefined ? childListRaw : [];
    let x: number = 0;
    let firstX: number = -1;
    let lastX: number = -1;
    for (let i = 0; i < childList.length; i++) {
      const c: Person = childList[i];
      if (ctx.visited.has(c.id)) {
        continue;
      }
      const cx: number = TreeLayout.layoutNode(ctx, c);
      if (firstX < 0) {
        firstX = cx;
      }
      lastX = cx;
      const edge: TreeEdge = { fromId: p.id, toId: c.id, kind: 'parent' };
      ctx.edges.push(edge);
    }
    if (firstX < 0) {
      x = ctx.cursor * NODE_GAP + MARGIN;
      ctx.cursor++;
    } else {
      x = (firstX + lastX) / 2;
    }
    const y: number = (genRaw - 1) * GEN_GAP + MARGIN;
    const spouseId: number | undefined = ctx.spouseOfMain.get(p.id);
    const hasSpouse: boolean = spouseId !== undefined;
    const node: TreeNode = {
      id: p.id,
      name: p.name,
      x: x,
      y: y,
      gender: p.gender,
      gen: genRaw,
      hasSpouse: hasSpouse
    };
    ctx.nodes.push(node);
    if (spouseId !== undefined) {
      const sp: Person | undefined = ctx.map.get(spouseId);
      if (sp !== undefined) {
        const spGen: number = sp.generation > 0 ? sp.generation : genRaw;
        const spNode: TreeNode = {
          id: sp.id,
          name: sp.name,
          x: x + SPOUSE_OFFSET,
          y: y,
          gender: sp.gender,
          gen: spGen,
          hasSpouse: true
        };
        ctx.nodes.push(spNode);
        const spouseEdge: TreeEdge = { fromId: p.id, toId: sp.id, kind: 'spouse' };
        ctx.edges.push(spouseEdge);
      }
    }
    return x;
  }
}
