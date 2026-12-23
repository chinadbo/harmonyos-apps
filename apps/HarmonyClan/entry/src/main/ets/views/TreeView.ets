import router from '@ohos.router';
import { Person } from '../model/Person';
import { PersonDao } from '../db/PersonDao';
import { TreeLayout, TreeLayoutResult, TreeNode, TreeEdge } from '../service/TreeLayout';
import { PersonRow } from '../components/PersonRow';
import { EmptyView } from '../components/EmptyView';

@Component
export struct TreeView {
  @Prop @Watch('onActiveChange') active: number = 0;
  @Link @Watch('onActiveChange') refreshTick: number;
  @Link tabIndex: number;
  @State persons: Person[] = [];
  @State selectedId: number = 0;
  @State scale: number = 1;
  @State offsetX: number = 0;
  @State offsetY: number = 0;
  @State layoutNodes: TreeNode[] = [];
  @State layoutEdges: TreeEdge[] = [];
  @State layoutWidth: number = 0;
  @State layoutHeight: number = 0;
  @State private ctx: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.ctx);
  private canvasReady: boolean = false;
  private lastPanX: number = 0;
  private lastPanY: number = 0;
  private pinchBase: number = 1;

  aboutToAppear(): void {
    this.load();
  }

  onActiveChange(): void {
    this.load();
  }

  async load(): Promise<void> {
    const list: Person[] = await PersonDao.queryAll();
    this.persons = list;
    const layout: TreeLayoutResult = TreeLayout.layout(list);
    this.layoutNodes = layout.nodes;
    this.layoutEdges = layout.edges;
    this.layoutWidth = layout.width;
    this.layoutHeight = layout.height;
    if (this.selectedId > 0) {
      let found: boolean = false;
      for (let i = 0; i < list.length; i++) {
        if (list[i].id === this.selectedId) {
          found = true;
          break;
        }
      }
      if (!found) {
        this.selectedId = 0;
      }
    }
    this.redraw();
  }

  private clamp(v: number, lo: number, hi: number): number {
    if (v < lo) {
      return lo;
    }
    if (v > hi) {
      return hi;
    }
    return v;
  }

  private zoomBy(delta: number): void {
    this.scale = this.clamp(this.scale + delta, 0.4, 2.5);
    this.redraw();
  }

  private resetView(): void {
    this.scale = 1;
    this.offsetX = 0;
    this.offsetY = 0;
    this.redraw();
  }

  private truncName(name: string): string {
    if (name.length > 4) {
      return name.substring(0, 4) + '…';
    }
    return name;
  }

  private selectedPerson(): Person {
    for (let i = 0; i < this.persons.length; i++) {
      if (this.persons[i].id === this.selectedId) {
        return this.persons[i];
      }
    }
    return new Person();
  }

  private selectedSub(): string {
    const p: Person = this.selectedPerson();
    if (p.title !== '' && p.hometown !== '') {
      return p.title + ' · ' + p.hometown;
    }
    if (p.title !== '') {
      return p.title;
    }
    return p.hometown;
  }

  private roundRectPath(c: CanvasRenderingContext2D, x: number, y: number,
    w: number, h: number, r: number): void {
    c.beginPath();
    c.moveTo(x + r, y);
    c.lineTo(x + w - r, y);
    c.quadraticCurveTo(x + w, y, x + w, y + r);
    c.lineTo(x + w, y + h - r);
    c.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
    c.lineTo(x + r, y + h);
    c.quadraticCurveTo(x, y + h, x, y + h - r);
    c.lineTo(x, y + r);
    c.quadraticCurveTo(x, y, x + r, y);
    c.closePath();
  }

  private redraw(): void {
    if (!this.canvasReady) {
      return;
    }
    const c: CanvasRenderingContext2D = this.canvasCtx;
    const w: number = c.width;
    const h: number = c.height;
    c.clearRect(0, 0, w, h);
    if (this.layoutNodes.length === 0) {
      return;
    }
    c.save();
    c.translate(this.offsetX, this.offsetY);
    c.scale(this.scale, this.scale);

    const map: Map<number, TreeNode> = new Map<number, TreeNode>();
    for (let i = 0; i < this.layoutNodes.length; i++) {
      map.set(this.layoutNodes[i].id, this.layoutNodes[i]);
    }

    c.lineWidth = 2;
    for (let i = 0; i < this.layoutEdges.length; i++) {
      const e: TreeEdge = this.layoutEdges[i];
      const a: TreeNode | undefined = map.get(e.fromId);
      const b: TreeNode | undefined = map.get(e.toId);
      if (a === undefined || b === undefined) {
        continue;
      }
      if (e.kind === 'spouse') {
        c.setLineDash([6, 4]);
        c.strokeStyle = '#B9A88E';
        c.beginPath();
        c.moveTo(a.x + 45, a.y);
        c.lineTo(b.x - 45, b.y);
        c.stroke();
        c.setLineDash([]);
      } else {
        c.strokeStyle = '#D9C7A8';
        const midY: number = (a.y + 22 + (b.y - 22)) / 2;
        c.beginPath();
        c.moveTo(a.x, a.y + 22);
        c.lineTo(a.x, midY);
        c.lineTo(b.x, midY);
        c.lineTo(b.x, b.y - 22);
        c.stroke();
      }
    }

    c.textAlign = 'center';
    c.textBaseline = 'middle';
    for (let i = 0; i < this.layoutNodes.length; i++) {
      const n: TreeNode = this.layoutNodes[i];
      const selected: boolean = n.id === this.selectedId;
      const gx: number = n.x - 45;
      const gy: number = n.y - 22;

      this.roundRectPath(c, gx, gy, 90, 44, 8);
      c.fillStyle = selected ? '#FDF3F1' : '#FFFFFF';
      c.fill();
      c.lineWidth = selected ? 3 : 2;
      c.strokeStyle = selected ? '#C0392B' : (n.gender === 2 ? '#E08BA8' : '#3B6FB6');
      c.stroke();

      c.fillStyle = '#1B1F24';
      c.font = '14px sans-serif';
      c.fillText(this.truncName(n.name), n.x, n.y - 6, 82);

      c.fillStyle = '#7A828C';
      c.font = '10px sans-serif';
      c.fillText(`第${n.gen}世`, n.x, n.y + 13, 82);
    }
    c.restore();
  }

  private handleTap(localX: number, localY: number): void {
    const lx: number = (localX - this.offsetX) / this.scale;
    const ly: number = (localY - this.offsetY) / this.scale;
    let hit: number = 0;
    for (let i = this.layoutNodes.length - 1; i >= 0; i--) {
      const n: TreeNode = this.layoutNodes[i];
      if (lx >= n.x - 45 && lx <= n.x + 45 && ly >= n.y - 22 && ly <= n.y + 22) {
        hit = n.id;
        break;
      }
    }
    if (hit > 0) {
      this.selectedId = hit;
      this.redraw();
    }
  }

  build() {
    Column() {
      Row() {
        Text('世系')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B1F24')
          .layoutWeight(1)
        Button('−')
          .width(36)
          .height(36)
          .fontSize(18)
          .fontColor('#1B1F24')
          .backgroundColor('#FFFFFF')
          .padding(0)
          .margin({ right: 6 })
          .onClick(() => {
            this.zoomBy(-0.2);
          })
        Button('＋')
          .width(36)
          .height(36)
          .fontSize(18)
          .fontColor('#1B1F24')
          .backgroundColor('#FFFFFF')
          .padding(0)
          .margin({ right: 6 })
          .onClick(() => {
            this.zoomBy(0.2);
          })
        Button('复位')
          .height(36)
          .fontSize(13)
          .fontColor('#1B1F24')
          .backgroundColor('#FFFFFF')
          .padding({ left: 10, right: 10 })
          .onClick(() => {
            this.resetView();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      if (this.persons.length === 0) {
        Column() {
          EmptyView({ icon: '🌳', text: '还没有成员', hint: '先到成员页添加始祖' })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            Stack() {
              Canvas(this.canvasCtx)
                .width('100%')
                .height(460)
                .onReady(() => {
                  this.canvasReady = true;
                  this.redraw();
                })
            }
            .width('100%')
            .height(460)
            .gesture(
              GestureGroup(GestureMode.Parallel,
                PanGesture({ fingers: 1, distance: 3 })
                  .onActionStart((event: GestureEvent) => {
                    this.lastPanX = event.offsetX;
                    this.lastPanY = event.offsetY;
                  })
                  .onActionUpdate((event: GestureEvent) => {
                    this.offsetX += event.offsetX - this.lastPanX;
                    this.offsetY += event.offsetY - this.lastPanY;
                    this.lastPanX = event.offsetX;
                    this.lastPanY = event.offsetY;
                    this.redraw();
                  })
                  .onActionFinish(() => {
                    this.redraw();
                  }),
                PinchGesture({ fingers: 2, distance: 5 })
                  .onActionStart(() => {
                    this.pinchBase = this.scale;
                  })
                  .onActionUpdate((event: GestureEvent) => {
                    this.scale = this.clamp(this.pinchBase * event.scale, 0.4, 2.5);
                    this.redraw();
                  })
                  .onActionFinish(() => {
                    this.redraw();
                  }),
                TapGesture({ count: 1 })
                  .onAction((event: GestureEvent) => {
                    if (event.fingerList.length > 0) {
                      this.handleTap(event.fingerList[0].localX, event.fingerList[0].localY);
                    }
                  })
              )
            )
            .onAreaChange((oldValue: Area, newValue: Area) => {
              this.redraw();
            })
          }
          .width('100%')
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        if (this.selectedId > 0) {
          Column() {
            Column() {
              PersonRow({ person: this.selectedPerson(), sub: this.selectedSub() })
              Row({ space: 10 }) {
                Button('查看详情')
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(14)
                  .fontColor('#8B5A2B')
                  .backgroundColor('#F5EFE4')
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/PersonDetail', params: { id: this.selectedId } });
                  })
                Button('称谓计算')
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#8B5A2B')
                  .onClick(() => {
                    AppStorage.setOrCreate('kin_from', this.selectedId);
                    this.tabIndex = 2;
                  })
              }
              .width('100%')
              .margin({ top: 4 })
            }
            .width('100%')
            .padding(14)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
          }
          .width('100%')
          .padding({ left: 12, right: 12, bottom: 12 })
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F1EA')
  }
}
