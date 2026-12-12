export enum GuestSide {
  GROOM = 0,
  BRIDE = 1,
  BOTH = 2
}

export enum RsvpStatus {
  PENDING = 0,
  YES = 1,
  NO = 2
}

export enum PayStatus {
  UNPAID = 0,
  PAID = 1
}

export enum TableKind {
  MAIN = 0,
  RELATIVE = 1,
  COLLEAGUE = 2,
  CLASSMATE = 3
}

export enum TaskStage {
  D180 = 0,
  D90 = 1,
  D30 = 2,
  D7 = 3,
  DDAY = 4
}

export const SIDE_LABELS: string[] = ['男方', '女方', '双方'];
export const RSVP_LABELS: string[] = ['待定', '出席', '缺席'];
export const PAY_LABELS: string[] = ['未付', '已付'];
export const STAGE_LABELS: string[] = ['D-180', 'D-90', 'D-30', 'D-7', 'D-Day'];
export const TABLE_KIND_LABELS: string[] = ['主桌', '亲友', '同事', '同学'];
