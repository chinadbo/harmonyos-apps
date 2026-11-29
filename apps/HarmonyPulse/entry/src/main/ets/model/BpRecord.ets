/** Blood pressure record entity. */
export interface BpRecord {
  id: number;
  systolic: number;
  diastolic: number;
  heartRate: number;
  measureTime: number;
  note: string;
  createdAt: number;
}

export function emptyBpRecord(): BpRecord {
  return {
    id: 0,
    systolic: 0,
    diastolic: 0,
    heartRate: 0,
    measureTime: 0,
    note: '',
    createdAt: 0
  };
}
