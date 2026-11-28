export interface ChineseSentence {
  text: string;
  pinyin: string;
}

export interface ChineseText {
  text: string;
  pinyin: string[];
}

export const CHINESE_SENTENCES: ChineseSentence[] = [
  { text: '今天天气很好', pinyin: 'jīn tiān tiān qì hěn hǎo' },
  { text: '我们一起去公园', pinyin: 'wǒ men yī qǐ qù gōng yuán' },
  { text: '学习使人进步', pinyin: 'xué xí shǐ rén jìn bù' },
  { text: '每天坚持练习', pinyin: 'měi tiān jiān chí liàn xí' },
  { text: '熟能生巧', pinyin: 'shú néng shēng qiǎo' },
  { text: '你好世界', pinyin: 'nǐ hǎo shì jiè' },
  { text: '早上好朋友们', pinyin: 'zǎo shang hǎo péng you men' },
  { text: '谢谢你的帮助', pinyin: 'xiè xie nǐ de bāng zhù' },
  { text: '春天来了花开', pinyin: 'chūn tiān lái le huā kāi' },
  { text: '阳光洒满大地', pinyin: 'yáng guāng sǎ mǎn dà dì' },
  { text: '我喜欢读书', pinyin: 'wǒ xǐ huan dú shū' },
  { text: '时间就是生命', pinyin: 'shí jiān jiù shì shēng mìng' },
  { text: '努力改变自己', pinyin: 'nǔ lì gǎi biàn zì jǐ' },
  { text: '保持专注认真', pinyin: 'bǎo chí zhuān zhù rèn zhēn' },
  { text: '键盘敲击如飞', pinyin: 'jiàn pán qiāo jī rú fēi' },
  { text: '手指灵活移动', pinyin: 'shǒu zhǐ líng huó yí dòng' },
  { text: '快速准确地打字', pinyin: 'kuài sù zhǔn què de dǎ zì' },
  { text: '每天进步一点点', pinyin: 'měi tiān jìn bù yī diǎn dian' },
  { text: '练习带来收获', pinyin: 'liàn xí dài lái shōu huò' },
  { text: '心态决定状态', pinyin: 'xīn tài jué dìng zhuàng tài' },
  { text: '风雨之后见彩虹', pinyin: 'fēng yǔ zhī hòu jiàn cǎi hóng' },
  { text: '书山有路勤为径', pinyin: 'shū shān yǒu lù qín wéi jìng' },
  { text: '学海无涯苦作舟', pinyin: 'xué hǎi wú yá kǔ zuò zhōu' },
  { text: '一年之计在于春', pinyin: 'yī nián zhī jì zài yú chūn' },
  { text: '一日之计在于晨', pinyin: 'yī rì zhī jì zài yú chén' },
  { text: '早睡早起身体好', pinyin: 'zǎo shuì zǎo qǐ shēn tǐ hǎo' },
  { text: '饭后百步走一走', pinyin: 'fàn hòu bǎi bù zǒu yi zǒu' },
  { text: '身体健康最重要', pinyin: 'shēn tǐ jiàn kāng zuì zhòng yào' },
  { text: '朋友一生一起走', pinyin: 'péng you yī shēng yī qǐ zǒu' },
  { text: '有朋自远方来', pinyin: 'yǒu péng zì yuǎn fāng lái' },
  { text: '温故而知新', pinyin: 'wēn gù ér zhī xīn' },
  { text: '三人行必有我师', pinyin: 'sān rén xíng bì yǒu wǒ shī' },
  { text: '千里之行始于足下', pinyin: 'qiān lǐ zhī xíng shǐ yú zú xià' },
  { text: '不积跬步无以至千里', pinyin: 'bù jī kuǐ bù wú yǐ zhì qiān lǐ' },
  { text: '静以修身俭以养德', pinyin: 'jìng yǐ xiū shēn jiǎn yǐ yǎng dé' },
  { text: '江山如画风景美', pinyin: 'jiāng shān rú huà fēng jǐng měi' },
  { text: '海阔凭鱼跃', pinyin: 'hǎi kuò píng yú yuè' },
  { text: '天高任鸟飞', pinyin: 'tiān gāo rèn niǎo fēi' },
  { text: '海内存知己', pinyin: 'hǎi nèi cún zhī jǐ' },
  { text: '天涯若比邻', pinyin: 'tiān yá ruò bǐ lín' }
];

function randomSentence(): ChineseSentence {
  const index: number = Math.floor(Math.random() * CHINESE_SENTENCES.length);
  return CHINESE_SENTENCES[index];
}

function sentenceCountForDifficulty(difficulty: number): number {
  if (difficulty <= 2) {
    return 1;
  }
  if (difficulty <= 4) {
    return 2;
  }
  return 3;
}

export function buildChineseText(difficulty: number): ChineseText {
  const count: number = sentenceCountForDifficulty(difficulty);
  let text: string = '';
  let pinyin: string = '';
  let lastIndex: number = -1;
  for (let i = 0; i < count; i++) {
    let sentence: ChineseSentence = randomSentence();
    let guard: number = 0;
    while (CHINESE_SENTENCES.indexOf(sentence) === lastIndex && guard < 8) {
      sentence = randomSentence();
      guard++;
    }
    lastIndex = CHINESE_SENTENCES.indexOf(sentence);
    text += sentence.text;
    pinyin += (pinyin.length > 0 ? ' ' : '') + sentence.pinyin;
  }
  const pinyinTokens: string[] = pinyin.split(' ').filter((token: string) => token.length > 0);
  const result: ChineseText = {
    text: text,
    pinyin: pinyinTokens
  };
  return result;
}
