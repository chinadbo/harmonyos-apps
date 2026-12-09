import { BrewStepPlan, makePlan, resequence } from '../model/BrewStep';
import { toInt } from '../utils/Format';

@Component
export struct BrewStepEditor {
  @Link steps: BrewStepPlan[];

  private updateLabel(index: number, label: string): void {
    if (index >= 0 && index < this.steps.length) {
      this.steps[index].label = label;
    }
  }

  private updateDuration(index: number, text: string): void {
    if (index >= 0 && index < this.steps.length) {
      const value: number = Math.max(1, toInt(text, this.steps[index].durationSec));
      this.steps[index].durationSec = value;
    }
  }

  private updateWater(index: number, text: string): void {
    if (index >= 0 && index < this.steps.length) {
      const value: number = Math.max(0, toInt(text, this.steps[index].waterAmount));
      this.steps[index].waterAmount = value;
    }
  }

  private moveUp(index: number): void {
    if (index <= 0) {
      return;
    }
    const next: BrewStepPlan[] = [];
    this.steps.forEach((item: BrewStepPlan) => {
      next.push({
        seq: item.seq,
        label: item.label,
        durationSec: item.durationSec,
        waterAmount: item.waterAmount
      });
    });
    const tmp: BrewStepPlan = next[index - 1];
    next[index - 1] = next[index];
    next[index] = tmp;
    this.steps = resequence(next);
  }

  private moveDown(index: number): void {
    if (index >= this.steps.length - 1) {
      return;
    }
    const next: BrewStepPlan[] = [];
    this.steps.forEach((item: BrewStepPlan) => {
      next.push({
        seq: item.seq,
        label: item.label,
        durationSec: item.durationSec,
        waterAmount: item.waterAmount
      });
    });
    const tmp: BrewStepPlan = next[index + 1];
    next[index + 1] = next[index];
    next[index] = tmp;
    this.steps = resequence(next);
  }

  private removeStep(index: number): void {
    if (this.steps.length <= 1) {
      return;
    }
    const next: BrewStepPlan[] = [];
    this.steps.forEach((item: BrewStepPlan, i: number) => {
      if (i !== index) {
        next.push(item);
      }
    });
    this.steps = resequence(next);
  }

  private addStep(): void {
    const next: BrewStepPlan[] = this.steps.slice();
    next.push(makePlan('新步骤', 30, 0, next.length + 1));
    this.steps = resequence(next);
  }

  build() {
    Column({ space: 10 }) {
      ForEach(this.steps, (item: BrewStepPlan, index: number) => {
        Column({ space: 8 }) {
          Row() {
            Text('第 ' + (index + 1) + ' 段')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.brand_primary'))
              .layoutWeight(1)
            Text('上移')
              .fontSize(12)
              .fontColor(index <= 0 ? $r('app.color.divider') : $r('app.color.text_secondary'))
              .padding(4)
              .onClick(() => {
                this.moveUp(index);
              })
            Text('下移')
              .fontSize(12)
              .fontColor(index >= this.steps.length - 1 ? $r('app.color.divider') : $r('app.color.text_secondary'))
              .padding(4)
              .onClick(() => {
                this.moveDown(index);
              })
            Text('删除')
              .fontSize(12)
              .fontColor(this.steps.length <= 1 ? $r('app.color.divider') : $r('app.color.danger'))
              .padding(4)
              .onClick(() => {
                this.removeStep(index);
              })
          }
          .width('100%')

          Row({ space: 8 }) {
            TextInput({ text: item.label, placeholder: '步骤名称' })
              .fontSize(13)
              .layoutWeight(2)
              .height(38)
              .backgroundColor($r('app.color.surface_alt'))
              .borderRadius(8)
              .onChange((value: string) => {
                this.updateLabel(index, value);
              })
            TextInput({ text: '' + item.durationSec, placeholder: '秒' })
              .type(InputType.Number)
              .fontSize(13)
              .layoutWeight(1)
              .height(38)
              .backgroundColor($r('app.color.surface_alt'))
              .borderRadius(8)
              .onChange((value: string) => {
                this.updateDuration(index, value);
              })
            TextInput({ text: '' + item.waterAmount, placeholder: '克' })
              .type(InputType.Number)
              .fontSize(13)
              .layoutWeight(1)
              .height(38)
              .backgroundColor($r('app.color.surface_alt'))
              .borderRadius(8)
              .onChange((value: string) => {
                this.updateWater(index, value);
              })
          }
          .width('100%')

          Row({ space: 8 }) {
            Text('时长(秒)')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .width('33%')
              .textAlign(TextAlign.Center)
            Text('注水量(克)')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .width('33%')
              .textAlign(TextAlign.Center)
          }
          .width('100%')
        }
        .width('100%')
        .padding(10)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .border({ width: 1, color: $r('app.color.divider') })
      }, (item: BrewStepPlan, index: number) => 'step_' + index + '_' + item.seq + '_' + item.durationSec + '_' + item.waterAmount + '_' + item.label)

      Button('+ 添加注水段')
        .fontSize(14)
        .fontColor($r('app.color.brand_primary'))
        .backgroundColor($r('app.color.accent_soft'))
        .width('100%')
        .height(40)
        .borderRadius(10)
        .onClick(() => {
          this.addStep();
        })
    }
    .width('100%')
  }
}
