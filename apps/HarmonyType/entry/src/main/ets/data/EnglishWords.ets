export const ENGLISH_WORDS: string[][] = [
  [
    'cat', 'dog', 'sun', 'run', 'sit', 'top', 'map', 'red', 'box', 'cup',
    'pen', 'bed', 'hat', 'bus', 'leg', 'net', 'wet', 'big', 'yes', 'you',
    'key', 'arm', 'bag', 'cap', 'day', 'ear', 'fan', 'gas', 'hot', 'ice',
    'job', 'kid', 'lip', 'man', 'oak', 'pot', 'rat', 'sea', 'tea', 'van',
    'way', 'zip', 'egg', 'fox', 'gum'
  ],
  [
    'water', 'happy', 'apple', 'house', 'green', 'music', 'light', 'night', 'bread', 'chair',
    'table', 'sound', 'smile', 'cloud', 'river', 'stone', 'plant', 'ocean', 'quick', 'brave',
    'candy', 'dance', 'eagle', 'flame', 'giant', 'honey', 'island', 'jolly', 'knife', 'lemon',
    'magic', 'novel', 'olive', 'panda', 'queen', 'robot', 'sugar', 'tiger', 'uncle', 'vivid',
    'wheat', 'youth', 'zebra', 'angel', 'beach'
  ],
  [
    'school', 'garden', 'window', 'family', 'friend', 'travel', 'planet', 'winter', 'summer', 'silent',
    'market', 'forest', 'bridge', 'castle', 'dragon', 'engine', 'future', 'gather', 'health', 'jungle',
    'kitten', 'legend', 'mellow', 'nature', 'object', 'people', 'quest', 'rabbit', 'safety', 'target',
    'unique', 'valley', 'wonder', 'yellow', 'zephyr', 'balance', 'captain', 'diamond', 'elephant', 'festival',
    'gravity', 'harmony', 'improve', 'journey', 'lantern'
  ],
  [
    'keyboard', 'exercise', 'accuracy', 'progress', 'language', 'practice', 'rhythm', 'machine', 'necessary', 'adventure',
    'beautiful', 'challenge', 'direction', 'education', 'important', 'knowledge', 'mountain', 'narrative', 'operation', 'paragraph',
    'quality', 'remember', 'sentence', 'together', 'universe', 'valuable', 'workshop', 'yourself', 'absolute', 'benefit',
    'creative', 'distance', 'economic', 'familiar', 'generate', 'hospital', 'identity', 'kitchen', 'library', 'material',
    'northern', 'observe', 'personal', 'question', 'southern'
  ],
  [
    'extraordinary', 'responsibility', 'communication', 'environment', 'understanding', 'technology', 'professional', 'opportunity', 'significant', 'achievement',
    'international', 'organization', 'imagination', 'independence', 'performance', 'concentration', 'determination', 'appreciation', 'architecture', 'circumstance',
    'development', 'improvement', 'information', 'instruction', 'maintenance', 'perspective', 'preparation', 'production', 'relationship', 'reputation',
    'satisfaction', 'temperature', 'traditional', 'transition', 'university', 'vocabulary', 'yesterday', 'accomplishment', 'consideration', 'demonstration',
    'encouragement', 'enthusiastic', 'establishment', 'experimental', 'fundamental'
  ]
];

export const LEVEL_TITLES: string[] = [
  '入门 · 短词',
  '基础 · 常用词',
  '进阶 · 中长词',
  '高级 · 长词',
  '大师 · 超长词'
];

export const FAMOUS_PARAGRAPHS: string[] = [
  'It is a truth universally acknowledged that a single man in possession of a good fortune must be in want of a wife.',
  'All happy families are alike; each unhappy family is unhappy in its own way.',
  'It was the best of times, it was the worst of times, it was the age of wisdom, it was the age of foolishness.',
  'To be, or not to be, that is the question.',
  'The only thing we have to fear is fear itself.',
  'Summer afternoon, summer afternoon; to me those have always been the two most beautiful words in the English language.'
];

function clampLevel(level: number): number {
  if (level < 1) {
    return 1;
  }
  if (level > 5) {
    return 5;
  }
  return level;
}

function randomOf(arr: string[]): string {
  const index: number = Math.floor(Math.random() * arr.length);
  return arr[index];
}

export function buildEnglishText(level: number, wordCount: number): string {
  const safeLevel: number = clampLevel(level);
  if (safeLevel === 5 && Math.random() < 0.4) {
    return randomOf(FAMOUS_PARAGRAPHS);
  }
  const pool: string[] = ENGLISH_WORDS[safeLevel - 1];
  const words: string[] = [];
  for (let i = 0; i < wordCount; i++) {
    words.push(randomOf(pool));
  }
  return words.join(' ');
}

export function levelTitle(level: number): string {
  return LEVEL_TITLES[clampLevel(level) - 1];
}
