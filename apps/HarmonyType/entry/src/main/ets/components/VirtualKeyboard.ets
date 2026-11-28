export interface KeyDef {
  label: string;
  code: string;
  finger: number;
  flex: number;
  kind: string;
}

function key(label: string, code: string, finger: number, flex: number, kind: string): KeyDef {
  const item: KeyDef = {
    label: label,
    code: code,
    finger: finger,
    flex: flex,
    kind: kind
  };
  return item;
}

export const KEY_ROWS: KeyDef[][] = [
  [
    key('`', 'backquote', 1, 1, 'char'),
    key('1', 'digit1', 1, 1, 'char'),
    key('2', 'digit2', 2, 1, 'char'),
    key('3', 'digit3', 3, 1, 'char'),
    key('4', 'digit4', 4, 1, 'char'),
    key('5', 'digit5', 4, 1, 'char'),
    key('6', 'digit6', 5, 1, 'char'),
    key('7', 'digit7', 5, 1, 'char'),
    key('8', 'digit8', 6, 1, 'char'),
    key('9', 'digit9', 7, 1, 'char'),
    key('0', 'digit0', 8, 1, 'char'),
    key('-', 'minus', 8, 1, 'char'),
    key('=', 'equal', 8, 1, 'char'),
    key('⌫', 'backspace', 8, 1.4, 'back')
  ],
  [
    key('Tab', 'tab', 1, 1.5, 'mod'),
    key('q', 'q', 1, 1, 'char'),
    key('w', 'w', 2, 1, 'char'),
    key('e', 'e', 3, 1, 'char'),
    key('r', 'r', 4, 1, 'char'),
    key('t', 't', 4, 1, 'char'),
    key('y', 'y', 5, 1, 'char'),
    key('u', 'u', 5, 1, 'char'),
    key('i', 'i', 6, 1, 'char'),
    key('o', 'o', 7, 1, 'char'),
    key('p', 'p', 8, 1, 'char'),
    key('[', 'bracketleft', 8, 1, 'char'),
    key(']', 'bracketright', 8, 1, 'char'),
    key('\\', 'backslash', 8, 1, 'char')
  ],
  [
    key('Caps', 'capslock', 1, 1.6, 'mod'),
    key('a', 'a', 1, 1, 'char'),
    key('s', 's', 2, 1, 'char'),
    key('d', 'd', 3, 1, 'char'),
    key('f', 'f', 4, 1, 'char'),
    key('g', 'g', 4, 1, 'char'),
    key('h', 'h', 5, 1, 'char'),
    key('j', 'j', 5, 1, 'char'),
    key('k', 'k', 6, 1, 'char'),
    key('l', 'l', 7, 1, 'char'),
    key(';', 'semicolon', 8, 1, 'char'),
    key('\'', 'quote', 8, 1, 'char'),
    key('↵', 'enter', 8, 1.6, 'mod')
  ],
  [
    key('⇧', 'shiftleft', 1, 1.7, 'mod'),
    key('z', 'z', 1, 1, 'char'),
    key('x', 'x', 2, 1, 'char'),
    key('c', 'c', 3, 1, 'char'),
    key('v', 'v', 4, 1, 'char'),
    key('b', 'b', 4, 1, 'char'),
    key('n', 'n', 5, 1, 'char'),
    key('m', 'm', 6, 1, 'char'),
    key(',', 'comma', 7, 1, 'char'),
    key('.', 'period', 8, 1, 'char'),
    key('/', 'slash', 8, 1, 'char'),
    key('⇧', 'shiftright', 8, 1.7, 'mod')
  ],
  [
    key('Ctrl', 'controlleft', 1, 1.4, 'mod'),
    key('Alt', 'altleft', 1, 1.2, 'mod'),
    key('⌘', 'meta', 1, 1.2, 'mod'),
    key('空格', 'space', 4, 5, 'space'),
    key('←', 'arrowleft', 5, 1, 'mod'),
    key('↑', 'arrowup', 5, 1, 'mod'),
    key('↓', 'arrowdown', 6, 1, 'mod'),
    key('→', 'arrowright', 7, 1, 'mod'),
    key('Home', 'home', 8, 1.1, 'mod'),
    key('End', 'end', 8, 1.1, 'mod'),
    key('Fn', 'fn', 8, 1, 'mod'),
    key('Del', 'delete', 8, 1, 'mod')
  ]
];

export function fingerColor(finger: number): string {
  if (finger === 1) {
    return '#FCA5A5';
  }
  if (finger === 2) {
    return '#FDBA74';
  }
  if (finger === 3) {
    return '#FDE047';
  }
  if (finger === 4) {
    return '#86EFAC';
  }
  if (finger === 5) {
    return '#93C5FD';
  }
  if (finger === 6) {
    return '#A5B4FC';
  }
  if (finger === 7) {
    return '#D8B4FE';
  }
  return '#F9A8D4';
}

export function fingerForKey(label: string): number {
  const target: string = label.toLowerCase();
  for (let r = 0; r < KEY_ROWS.length; r++) {
    const row: KeyDef[] = KEY_ROWS[r];
    for (let i = 0; i < row.length; i++) {
      if (row[i].label.toLowerCase() === target) {
        return row[i].finger;
      }
    }
  }
  return 0;
}

@Component
export struct VirtualKeyboard {
  @Prop currentKey: string = '';
  onKeyTap: (key: KeyDef) => void = () => {};

  private isActive(item: KeyDef): boolean {
    const cur: string = this.currentKey;
    if (cur.length === 0) {
      return false;
    }
    if (cur === ' ') {
      return item.kind === 'space';
    }
    if (item.kind !== 'char' && item.kind !== 'space') {
      return false;
    }
    return item.label.toLowerCase() === cur.toLowerCase();
  }

  private labelSize(item: KeyDef): number {
    return item.label.length <= 1 ? 13 : 10;
  }

  build() {
    Column() {
      ForEach(KEY_ROWS, (row: KeyDef[], rowIndex: number) => {
        Row() {
          ForEach(row, (item: KeyDef, index: number) => {
            Column() {
              Text(item.label)
                .fontSize(this.labelSize(item))
                .fontWeight(FontWeight.Medium)
                .fontColor(this.isActive(item) ? '#FFFFFF' : '#334155')
                .maxLines(1)
              Row()
                .height(3)
                .width('52%')
                .borderRadius(2)
                .backgroundColor(this.isActive(item) ? '#FFFFFF' : fingerColor(item.finger))
            }
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .layoutWeight(item.flex)
            .height(38)
            .margin(2)
            .borderRadius(7)
            .backgroundColor(this.isActive(item) ? '#6366F1' : '#F1F5F9')
            .border({ width: 1, color: this.isActive(item) ? '#4F46E5' : '#E2E8F0' })
            .onClick(() => {
              if (item.kind !== 'mod') {
                this.onKeyTap(item);
              }
            })
          }, (item: KeyDef, index: number) => `${rowIndex}-${index}`)
        }
        .width('100%')
      }, (row: KeyDef[], rowIndex: number) => `row-${rowIndex}`)
    }
    .width('100%')
    .padding(6)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
  }
}
