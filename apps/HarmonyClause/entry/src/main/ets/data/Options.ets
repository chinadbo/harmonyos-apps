export const CASE_TYPES: string[] = ["离职补偿", "欠薪", "加班费", "工伤", "其他"];
export const CASE_STATUSES: string[] = ["整理中", "已申请", "开庭中", "已裁决", "已结案"];
export const LEAVE_TYPES: string[] = ["协商一致（用人单位提出）", "员工主动辞职", "合同到期不续签", "用人单位单方解除（合法）", "违法解除", "经济性裁员"];
export const CLAIM_CATEGORIES: string[] = ["经济补偿", "代通知金", "加班费", "未休年假", "欠薪", "工伤赔偿", "其他"];
export const EVIDENCE_CATEGORIES: string[] = ["身份", "劳动关系", "工资", "考勤", "加班", "解除", "沟通"];
export const OBTAINED_TEXT: string[] = ["未取得", "已取得"];

export function caseTypeIcon(t: string): string {
  if (t === "离职补偿") {
    return "📤";
  }
  if (t === "欠薪") {
    return "💰";
  }
  if (t === "加班费") {
    return "🌙";
  }
  if (t === "工伤") {
    return "🩹";
  }
  return "📁";
}

export function statusColor(s: string): string {
  if (s === "整理中") {
    return "#7A8A99";
  }
  if (s === "已申请") {
    return "#17A2B8";
  }
  if (s === "开庭中") {
    return "#D98C1F";
  }
  if (s === "已裁决") {
    return "#0E5C8A";
  }
  if (s === "已结案") {
    return "#2E9E6B";
  }
  return "#7A8A99";
}

export function leaveCoefficient(t: string): number {
  if (t === "员工主动辞职") {
    return 0;
  }
  if (t === "违法解除") {
    return 2;
  }
  return 1;
}

export function needsNoticePay(t: string): boolean {
  return t === "用人单位单方解除（合法）";
}
