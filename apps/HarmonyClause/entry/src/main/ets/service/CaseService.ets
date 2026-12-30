import { CaseItem } from "../model/Case";
import { Evidence } from "../model/Evidence";
import { CalcRecord } from "../model/CalcRecord";
import { CaseDao } from "../db/CaseDao";
import { EvidenceDao } from "../db/EvidenceDao";
import { CalcDao } from "../db/CalcDao";
import { DateUtil } from "../util/DateUtil";
import { EVIDENCE_TPL } from "../data/EvidenceTpl";

export class CaseService {
  static async saveCase(c: CaseItem): Promise<number> {
    if (c.title.trim().length === 0) {
      return 0;
    }
    let id = 0;
    if (c.id > 0) {
      await CaseDao.update(c);
      id = c.id;
    } else {
      id = await CaseDao.insert(c);
    }
    await CaseService.refresh();
    return id;
  }

  static async removeCase(id: number): Promise<void> {
    await CaseDao.remove(id);
    await CaseService.refresh();
  }

  static async refresh(): Promise<void> {
    AppStorage.setOrCreate("clause_refresh", DateUtil.nowTs());
  }

  static async saveEvidenceToggle(e: Evidence): Promise<void> {
    await EvidenceDao.update(e);
    await CaseService.refresh();
  }

  static async addTemplateEvidence(caseId: number): Promise<number> {
    const existing = await EvidenceDao.byCase(caseId);
    let added = 0;
    for (const tpl of EVIDENCE_TPL) {
      let exists = false;
      for (const item of existing) {
        if (item.name === tpl.name) {
          exists = true;
          break;
        }
      }
      if (exists) {
        continue;
      }
      const e = new Evidence();
      e.caseId = caseId;
      e.name = tpl.name;
      e.category = tpl.category;
      e.obtained = 0;
      e.note = tpl.note;
      e.createdAt = DateUtil.nowTs();
      await EvidenceDao.insert(e);
      added++;
    }
    await CaseService.refresh();
    return added;
  }

  static async addCalcRecord(kind: string, summary: string, inputJson: string,
    outputJson: string): Promise<void> {
    const r = new CalcRecord();
    r.kind = kind;
    r.summary = summary;
    r.inputJson = inputJson;
    r.outputJson = outputJson;
    r.createdAt = DateUtil.nowTs();
    await CalcDao.insert(r);
    await CaseService.refresh();
  }
}
