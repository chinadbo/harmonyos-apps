import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';

const SCHEMA_PERSON: string = `
CREATE TABLE IF NOT EXISTS person (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  gender INTEGER NOT NULL DEFAULT 1,
  generation INTEGER NOT NULL DEFAULT 1,
  title TEXT DEFAULT '',
  birth TEXT DEFAULT '',
  death TEXT DEFAULT '',
  hometown TEXT DEFAULT '',
  photo TEXT DEFAULT '',
  note TEXT DEFAULT '',
  father_id INTEGER NOT NULL DEFAULT 0,
  mother_id INTEGER NOT NULL DEFAULT 0,
  spouse_id INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
)`;

const SCHEMA_EVENT: string = `
CREATE TABLE IF NOT EXISTS family_event (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  person_id INTEGER NOT NULL DEFAULT 0,
  title TEXT NOT NULL,
  type TEXT NOT NULL,
  date_str TEXT NOT NULL,
  year INTEGER NOT NULL DEFAULT 0,
  note TEXT DEFAULT '',
  created_at INTEGER NOT NULL
)`;

/**
 * cond 格式约定为 "<table> WHERE <field> = ?"，例如 "person WHERE id = ?"。
 * 这样可以保持 update/delete 签名简洁，同时通过 RdbPredicates 走参数化查询并拿到影响行数。
 */
function parseCond(cond: string, args: Array<relationalStore.ValueType>): relationalStore.RdbPredicates | null {
  const parts: string[] = cond.split(' WHERE ');
  if (parts.length !== 2) {
    return null;
  }
  const table: string = parts[0].trim();
  const expr: string = parts[1].trim();
  const eqParts: string[] = expr.split('=');
  if (eqParts.length !== 2 || eqParts[1].trim() !== '?' || args.length !== 1) {
    return null;
  }
  const field: string = eqParts[0].trim();
  const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates(table);
  predicates.equalTo(field, args[0]);
  return predicates;
}

export class DbUtil {
  private static instance: DbUtil = new DbUtil();
  private store: relationalStore.RdbStore | null = null;
  private inited: boolean = false;

  static getInstance(): DbUtil {
    return DbUtil.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.inited) {
      return;
    }
    try {
      const config: relationalStore.StoreConfig = {
        name: 'clan.db',
        securityLevel: relationalStore.SecurityLevel.S1
      };
      this.store = await relationalStore.getRdbStore(context, config);
      await this.store.executeSql(SCHEMA_PERSON);
      await this.store.executeSql(SCHEMA_EVENT);
      await this.store.executeSql('CREATE INDEX IF NOT EXISTS idx_person_gen ON person(generation)');
      await this.store.executeSql('CREATE INDEX IF NOT EXISTS idx_person_father ON person(father_id)');
      await this.store.executeSql('CREATE INDEX IF NOT EXISTS idx_event_year ON family_event(year)');
      this.inited = true;
    } catch (e) {
      console.error(`DbUtil init failed: ${JSON.stringify(e)}`);
      throw new Error(`DbUtil init failed: ${JSON.stringify(e)}`);
    }
  }

  getStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('DbUtil store not initialized');
    }
    return this.store;
  }

  async exec(sql: string): Promise<void> {
    try {
      await this.getStore().executeSql(sql);
    } catch (e) {
      console.error(`DbUtil exec failed: ${sql} error=${JSON.stringify(e)}`);
      throw new Error(`DbUtil exec failed: ${JSON.stringify(e)}`);
    }
  }

  async insert(table: string, values: relationalStore.ValuesBucket): Promise<number> {
    try {
      const rowId: number = await this.getStore().insert(table, values);
      return rowId;
    } catch (e) {
      console.error(`DbUtil insert failed table=${table} error=${JSON.stringify(e)}`);
      return -1;
    }
  }

  async query(sql: string, args: Array<relationalStore.ValueType>): Promise<relationalStore.ResultSet> {
    try {
      const rs: relationalStore.ResultSet = await this.getStore().querySql(sql, args);
      return rs;
    } catch (e) {
      console.error(`DbUtil query failed: ${sql} error=${JSON.stringify(e)}`);
      throw new Error(`DbUtil query failed: ${JSON.stringify(e)}`);
    }
  }

  async update(vals: relationalStore.ValuesBucket, cond: string, args: Array<relationalStore.ValueType>): Promise<number> {
    try {
      const predicates: relationalStore.RdbPredicates | null = parseCond(cond, args);
      if (predicates === null) {
        console.error(`DbUtil update invalid cond=${cond}`);
        return 0;
      }
      const rows: number = await this.getStore().update(vals, predicates);
      return rows;
    } catch (e) {
      console.error(`DbUtil update failed cond=${cond} error=${JSON.stringify(e)}`);
      return 0;
    }
  }

  async delete(cond: string, args: Array<relationalStore.ValueType>): Promise<number> {
    try {
      const predicates: relationalStore.RdbPredicates | null = parseCond(cond, args);
      if (predicates === null) {
        console.error(`DbUtil delete invalid cond=${cond}`);
        return 0;
      }
      const rows: number = await this.getStore().delete(predicates);
      return rows;
    } catch (e) {
      console.error(`DbUtil delete failed cond=${cond} error=${JSON.stringify(e)}`);
      return 0;
    }
  }
}
