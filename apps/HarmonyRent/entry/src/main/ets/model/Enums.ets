export enum RoomStatus {
  VACANT = 0,
  RENTED = 1
}

export enum PayCycle {
  MONTH = 0,
  QUARTER = 1,
  YEAR = 2
}

export enum MeterKind {
  WATER = 0,
  ELEC = 1,
  GAS = 2
}

export enum RepairStatus {
  PENDING = 0,
  DOING = 1,
  DONE = 2
}

export const ROOM_STATUS_LABELS: string[] = ["空置", "在租"];
export const PAY_CYCLE_LABELS: string[] = ["月付", "季付", "年付"];
export const METER_KIND_LABELS: string[] = ["水", "电", "燃气"];
export const REPAIR_STATUS_LABELS: string[] = ["待处理", "处理中", "已完成"];
export const PROPERTY_TYPES: string[] = ["住宅", "公寓", "合租", "商铺"];
