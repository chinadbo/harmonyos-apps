export enum JobStage {
  WISHLIST = 0,
  APPLIED = 1,
  WRITTEN = 2,
  FIRST = 3,
  SECOND = 4,
  FINAL = 5,
  OFFER = 6,
  CLOSED = 7
}

export enum Priority {
  LOW = 1,
  MID = 2,
  HIGH = 3
}

export enum InterviewMode {
  ONSITE = 0,
  VIDEO = 1,
  PHONE = 2
}

export enum OfferStatus {
  PENDING = 0,
  ACCEPTED = 1,
  REJECTED = 2
}

export enum InterviewRound {
  FIRST = 1,
  SECOND = 2,
  FINAL = 3,
  HR = 4
}

export const JOB_STAGE_LABELS: string[] = ['收藏', '已投递', '笔试', '初面', '复面', '终面', 'Offer', '已关闭'];

export const PRIORITY_LABELS: string[] = ['低', '中', '高'];

export const INTERVIEW_MODE_LABELS: string[] = ['现场', '视频', '电话'];

export const OFFER_STATUS_LABELS: string[] = ['待定', '已接受', '已拒绝'];

export const INTERVIEW_ROUND_LABELS: string[] = ['初面', '复面', '终面', 'HR面'];

export const JOB_SOURCES: string[] = ['内推', 'BOSS', '猎头', '官网', '其他'];

export const STAGE_COLORS: string[] = ['#9AA3AD', '#3B6FB6', '#6C8EE0', '#4E8FDC', '#2E9E6B', '#F5A623', '#E5484D', '#7A828C'];
