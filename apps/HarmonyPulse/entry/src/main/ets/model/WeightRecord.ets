/** Body weight record entity. Values are always stored in kilograms. */
export interface WeightRecord {
  id: number;
  value: number;
  measureTime: number;
  note: string;
  createdAt: number;
}

const KG_TO_LB: number = 2.20462262;

export function kgToDisplay(kg: number, unit: string): number {
  const raw: number = unit === 'lb' ? kg * KG_TO_LB : kg;
  return Math.round(raw * 10) / 10;
}

export function displayToKg(value: number, unit: string): number {
  return unit === 'lb' ? value / KG_TO_LB : value;
}

export function weightUnitLabel(unit: string): string {
  return unit === 'lb' ? 'lb' : 'kg';
}

export function emptyWeightRecord(): WeightRecord {
  return {
    id: 0,
    value: 0,
    measureTime: 0,
    note: '',
    createdAt: 0
  };
}
