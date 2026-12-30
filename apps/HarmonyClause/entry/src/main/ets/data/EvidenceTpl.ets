export class EvidenceTpl {
  name: string = "";
  category: string = "";
  note: string = "";
}

export const EVIDENCE_TPL: EvidenceTpl[] = [
  { name: "身份证复印件", category: "身份", note: "正反面复印，核对有效期" } as EvidenceTpl,
  { name: "劳动合同", category: "劳动关系", note: "含续签、变更协议" } as EvidenceTpl,
  { name: "offer / 入职登记表", category: "劳动关系", note: "证明录用条件与入职时间" } as EvidenceTpl,
  { name: "工牌 / 门禁卡照片", category: "劳动关系", note: "需体现姓名与公司标识" } as EvidenceTpl,
  { name: "社保与公积金缴费记录", category: "劳动关系", note: "社保 App 或政务网下载" } as EvidenceTpl,
  { name: "工资流水 / 工资条", category: "工资", note: "近 12 个月，建议银行盖章" } as EvidenceTpl,
  { name: "个税 App 收入纳税明细", category: "工资", note: "个人所得税 App 查询导出" } as EvidenceTpl,
  { name: "考勤记录", category: "考勤", note: "打卡截图或考勤报表" } as EvidenceTpl,
  { name: "加班审批单 / 排班表", category: "加班", note: "证明加班由公司安排" } as EvidenceTpl,
  { name: "工作群聊天记录", category: "加班", note: "需含发送人身份与时间" } as EvidenceTpl,
  { name: "解除劳动合同通知书", category: "解除", note: "注意签收时间与理由" } as EvidenceTpl,
  { name: "离职交接单", category: "解除", note: "核对交接日期与签字" } as EvidenceTpl,
  { name: "协商录音 / 面谈记录", category: "沟通", note: "注明时间地点在场人" } as EvidenceTpl,
  { name: "公司规章制度 / 员工手册", category: "沟通", note: "核对是否经民主程序与公示" } as EvidenceTpl
];
