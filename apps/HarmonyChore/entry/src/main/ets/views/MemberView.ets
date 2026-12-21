import promptAction from '@ohos.promptAction';
import { MemberDao } from '../db/MemberDao';
import { ChoreLogDao, MemberCount } from '../db/ChoreLogDao';
import { Member, MEMBER_COLORS } from '../model/Member';
import { DateUtil } from '../util/DateUtil';
import { MemberAvatar } from '../components/MemberAvatar';
import { EmptyView } from '../components/EmptyView';

class MemberRankItem {
  id: number = 0;
  name: string = '';
  colorHex: string = '#4DB6AC';
  total: number = 0;
  streak: number = 0;
  offDuty: boolean = false;
}

@Component
export struct MemberView {
  @Prop @Watch('onActiveChange') active: boolean = false;

  @State loading: boolean = true;
  @State members: Member[] = [];
  @State ranks: MemberRankItem[] = [];

  private memberDao: MemberDao = new MemberDao();
  private logDao: ChoreLogDao = new ChoreLogDao();
  private editingMember: Member | null = null;

  private editDialog: CustomDialogController = new CustomDialogController({
    builder: MemberEditDialog({
      getMember: (): Member | null => this.editingMember,
      getNextColor: (): string => MEMBER_COLORS[this.members.length % MEMBER_COLORS.length],
      getNames: (): string[] => this.memberNames(),
      onSave: (m: Member): void => {
        this.saveMember(m);
      },
      onDelete: (m: Member): void => {
        this.requestDelete(m);
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    if (this.active) {
      this.load();
    }
  }

  onActiveChange(propName: string): void {
    if (this.active) {
      this.load();
    }
  }

  private async load(): Promise<void> {
    try {
      const all: Member[] = await this.memberDao.queryAll();
      this.members = all;
      const counts: MemberCount[] = await this.logDao.countByMember();
      const today: string = DateUtil.todayStr();
      const list: MemberRankItem[] = [];
      for (let i = 0; i < all.length; i++) {
        const m: Member = all[i];
        const item: MemberRankItem = new MemberRankItem();
        item.id = m.id;
        item.name = m.name;
        item.colorHex = m.colorHex;
        item.offDuty = m.offDuty;
        let total: number = 0;
        for (let j = 0; j < counts.length; j++) {
          if (counts[j].memberId === m.id) {
            total = counts[j].count;
            break;
          }
        }
        item.total = total;
        const dates: string[] = await this.logDao.queryDoneDates(m.id);
        item.streak = ChoreLogDao.computeStreak(dates, today);
        list.push(item);
      }
      list.sort((a: MemberRankItem, b: MemberRankItem): number => {
        if (a.total === b.total) {
          return a.id - b.id;
        }
        return b.total - a.total;
      });
      this.ranks = list;
    } catch (err) {
      console.error('MemberView load failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '成员数据加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private memberNames(): string[] {
    const names: string[] = [];
    for (let i = 0; i < this.members.length; i++) {
      names.push(this.members[i].name);
    }
    return names;
  }

  private activeTotal(): number {
    let cnt: number = 0;
    for (let i = 0; i < this.members.length; i++) {
      if (!this.members[i].offDuty) {
        cnt++;
      }
    }
    return cnt;
  }

  private totalOfMember(id: number): number {
    for (let i = 0; i < this.ranks.length; i++) {
      if (this.ranks[i].id === id) {
        return this.ranks[i].total;
      }
    }
    return 0;
  }

  private streakOfMember(id: number): number {
    for (let i = 0; i < this.ranks.length; i++) {
      if (this.ranks[i].id === id) {
        return this.ranks[i].streak;
      }
    }
    return 0;
  }

  private maxTotal(): number {
    let max: number = 0;
    for (let i = 0; i < this.ranks.length; i++) {
      if (this.ranks[i].total > max) {
        max = this.ranks[i].total;
      }
    }
    return Math.max(1, max);
  }

  private openAdd(): void {
    this.editingMember = null;
    this.editDialog.open();
  }

  private openEdit(m: Member): void {
    this.editingMember = m;
    this.editDialog.open();
  }

  private async saveMember(m: Member): Promise<void> {
    try {
      if (m.id > 0) {
        await this.memberDao.update(m);
        promptAction.showToast({ message: '已保存修改' });
      } else {
        m.createdAt = Date.now();
        await this.memberDao.insert(m);
        promptAction.showToast({ message: '已添加成员：' + m.name });
      }
      await this.load();
    } catch (err) {
      console.error('saveMember failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '保存失败，请重试' });
    }
  }

  private async requestDelete(m: Member): Promise<void> {
    try {
      const count: number = await this.memberDao.countLogs(m.id);
      const msg: string = count > 0
        ? '确定删除「' + m.name + '」吗？TA 的 ' + count.toString() + ' 条打卡/跳过记录也会一并删除。'
        : '确定删除「' + m.name + '」吗？';
      AlertDialog.show({
        title: '删除成员',
        message: msg,
        autoCancel: true,
        primaryButton: {
          value: '取消',
          action: () => {
          }
        },
        secondaryButton: {
          value: '删除',
          fontColor: '#E86A5E',
          action: () => {
            this.deleteMember(m.id);
          }
        }
      });
    } catch (err) {
      console.error('requestDelete failed: ' + JSON.stringify(err));
    }
  }

  private async deleteMember(id: number): Promise<void> {
    try {
      await this.memberDao.delete(id);
      promptAction.showToast({ message: '已删除成员及其记录' });
      await this.load();
    } catch (err) {
      console.error('deleteMember failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '删除失败，请重试' });
    }
  }

  private async toggleOffDuty(m: Member, offDuty: boolean): Promise<void> {
    try {
      await this.memberDao.setOffDuty(m.id, offDuty);
      promptAction.showToast({ message: offDuty ? m.name + ' 已设为免值' : m.name + ' 已恢复值班' });
      await this.load();
    } catch (err) {
      console.error('toggleOffDuty failed: ' + JSON.stringify(err));
      promptAction.showToast({ message: '状态更新失败' });
    }
  }

  private rankBadge(index: number): string {
    if (index === 0) {
      return '🥇';
    }
    if (index === 1) {
      return '🥈';
    }
    if (index === 2) {
      return '🥉';
    }
    return (index + 1).toString();
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Row() {
          Column({ space: 3 }) {
            Text('家庭成员')
              .fontSize(23)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2A2E')
            Text('共 ' + this.members.length.toString() + ' 位 · 在值 ' + this.activeTotal().toString() + ' 位')
              .fontSize(12)
              .fontColor('#7C8B8F')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Text('＋ 添加')
            .fontSize(12)
            .fontColor(Color.White)
            .padding({ left: 12, right: 12, top: 7, bottom: 7 })
            .backgroundColor('#2E9B8A')
            .borderRadius(12)
            .onClick(() => {
              this.openAdd();
            })
        }
        .width('100%')

        if (this.loading) {
          Column({ space: 10 }) {
            LoadingProgress()
              .width(36)
              .height(36)
              .color('#2E9B8A')
            Text('正在加载成员…')
              .fontSize(12)
              .fontColor('#8A979B')
          }
          .width('100%')
          .padding({ top: 60 })
        } else if (this.members.length === 0) {
          EmptyView({
            icon: '👪',
            title: '还没有家庭成员',
            subtitle: '添加家庭成员后，家务会按成员轮值自动分配，支持标记免值/休息',
            actionText: '添加第一位成员',
            onAction: () => {
              this.openAdd();
            }
          })
        } else {
          Column({ space: 10 }) {
            ForEach(this.members, (m: Member) => {
              Row({ space: 10 }) {
                MemberAvatar({ name: m.name, colorHex: m.colorHex, size: 40 })
                Column({ space: 3 }) {
                  Row({ space: 6 }) {
                    Text(m.name)
                      .fontSize(15)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(m.offDuty ? '#8A979B' : '#1F2A2E')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    if (m.offDuty) {
                      Text('免值中')
                        .fontSize(10)
                        .fontColor('#B7791F')
                        .backgroundColor('#FFF4E0')
                        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                        .borderRadius(8)
                    }
                  }
                  Text('累计完成 ' + this.totalOfMember(m.id).toString() + ' 次 · 连续打卡 ' +
                    this.streakOfMember(m.id).toString() + ' 天')
                    .fontSize(11)
                    .fontColor('#8A979B')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Column({ space: 1 }) {
                  Text('免值')
                    .fontSize(9)
                    .fontColor('#9AA8AB')
                  Toggle({ type: ToggleType.Switch, isOn: m.offDuty })
                    .selectedColor('#F5A623')
                    .onChange((isOn: boolean) => {
                      if (isOn !== m.offDuty) {
                        this.toggleOffDuty(m, isOn);
                      }
                    })
                }
                .alignItems(HorizontalAlign.Center)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(Color.White)
              .borderRadius(16)
              .opacity(m.offDuty ? 0.78 : 1)
              .shadow({ radius: 8, color: '#120E2A2A', offsetY: 2 })
              .onClick(() => {
                this.openEdit(m);
              })
            }, (m: Member): string => m.id.toString() + '|' + m.name + '|' + m.colorHex + '|' +
              (m.offDuty ? '1' : '0') + '|' + this.totalOfMember(m.id).toString())
          }
          .width('100%')

          Row({ space: 6 }) {
            Text('💡')
              .fontSize(12)
            Text('标记为免值的成员不会被轮值指派，但仍保留历史记录与排名')
              .fontSize(11)
              .fontColor('#8A979B')
              .layoutWeight(1)
          }
          .width('100%')
          .padding({ left: 4, right: 4 })

          Column({ space: 10 }) {
            Row() {
              Text('完成总榜')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1F2A2E')
                .layoutWeight(1)
              Text('按累计完成次数排序')
                .fontSize(11)
                .fontColor('#9AA8AB')
            }
            .width('100%')

            if (this.ranks.length === 0) {
              Text('还没有打卡记录，完成家务后会出现在这里')
                .fontSize(12)
                .fontColor('#8A979B')
                .padding({ top: 10, bottom: 10 })
            } else {
              ForEach(this.ranks, (item: MemberRankItem, index: number) => {
                Column({ space: 6 }) {
                  Row({ space: 8 }) {
                    Text(this.rankBadge(index))
                      .fontSize(index < 3 ? 18 : 13)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#7C8B8F')
                      .width(24)
                      .textAlign(TextAlign.Center)
                    MemberAvatar({ name: item.name, colorHex: item.colorHex, size: 28 })
                    Column({ space: 1 }) {
                      Text(item.name)
                        .fontSize(14)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#1F2A2E')
                      Text('连续打卡 ' + item.streak.toString() + ' 天')
                        .fontSize(10)
                        .fontColor('#9AA8AB')
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)

                    Text(item.total.toString())
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(item.colorHex)
                    Text('次')
                      .fontSize(11)
                      .fontColor('#9AA8AB')
                  }
                  .width('100%')

                  Progress({
                    value: item.total,
                    total: this.maxTotal(),
                    type: ProgressType.Linear
                  })
                    .width('100%')
                    .color(item.colorHex)
                    .backgroundColor('#EDF2F1')
                    .style({ strokeWidth: 6 })
                }
                .width('100%')
                .padding({ top: 4, bottom: 4 })
              }, (item: MemberRankItem): string => 'rank_' + item.id.toString() + '|' + item.total.toString() +
                '|' + item.streak.toString() + '|' + item.name)
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Color.White)
          .borderRadius(18)
          .shadow({ radius: 10, color: '#140E2A2A', offsetY: 2 })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F7F6')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}

@CustomDialog
struct MemberEditDialog {
  controller?: CustomDialogController;
  getMember: () => Member | null = () => null;
  getNextColor: () => string = () => '#4DB6AC';
  getNames: () => string[] = () => [];
  onSave: (member: Member) => void = () => {};
  onDelete: (member: Member) => void = () => {};

  @State name: string = '';
  @State colorHex: string = '#4DB6AC';
  @State editingId: number = 0;
  @State createdAt: number = 0;
  @State errorMsg: string = '';

  aboutToAppear(): void {
    const m: Member | null = this.getMember();
    this.errorMsg = '';
    if (m !== null) {
      this.name = m.name;
      this.colorHex = m.colorHex;
      this.editingId = m.id;
      this.createdAt = m.createdAt;
    } else {
      this.name = '';
      this.colorHex = this.getNextColor();
      this.editingId = 0;
      this.createdAt = 0;
    }
  }

  private submit(): void {
    const n: string = this.name.trim();
    if (n === '') {
      this.errorMsg = '请填写成员昵称';
      return;
    }
    const names: string[] = this.getNames();
    const current: Member | null = this.getMember();
    const originalName: string = current !== null ? current.name : '';
    for (let i = 0; i < names.length; i++) {
      if (names[i] === n && names[i] !== originalName) {
        this.errorMsg = '已有同名成员，换一个昵称吧';
        return;
      }
    }
    const m: Member = new Member();
    m.id = this.editingId;
    m.name = n;
    m.colorHex = this.colorHex;
    m.offDuty = this.editingId > 0 ? this.currentOffDuty() : false;
    m.createdAt = this.createdAt;
    this.onSave(m);
    this.controller?.close();
  }

  private currentOffDuty(): boolean {
    const m: Member | null = this.getMember();
    return m !== null ? m.offDuty : false;
  }

  build() {
    Column({ space: 14 }) {
      Text(this.editingId > 0 ? '编辑成员' : '添加家庭成员')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2A2E')

      Row({ space: 10 }) {
        MemberAvatar({ name: this.name, colorHex: this.colorHex, size: 44 })
        TextInput({ text: this.name, placeholder: '成员昵称，如：爸爸' })
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#F3F6F6')
          .borderRadius(12)
          .maxLength(12)
          .onChange((value: string) => {
            this.name = value;
            if (value.trim() !== '') {
              this.errorMsg = '';
            }
          })
      }
      .width('100%')

      Column({ space: 6 }) {
        Text('头像颜色')
          .fontSize(12)
          .fontColor('#5B6B6F')
          .width('100%')
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(MEMBER_COLORS, (color: string) => {
            Stack({ alignContent: Alignment.Center }) {
              if (this.colorHex === color) {
                Text('✓')
                  .fontSize(12)
                  .fontColor(Color.White)
                  .fontWeight(FontWeight.Bold)
              }
            }
            .width(32)
            .height(32)
            .backgroundColor(color)
            .borderRadius(16)
            .margin({ right: 10, bottom: 8 })
            .border({ width: this.colorHex === color ? 2 : 0, color: '#1F2A2E' })
            .onClick(() => {
              this.colorHex = color;
            })
          }, (color: string): string => 'color_' + color)
        }
        .width('100%')
      }
      .width('100%')

      if (this.errorMsg !== '') {
        Text(this.errorMsg)
          .fontSize(12)
          .fontColor('#E86A5E')
          .width('100%')
      }

      Row({ space: 10 }) {
        if (this.editingId > 0) {
          Button('删除')
            .height(42)
            .fontSize(14)
            .fontColor('#E86A5E')
            .backgroundColor('#FDEDEB')
            .padding({ left: 16, right: 16 })
            .onClick(() => {
              const m: Member | null = this.getMember();
              this.controller?.close();
              if (m !== null) {
                this.onDelete(m);
              }
            })
        }
        Button('取消')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#5B6B6F')
          .backgroundColor('#EEF2F2')
          .onClick(() => {
            this.controller?.close();
          })
        Button('保存')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#2E9B8A')
          .onClick(() => {
            this.submit();
          })
      }
      .width('100%')
    }
    .width('88%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(22)
  }
}
