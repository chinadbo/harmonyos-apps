import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';
import { Bean } from './Bean';
import { BrewSession, BrewSessionView } from './BrewSession';
import { BrewStep, BrewStepPlan } from './BrewStep';

export class Database {
  private static instance: Database = new Database();
  private store?: relationalStore.RdbStore;
  private context?: common.UIAbilityContext;

  private constructor() {
  }

  static getInstance(): Database {
    return Database.instance;
  }

  setContext(context: common.UIAbilityContext): void {
    this.context = context;
  }

  async getStore(): Promise<relationalStore.RdbStore> {
    if (this.store) {
      return this.store;
    }
    if (!this.context) {
      throw new Error('Database context is not initialized');
    }
    const store: relationalStore.RdbStore = await relationalStore.getRdbStore(this.context, {
      name: 'harmony_brew.db',
      securityLevel: relationalStore.SecurityLevel.S1
    });
    this.store = store;

    await store.executeSql(
      'CREATE TABLE IF NOT EXISTS beans (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'name TEXT NOT NULL, ' +
      'origin TEXT DEFAULT \'\', ' +
      'process TEXT DEFAULT \'\', ' +
      'roast_level TEXT DEFAULT \'\', ' +
      'flavor_tags TEXT DEFAULT \'[]\', ' +
      'roast_date TEXT DEFAULT \'\', ' +
      'open_date TEXT DEFAULT \'\', ' +
      'stock INTEGER DEFAULT 0, ' +
      'notes TEXT DEFAULT \'\', ' +
      'created_at INTEGER NOT NULL)'
    );

    await store.executeSql(
      'CREATE TABLE IF NOT EXISTS brew_sessions (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'bean_id INTEGER NOT NULL, ' +
      'method TEXT DEFAULT \'\', ' +
      'dose INTEGER DEFAULT 0, ' +
      'water INTEGER DEFAULT 0, ' +
      'temp INTEGER DEFAULT 0, ' +
      'grind TEXT DEFAULT \'\', ' +
      'ratio TEXT DEFAULT \'\', ' +
      'score_overall INTEGER DEFAULT 0, ' +
      'score_acid INTEGER DEFAULT 0, ' +
      'score_sweet INTEGER DEFAULT 0, ' +
      'score_bitter INTEGER DEFAULT 0, ' +
      'score_body INTEGER DEFAULT 0, ' +
      'score_aftertaste INTEGER DEFAULT 0, ' +
      'flavor_tags TEXT DEFAULT \'[]\', ' +
      'notes TEXT DEFAULT \'\', ' +
      'brew_date INTEGER NOT NULL)'
    );

    await store.executeSql(
      'CREATE TABLE IF NOT EXISTS brew_steps (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'session_id INTEGER NOT NULL, ' +
      'seq INTEGER DEFAULT 0, ' +
      'label TEXT DEFAULT \'\', ' +
      'duration_sec INTEGER DEFAULT 0, ' +
      'water_amount INTEGER DEFAULT 0)'
    );

    return store;
  }

  // ---------------- Bean CRUD ----------------

  async insertBean(bean: Bean): Promise<number> {
    const store: relationalStore.RdbStore = await this.getStore();
    const values: relationalStore.ValuesBucket = {
      name: bean.name,
      origin: bean.origin,
      process: bean.process,
      roast_level: bean.roastLevel,
      flavor_tags: bean.flavorTags,
      roast_date: bean.roastDate,
      open_date: bean.openDate,
      stock: bean.stock,
      notes: bean.notes,
      created_at: bean.createdAt > 0 ? bean.createdAt : Date.now()
    };
    return await store.insert('beans', values);
  }

  async updateBean(bean: Bean): Promise<void> {
    const store: relationalStore.RdbStore = await this.getStore();
    const values: relationalStore.ValuesBucket = {
      name: bean.name,
      origin: bean.origin,
      process: bean.process,
      roast_level: bean.roastLevel,
      flavor_tags: bean.flavorTags,
      roast_date: bean.roastDate,
      open_date: bean.openDate,
      stock: bean.stock,
      notes: bean.notes
    };
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('beans');
    predicates.equalTo('id', bean.id);
    await store.update(values, predicates);
  }

  async deleteBean(beanId: number): Promise<void> {
    const store: relationalStore.RdbStore = await this.getStore();

    const sessionPredicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('brew_sessions');
    sessionPredicates.equalTo('bean_id', beanId);
    const resultSet = await store.query(sessionPredicates, ['id']);
    const sessionIds: number[] = [];
    if (resultSet.goToFirstRow()) {
      do {
        sessionIds.push(resultSet.getLong(resultSet.getColumnIndex('id')));
      } while (resultSet.goToNextRow());
    }
    resultSet.close();

    if (sessionIds.length > 0) {
      const stepPredicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('brew_steps');
      stepPredicates.in('session_id', sessionIds);
      await store.delete(stepPredicates);
    }

    await store.delete(sessionPredicates);

    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('beans');
    predicates.equalTo('id', beanId);
    await store.delete(predicates);
  }

  async getBeanById(beanId: number): Promise<Bean | null> {
    const store: relationalStore.RdbStore = await this.getStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('beans');
    predicates.equalTo('id', beanId);
    const resultSet = await store.query(predicates,
      ['id', 'name', 'origin', 'process', 'roast_level', 'flavor_tags',
        'roast_date', 'open_date', 'stock', 'notes', 'created_at']);
    const list: Bean[] = this.readBeans(resultSet);
    resultSet.close();
    return list.length > 0 ? list[0] : null;
  }

  async getAllBeans(): Promise<Bean[]> {
    const store: relationalStore.RdbStore = await this.getStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('beans');
    predicates.orderByDesc('created_at');
    const resultSet = await store.query(predicates,
      ['id', 'name', 'origin', 'process', 'roast_level', 'flavor_tags',
        'roast_date', 'open_date', 'stock', 'notes', 'created_at']);
    const list: Bean[] = this.readBeans(resultSet);
    resultSet.close();
    return list;
  }

  private readBeans(resultSet: relationalStore.ResultSet): Bean[] {
    const list: Bean[] = [];
    if (resultSet.goToFirstRow()) {
      do {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          name: resultSet.getString(resultSet.getColumnIndex('name')),
          origin: resultSet.getString(resultSet.getColumnIndex('origin')),
          process: resultSet.getString(resultSet.getColumnIndex('process')),
          roastLevel: resultSet.getString(resultSet.getColumnIndex('roast_level')),
          flavorTags: resultSet.getString(resultSet.getColumnIndex('flavor_tags')),
          roastDate: resultSet.getString(resultSet.getColumnIndex('roast_date')),
          openDate: resultSet.getString(resultSet.getColumnIndex('open_date')),
          stock: resultSet.getLong(resultSet.getColumnIndex('stock')),
          notes: resultSet.getString(resultSet.getColumnIndex('notes')),
          createdAt: resultSet.getLong(resultSet.getColumnIndex('created_at'))
        });
      } while (resultSet.goToNextRow());
    }
    return list;
  }

  // ---------------- Session CRUD ----------------

  async insertSession(session: BrewSession): Promise<number> {
    const store: relationalStore.RdbStore = await this.getStore();
    const values: relationalStore.ValuesBucket = {
      bean_id: session.beanId,
      method: session.method,
      dose: session.dose,
      water: session.water,
      temp: session.temp,
      grind: session.grind,
      ratio: session.ratio,
      score_overall: session.scoreOverall,
      score_acid: session.scoreAcid,
      score_sweet: session.scoreSweet,
      score_bitter: session.scoreBitter,
      score_body: session.scoreBody,
      score_aftertaste: session.scoreAftertaste,
      flavor_tags: session.flavorTags,
      notes: session.notes,
      brew_date: session.brewDate > 0 ? session.brewDate : Date.now()
    };
    return await store.insert('brew_sessions', values);
  }

  async deleteSession(sessionId: number): Promise<void> {
    const store: relationalStore.RdbStore = await this.getStore();
    const stepPredicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('brew_steps');
    stepPredicates.equalTo('session_id', sessionId);
    await store.delete(stepPredicates);

    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('brew_sessions');
    predicates.equalTo('id', sessionId);
    await store.delete(predicates);
  }

  async getSessionById(sessionId: number): Promise<BrewSession | null> {
    const store: relationalStore.RdbStore = await this.getStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('brew_sessions');
    predicates.equalTo('id', sessionId);
    const resultSet = await store.query(predicates, this.sessionColumns());
    const list: BrewSession[] = this.readSessions(resultSet);
    resultSet.close();
    return list.length > 0 ? list[0] : null;
  }

  async getAllSessions(): Promise<BrewSession[]> {
    const store: relationalStore.RdbStore = await this.getStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('brew_sessions');
    predicates.orderByDesc('brew_date');
    const resultSet = await store.query(predicates, this.sessionColumns());
    const list: BrewSession[] = this.readSessions(resultSet);
    resultSet.close();
    return list;
  }

  async getSessionViews(): Promise<BrewSessionView[]> {
    const store: relationalStore.RdbStore = await this.getStore();
    const sql: string = 'SELECT s.*, b.name AS bean_name FROM brew_sessions s ' +
      'LEFT JOIN beans b ON b.id = s.bean_id ORDER BY s.brew_date DESC';
    const resultSet = await store.querySql(sql);
    const list: BrewSessionView[] = [];
    if (resultSet.goToFirstRow()) {
      do {
        const base: BrewSession = this.readSessionRow(resultSet);
        let beanName: string = resultSet.getString(resultSet.getColumnIndex('bean_name'));
        if (!beanName) {
          beanName = '已删除的豆子';
        }
        list.push({
          id: base.id,
          beanId: base.beanId,
          method: base.method,
          dose: base.dose,
          water: base.water,
          temp: base.temp,
          grind: base.grind,
          ratio: base.ratio,
          scoreOverall: base.scoreOverall,
          scoreAcid: base.scoreAcid,
          scoreSweet: base.scoreSweet,
          scoreBitter: base.scoreBitter,
          scoreBody: base.scoreBody,
          scoreAftertaste: base.scoreAftertaste,
          flavorTags: base.flavorTags,
          notes: base.notes,
          brewDate: base.brewDate,
          beanName: beanName
        });
      } while (resultSet.goToNextRow());
    }
    resultSet.close();
    return list;
  }

  private sessionColumns(): string[] {
    return ['id', 'bean_id', 'method', 'dose', 'water', 'temp', 'grind', 'ratio',
      'score_overall', 'score_acid', 'score_sweet', 'score_bitter', 'score_body',
      'score_aftertaste', 'flavor_tags', 'notes', 'brew_date'];
  }

  private readSessions(resultSet: relationalStore.ResultSet): BrewSession[] {
    const list: BrewSession[] = [];
    if (resultSet.goToFirstRow()) {
      do {
        list.push(this.readSessionRow(resultSet));
      } while (resultSet.goToNextRow());
    }
    return list;
  }

  private readSessionRow(resultSet: relationalStore.ResultSet): BrewSession {
    return {
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      beanId: resultSet.getLong(resultSet.getColumnIndex('bean_id')),
      method: resultSet.getString(resultSet.getColumnIndex('method')),
      dose: resultSet.getLong(resultSet.getColumnIndex('dose')),
      water: resultSet.getLong(resultSet.getColumnIndex('water')),
      temp: resultSet.getLong(resultSet.getColumnIndex('temp')),
      grind: resultSet.getString(resultSet.getColumnIndex('grind')),
      ratio: resultSet.getString(resultSet.getColumnIndex('ratio')),
      scoreOverall: resultSet.getLong(resultSet.getColumnIndex('score_overall')),
      scoreAcid: resultSet.getLong(resultSet.getColumnIndex('score_acid')),
      scoreSweet: resultSet.getLong(resultSet.getColumnIndex('score_sweet')),
      scoreBitter: resultSet.getLong(resultSet.getColumnIndex('score_bitter')),
      scoreBody: resultSet.getLong(resultSet.getColumnIndex('score_body')),
      scoreAftertaste: resultSet.getLong(resultSet.getColumnIndex('score_aftertaste')),
      flavorTags: resultSet.getString(resultSet.getColumnIndex('flavor_tags')),
      notes: resultSet.getString(resultSet.getColumnIndex('notes')),
      brewDate: resultSet.getLong(resultSet.getColumnIndex('brew_date'))
    };
  }

  // ---------------- Step CRUD ----------------

  async insertSteps(sessionId: number, plans: BrewStepPlan[]): Promise<void> {
    const store: relationalStore.RdbStore = await this.getStore();
    for (let i = 0; i < plans.length; i++) {
      const plan: BrewStepPlan = plans[i];
      const values: relationalStore.ValuesBucket = {
        session_id: sessionId,
        seq: i + 1,
        label: plan.label,
        duration_sec: plan.durationSec,
        water_amount: plan.waterAmount
      };
      await store.insert('brew_steps', values);
    }
  }

  async getStepsBySession(sessionId: number): Promise<BrewStep[]> {
    const store: relationalStore.RdbStore = await this.getStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('brew_steps');
    predicates.equalTo('session_id', sessionId);
    predicates.orderByAsc('seq');
    const resultSet = await store.query(predicates,
      ['id', 'session_id', 'seq', 'label', 'duration_sec', 'water_amount']);
    const list: BrewStep[] = [];
    if (resultSet.goToFirstRow()) {
      do {
        list.push({
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          sessionId: resultSet.getLong(resultSet.getColumnIndex('session_id')),
          seq: resultSet.getLong(resultSet.getColumnIndex('seq')),
          label: resultSet.getString(resultSet.getColumnIndex('label')),
          durationSec: resultSet.getLong(resultSet.getColumnIndex('duration_sec')),
          waterAmount: resultSet.getLong(resultSet.getColumnIndex('water_amount'))
        });
      } while (resultSet.goToNextRow());
    }
    resultSet.close();
    return list;
  }

  // ---------------- Aggregates ----------------

  async getBeanCount(): Promise<number> {
    return await this.countOf('beans');
  }

  async getSessionCount(): Promise<number> {
    return await this.countOf('brew_sessions');
  }

  private async countOf(table: string): Promise<number> {
    const store: relationalStore.RdbStore = await this.getStore();
    const resultSet = await store.querySql('SELECT COUNT(1) AS c FROM ' + table);
    let count: number = 0;
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(resultSet.getColumnIndex('c'));
    }
    resultSet.close();
    return count;
  }
}
