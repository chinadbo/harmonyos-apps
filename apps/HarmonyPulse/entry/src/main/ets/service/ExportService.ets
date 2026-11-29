import pasteboard from '@ohos.pasteboard';
import { BpService } from './BpService';
import { SugarService } from './SugarService';
import { WeightService } from './WeightService';
import { BpGrader, GradeResult } from './BpGrader';
import { BpRecord } from '../model/BpRecord';
import { SugarRecord, sugarPhaseLabel } from '../model/SugarRecord';
import { WeightRecord, kgToDisplay, weightUnitLabel } from '../model/WeightRecord';
import { DateUtil } from '../common/DateUtil';

const RECENT_LIMIT: number = 20;

/** Builds a plain-text visit summary and copies it to the system clipboard. */
export class ExportService {
  static async copySummary(weightUnit: string): Promise<boolean> {
    try {
      const text: string = await ExportService.buildSummary(weightUnit);
      if (text.length === 0) {
        return false;
      }
      const data: pasteboard.PasteData =
        pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text);
      const board: pasteboard.SystemPasteboard = pasteboard.getSystemPasteboard();
      await board.setData(data);
      return true;
    } catch (err) {
      const e = err as Error;
      console.error(`[ExportService] copySummary failed: ${e.message}`);
      return false;
    }
  }

  static async buildSummary(weightUnit: string): Promise<string> {
    try {
      const bps: BpRecord[] = await BpService.list(RECENT_LIMIT);
      const sugars: SugarRecord[] = await SugarService.list(RECENT_LIMIT);
      const weights: WeightRecord[] = await WeightService.list(RECENT_LIMIT);
      const lines: string[] = [];
      lines.push('HarmonyPulse 健康记录汇总');
      lines.push(`导出时间：${DateUtil.formatDateTime(Date.now())}`);
      lines.push('========================');

      lines.push('【血压】');
      if (bps.length === 0) {
        lines.push('暂无记录');
      } else {
        for (let i = 0; i < bps.length; i++) {
          const r: BpRecord = bps[i];
          const grade: GradeResult = BpGrader.grade(r.systolic, r.diastolic);
          const hr: string = r.heartRate > 0 ? `  心率 ${r.heartRate} 次/分` : '';
          lines.push(
            `${DateUtil.formatDateTime(r.measureTime)}  ${r.systolic}/${r.diastolic} mmHg${hr}  ${grade.label}`
          );
        }
      }
      lines.push('');

      lines.push('【血糖】');
      if (sugars.length === 0) {
        lines.push('暂无记录');
      } else {
        for (let i = 0; i < sugars.length; i++) {
          const r: SugarRecord = sugars[i];
          lines.push(
            `${DateUtil.formatDateTime(r.measureTime)}  ${r.value} mmol/L  ${sugarPhaseLabel(r.phase)}`
          );
        }
      }
      lines.push('');

      const unitLabel: string = weightUnitLabel(weightUnit);
      lines.push(`【体重 (${unitLabel})】`);
      if (weights.length === 0) {
        lines.push('暂无记录');
      } else {
        for (let i = 0; i < weights.length; i++) {
          const r: WeightRecord = weights[i];
          lines.push(
            `${DateUtil.formatDateTime(r.measureTime)}  ${kgToDisplay(r.value, weightUnit)} ${unitLabel}`
          );
        }
      }
      lines.push('');
      lines.push('数据仅供就医参考，不作为诊断依据。');
      return lines.join('\n');
    } catch (err) {
      const e = err as Error;
      console.error(`[ExportService] buildSummary failed: ${e.message}`);
      return '';
    }
  }
}
