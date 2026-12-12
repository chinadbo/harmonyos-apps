export interface TaskTemplateItem {
  title: string;
  stage: number;
  note: string;
}

export const TASK_TEMPLATES: TaskTemplateItem[] = [
  // stage 0: D-180
  { title: '确定婚期与预算', stage: 0, note: '与双方家庭商定婚期，确定婚礼总预算区间' },
  { title: '拟定宾客名单初稿', stage: 0, note: '按双方亲友、同事、同学分类整理初步名单' },
  { title: '确定婚礼风格与主题', stage: 0, note: '收集灵感图，确定婚礼整体风格与主色调' },
  { title: '预约婚宴场地', stage: 0, note: '实地考察场地，确认档期、桌数与押金' },
  { title: '挑选婚纱摄影机构', stage: 0, note: '对比样片与套餐，预约拍摄档期' },
  { title: '商定双方家庭分工', stage: 0, note: '明确双方家庭在筹备中的分工与出资安排' },
  { title: '确定婚礼规模与桌数', stage: 0, note: '根据名单初稿估算桌数，预留备桌' },
  { title: '预约婚礼策划师', stage: 0, note: '沟通需求与预算，确认策划服务范围' },
  { title: '建立婚礼筹备档案', stage: 0, note: '汇总合同、票据与重要联系方式' },

  // stage 1: D-90
  { title: '确定婚纱礼服', stage: 1, note: '试穿并确定主纱、敬酒服与新郎西装' },
  { title: '预约试妆与造型', stage: 1, note: '与化妆师沟通妆面风格，确认试妆时间' },
  { title: '确定摄影师摄像师', stage: 1, note: '确认拍摄团队、机位数量与交付内容' },
  { title: '确定婚礼流程', stage: 1, note: '与司仪策划仪式环节与时间节点' },
  { title: '采购喜糖喜帖', stage: 1, note: '确定数量与样式，安排制作周期' },
  { title: '挑选婚戒', stage: 1, note: '确认款式、尺寸与刻字需求' },
  { title: '预约司仪主持', stage: 1, note: '试听主持风格，确认档期与合同' },
  { title: '确定伴郎伴娘人选', stage: 1, note: '确认人选、服装尺寸与当天职责' },

  // stage 2: D-30
  { title: '发出喜帖与电子请柬', stage: 2, note: '纸质喜帖与电子请柬同步发出' },
  { title: '确认宾客 RSVP', stage: 2, note: '逐一确认出席情况与同行人数' },
  { title: '敲定婚宴菜单', stage: 2, note: '试菜后确定菜单、酒水与忌口安排' },
  { title: '安排伴郎伴娘分工', stage: 2, note: '明确迎宾、保管物品、配合仪式等职责' },
  { title: '准备婚礼当天物品清单', stage: 2, note: '列出戒指、证件、红包、应急用品等' },
  { title: '确认婚车与接亲路线', stage: 2, note: '确认车辆数量、司机与接亲时间路线' },
  { title: '预订蜜月行程', stage: 2, note: '确定目的地、机票酒店与行程安排' },
  { title: '整理婚礼当天流程表', stage: 2, note: '按时间轴整理各环节负责人' },

  // stage 3: D-7
  { title: '确认供应商到岗时间', stage: 3, note: '与摄影、化妆、婚庆逐一确认到场时间' },
  { title: '彩排走位', stage: 3, note: '熟悉入场、交换戒指、敬酒等走位' },
  { title: '准备红包与礼金簿', stage: 3, note: '准备改口红包、伴郎伴娘红包与礼金簿' },
  { title: '确认交通与住宿', stage: 3, note: '为外地亲友确认接送与酒店房间' },
  { title: '整理应急包', stage: 3, note: '备好针线包、创可贴、备用丝袜与药品' },
  { title: '确认宾客座位安排', stage: 3, note: '根据最终名单核对桌位与人数' },
  { title: '试穿婚纱礼服', stage: 3, note: '最终试穿并确认修改是否合身' },
  { title: '确认婚礼当天分工表', stage: 3, note: '把流程表与联系人发到筹备群' },

  // stage 4: D-Day
  { title: '早起化妆', stage: 4, note: '按预约时间开始新娘妆发与准备' },
  { title: '仪式物资交接', stage: 4, note: '把戒指、红包、誓言卡交给指定保管人' },
  { title: '签到台布置', stage: 4, note: '摆放签到本、礼金簿、座位图与喜糖' },
  { title: '仪式执行', stage: 4, note: '按流程完成入场、宣誓、交换戒指等环节' },
  { title: '敬酒环节', stage: 4, note: '按桌次顺序敬酒，注意时间与节奏' },
  { title: '送客与结算', stage: 4, note: '安排送客，与供应商核对尾款结算' },
  { title: '拍摄合影', stage: 4, note: '安排双方家庭、亲友与团队合影' },
  { title: '保管礼金与贵重物品', stage: 4, note: '礼金、首饰与证件交由专人保管' },
  { title: '婚礼后感谢与回访', stage: 4, note: '向亲友与工作人员表达感谢并整理照片' }
];
