import relationalStore from "@ohos.data.relationalStore";
import { Project } from "../model/Project";
import { DbUtil } from "./DbUtil";
import { nowTs } from "../util/DateUtil";

const TABLE: string = "project";

export class ProjectDao {
  private static mapRow(rs: relationalStore.ResultSet): Project {
    const p: Project = new Project();
    p.id = rs.getLong(rs.getColumnIndex("id"));
    p.name = rs.getString(rs.getColumnIndex("name"));
    p.craftType = rs.getString(rs.getColumnIndex("craft_type"));
    p.status = rs.getString(rs.getColumnIndex("status"));
    p.needleSize = rs.getString(rs.getColumnIndex("needle_size"));
    p.gaugeStitches = rs.getDouble(rs.getColumnIndex("gauge_stitches"));
    p.gaugeRows = rs.getDouble(rs.getColumnIndex("gauge_rows"));
    p.castOn = rs.getLong(rs.getColumnIndex("cast_on"));
    p.targetRows = rs.getLong(rs.getColumnIndex("target_rows"));
    p.currentRows = rs.getLong(rs.getColumnIndex("current_rows"));
    p.sectionGoal = rs.getLong(rs.getColumnIndex("section_goal"));
    p.yarnId = rs.getLong(rs.getColumnIndex("yarn_id"));
    p.colorTheme = rs.getString(rs.getColumnIndex("color_theme"));
    p.notes = rs.getString(rs.getColumnIndex("notes"));
    p.startedAt = rs.getLong(rs.getColumnIndex("started_at"));
    p.finishedAt = rs.getLong(rs.getColumnIndex("finished_at"));
    p.createdAt = rs.getLong(rs.getColumnIndex("created_at"));
    return p;
  }

  private static async queryList(sql: string, args: Array<relationalStore.ValueType>): Promise<Project[]> {
    const result: Project[] = [];
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(sql, args);
      while (rs.goToNextRow()) {
        result.push(ProjectDao.mapRow(rs));
      }
    } catch (e) {
      const err = e as Error;
      console.error("[ProjectDao] queryList failed: " + err.message);
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
    return result;
  }

  private static async queryOne(sql: string, args: Array<relationalStore.ValueType>): Promise<Project | null> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(sql, args);
      if (rs.goToNextRow()) {
        return ProjectDao.mapRow(rs);
      }
      return null;
    } catch (e) {
      const err = e as Error;
      console.error("[ProjectDao] queryOne failed: " + err.message);
      return null;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  private static async queryCount(sql: string, args: Array<relationalStore.ValueType>): Promise<number> {
    let rs: relationalStore.ResultSet | null = null;
    try {
      rs = await DbUtil.getInstance().query(sql, args);
      if (rs.goToNextRow()) {
        return rs.getLong(rs.getColumnIndex("c"));
      }
      return 0;
    } catch (e) {
      const err = e as Error;
      console.error("[ProjectDao] queryCount failed: " + err.message);
      return 0;
    } finally {
      if (rs !== null) {
        rs.close();
      }
    }
  }

  static async queryAll(): Promise<Project[]> {
    return await ProjectDao.queryList(
      "SELECT * FROM project ORDER BY status ASC, created_at DESC", []);
  }

  static async queryById(id: number): Promise<Project | null> {
    return await ProjectDao.queryOne(
      "SELECT * FROM project WHERE id = ? LIMIT 1", [id]);
  }

  static async insert(p: Project): Promise<number> {
    const vb: relationalStore.ValuesBucket = {
      "name": p.name,
      "craft_type": p.craftType,
      "status": p.status,
      "needle_size": p.needleSize,
      "gauge_stitches": p.gaugeStitches,
      "gauge_rows": p.gaugeRows,
      "cast_on": p.castOn,
      "target_rows": p.targetRows,
      "current_rows": p.currentRows,
      "section_goal": p.sectionGoal,
      "yarn_id": p.yarnId,
      "color_theme": p.colorTheme,
      "notes": p.notes,
      "started_at": p.startedAt,
      "finished_at": p.finishedAt,
      "created_at": nowTs()
    };
    const rowId: number = await DbUtil.getInstance().insert(TABLE, vb);
    if (rowId > 0) {
      p.id = rowId;
    }
    return rowId;
  }

  static async update(p: Project): Promise<number> {
    const vb: relationalStore.ValuesBucket = {
      "name": p.name,
      "craft_type": p.craftType,
      "status": p.status,
      "needle_size": p.needleSize,
      "gauge_stitches": p.gaugeStitches,
      "gauge_rows": p.gaugeRows,
      "cast_on": p.castOn,
      "target_rows": p.targetRows,
      "current_rows": p.currentRows,
      "section_goal": p.sectionGoal,
      "yarn_id": p.yarnId,
      "color_theme": p.colorTheme,
      "notes": p.notes,
      "started_at": p.startedAt,
      "finished_at": p.finishedAt
    };
    return await DbUtil.getInstance().update(vb, TABLE, "id = ?", [p.id]);
  }

  static async remove(id: number): Promise<number> {
    const util: DbUtil = DbUtil.getInstance();
    await util.exec("DELETE FROM counter_log WHERE project_id = ?", [id]);
    await util.exec("DELETE FROM project WHERE id = ?", [id]);
    return 1;
  }

  static async countAll(): Promise<number> {
    return await ProjectDao.queryCount("SELECT COUNT(*) AS c FROM project", []);
  }

  static async countByStatus(status: string): Promise<number> {
    return await ProjectDao.queryCount(
      "SELECT COUNT(*) AS c FROM project WHERE status = ?", [status]);
  }

  static async search(kw: string): Promise<Project[]> {
    const pattern: string = "%" + kw + "%";
    return await ProjectDao.queryList(
      "SELECT * FROM project WHERE name LIKE ? OR notes LIKE ? ORDER BY created_at DESC",
      [pattern, pattern]);
  }

  static async byStatus(status: string): Promise<Project[]> {
    return await ProjectDao.queryList(
      "SELECT * FROM project WHERE status = ? ORDER BY created_at DESC", [status]);
  }

  static async recent(limit: number): Promise<Project[]> {
    return await ProjectDao.queryList(
      "SELECT * FROM project ORDER BY created_at DESC LIMIT ?", [limit]);
  }
}
