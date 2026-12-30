import relationalStore from "@ohos.data.relationalStore";
import { BusinessError } from "@ohos.base";
import { TimelineEvent } from "../model/TimelineEvent";
import { DbUtil } from "./DbUtil";
import { DateUtil } from "../util/DateUtil";

export class TimelineDao {
  static async byCase(caseId: number): Promise<TimelineEvent[]> {
    const list: TimelineEvent[] = [];
    const rs = await DbUtil.getInstance().query(
      "SELECT * FROM timeline WHERE case_id = ? ORDER BY event_date DESC, id DESC", [caseId]);
    try {
      while (rs.goToNextRow()) {
        list.push(TimelineDao.mapRow(rs));
      }
    } finally {
      rs.close();
    }
    return list;
  }

  static async insert(t: TimelineEvent): Promise<number> {
    return await DbUtil.getInstance().insert("timeline", TimelineDao.toValues(t));
  }

  static async remove(id: number): Promise<void> {
    try {
      await DbUtil.getInstance().remove("timeline", "id", [id]);
    } catch (err) {
      const e = err as BusinessError;
      console.error(`TimelineDao.remove failed: code=${e.code}, message=${e.message}`);
    }
  }

  private static toValues(t: TimelineEvent): relationalStore.ValuesBucket {
    const createdAt = t.createdAt > 0 ? t.createdAt : DateUtil.nowTs();
    const values: relationalStore.ValuesBucket = {
      "case_id": t.caseId,
      "event_date": t.eventDate,
      "title": t.title,
      "detail": t.detail,
      "created_at": createdAt
    };
    return values;
  }

  private static mapRow(rs: relationalStore.ResultSet): TimelineEvent {
    const t = new TimelineEvent();
    t.id = rs.getLong(rs.getColumnIndex("id"));
    t.caseId = rs.getLong(rs.getColumnIndex("case_id"));
    t.eventDate = rs.getString(rs.getColumnIndex("event_date"));
    t.title = rs.getString(rs.getColumnIndex("title"));
    t.detail = rs.getString(rs.getColumnIndex("detail"));
    t.createdAt = rs.getLong(rs.getColumnIndex("created_at"));
    return t;
  }
}
