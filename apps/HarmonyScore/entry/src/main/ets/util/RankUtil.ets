export function rankOf(values: number[], lowWins: boolean): number[] {
  const res: number[] = [];
  for (let i: number = 0; i < values.length; i++) {
    let rank: number = 1;
    for (let j: number = 0; j < values.length; j++) {
      const better: boolean = lowWins ? values[j] < values[i] : values[j] > values[i];
      if (better) {
        rank++;
      }
    }
    res.push(rank);
  }
  return res;
}

export function totalOf(values: number[]): number {
  let sum: number = 0;
  for (let i: number = 0; i < values.length; i++) {
    sum += values[i];
  }
  return sum;
}

export function winnerIndex(values: number[], lowWins: boolean): number {
  if (values.length === 0) {
    return -1;
  }
  let idx: number = 0;
  for (let i: number = 1; i < values.length; i++) {
    const better: boolean = lowWins ? values[i] < values[idx] : values[i] > values[idx];
    if (better) {
      idx = i;
    }
  }
  return idx;
}

export function rankLabel(r: number): string {
  if (r === 1) {
    return '🥇';
  }
  if (r === 2) {
    return '🥈';
  }
  if (r === 3) {
    return '🥉';
  }
  return r.toString();
}
