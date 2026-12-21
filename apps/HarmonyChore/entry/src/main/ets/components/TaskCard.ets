import { DutyTask } from '../model/DutyTask';
import { MemberAvatar } from './MemberAvatar';

@Component
export struct TaskCard {
  @Prop task: DutyTask = new DutyTask();
  onCheck: (task: DutyTask) => void = () => {};
  onSkip: (task: DutyTask) => void = () => {};
  onSwap: (task: DutyTask) => void = () => {};
  onUnskip: (task: DutyTask) => void = () => {};

  private isPending(): boolean {
    return !this.task.done && !this.task.skipped;
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 12 }) {
        Stack({ alignContent: Alignment.Center }) {
          Text(this.task.icon)
            .fontSize(23)
        }
        .width(46)
        .height(46)
        .backgroundColor(this.task.done ? '#E5F4EC' : '#EEF5F4')
        .borderRadius(14)

        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(this.task.title)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.task.done ? '#9AA8AB' : '#1F2A2E')
              .decoration({ type: this.task.done ? TextDecorationType.LineThrough : TextDecorationType.None })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)

            if (this.task.overridden && this.isPending()) {
              Text('已换人')
                .fontSize(10)
                .fontColor('#D98B10')
                .backgroundColor('#FFF4E0')
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(8)
            }
          }
          .width('100%')

          Row({ space: 6 }) {
            if (this.task.assigneeId > 0) {
              MemberAvatar({
                name: this.task.assigneeName,
                colorHex: this.task.assigneeColor,
                size: 20
              })
            }
            Text(this.task.assigneeId > 0 ? this.task.assigneeName : '待分配成员')
              .fontSize(12)
              .fontColor('#5B6B6F')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text('· ' + this.task.dueInfo)
              .fontSize(12)
              .fontColor('#9AA8AB')
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        if (this.task.done) {
          Column({ space: 1 }) {
            Text('✓')
              .fontSize(15)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
            Text('已完成')
              .fontSize(10)
              .fontColor(Color.White)
          }
          .justifyContent(FlexAlign.Center)
          .width(52)
          .height(46)
          .backgroundColor('#3AAE7C')
          .borderRadius(14)
        } else if (this.task.skipped) {
          Column({ space: 1 }) {
            Text('⏭')
              .fontSize(14)
              .fontColor('#7C8B8F')
            Text('已跳过')
              .fontSize(10)
              .fontColor('#7C8B8F')
          }
          .justifyContent(FlexAlign.Center)
          .width(52)
          .height(46)
          .backgroundColor('#EDF1F1')
          .borderRadius(14)
        } else {
          Button('打卡')
            .type(ButtonType.Capsule)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .backgroundColor('#2E9B8A')
            .height(36)
            .padding({ left: 14, right: 14 })
            .onClick(() => {
              this.onCheck(this.task);
            })
        }
      }
      .width('100%')

      if (this.task.skipped && !this.task.done) {
        Row({ space: 6 }) {
          Text(this.task.reason !== '' ? '跳过原因：' + this.task.reason : '已跳过（未填写原因）')
            .fontSize(12)
            .fontColor('#8A979B')
            .layoutWeight(1)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text('撤销跳过')
            .fontSize(12)
            .fontColor('#2E9B8A')
            .onClick(() => {
              this.onUnskip(this.task);
            })
        }
        .width('100%')
        .padding({ left: 2, right: 2 })
      }

      if (this.isPending()) {
        Row({ space: 8 }) {
          Text('跳过')
            .fontSize(12)
            .fontColor('#7C8B8F')
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
            .backgroundColor('#F3F6F6')
            .borderRadius(10)
            .onClick(() => {
              this.onSkip(this.task);
            })
          Text('换人')
            .fontSize(12)
            .fontColor('#2E9B8A')
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
            .backgroundColor('#E7F4F1')
            .borderRadius(10)
            .onClick(() => {
              this.onSwap(this.task);
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(18)
    .shadow({ radius: 10, color: '#140E2A2A', offsetY: 2 })
  }
}
