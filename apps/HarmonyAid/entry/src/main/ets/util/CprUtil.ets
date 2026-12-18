export function beatInterval(bpm: number): number {
  return 60000 / bpm;
}

export function breathsDone(pressCount: number): number {
  return Math.floor(pressCount / 30);
}

export function cycleOf(pressCount: number): number {
  return Math.floor(pressCount / 30);
}

export function depthHint(target: number): string {
  if (target === 1) {
    return '按压深度约 5cm（胸廓 1/3）';
  }
  if (target === 2) {
    return '按压深度约 4cm（胸廓 1/3）';
  }
  return '按压深度 5-6cm';
}

export function bpmAdvise(bpm: number): string {
  if (bpm < 100) {
    return '偏慢';
  }
  if (bpm > 120) {
    return '偏快';
  }
  return '标准';
}
