import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';
import { CatchRecord } from '../model/CatchRecord';
import { FishingSpot } from '../model/FishingSpot';
import { TripLog } from '../model/TripLog';

const CREATE_CATCH_RECORD: string = `CREATE TABLE IF NOT EXISTS catch_record (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  species TEXT DEFAULT '',
  length_cm REAL DEFAULT 0,
  weight_g REAL DEFAULT 0,
  count INTEGER DEFAULT 1,
  method TEXT DEFAULT '',
  spot_id INTEGER DEFAULT 0,
  date TEXT DEFAULT '',
  weather TEXT DEFAULT '',
  note TEXT DEFAULT ''
)`;

const CREATE_FISHING_SPOT: string = `CREATE TABLE IF NOT EXISTS fishing_spot (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT DEFAULT '',
  water_type TEXT DEFAULT '江河',
  location TEXT DEFAULT '',
  rating INTEGER DEFAULT 3
)`;

const CREATE_TRIP_LOG: string = `CREATE TABLE IF NOT EXISTS trip_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT DEFAULT '',
  spot_name TEXT DEFAULT '',
  weather TEXT DEFAULT '',
  mood TEXT DEFAULT '',
  fish_count INTEGER DEFAULT 0
)`;

export class MonthAgg {
  ym: string = '';
  count: number = 0;
  weightG: number = 0;
}

export class SpeciesAgg {
  species: string = '';
  count: number = 0;
  weightG: number = 0;
  maxWeightG: number = 0;
}

export class SpotAgg {
  spotId: number = 0;
  name: string = '';
  count: number = 0;
}

export class LabelAgg {
  label: string = '';
  count: number = 0;
}

export class DbHelper {
  private static readonly instance: DbHelper = new DbHelper();
  private store: relationalStore.RdbStore | null = null;
  private initPromise: Promise<void> | null = null;

  static getInstance(): DbHelper {
    return DbHelper.instance;
  }

  init(context: common.Context): Promise<void> {
    if (this.initPromise === null) {
      this.initPromise = this.doInit(context);
    }
    return this.initPromise;
  }

  private async doInit(context: common.Context): Promise<void> {
    const store = await relationalStore.getRdbStore(context, {
      name: 'harmonycatch.db',
      securityLevel: relationalStore.SecurityLevel.S1
    });
    await store.executeSql(CREATE_CATCH_RECORD);
    await store.executeSql(CREATE_FISHING_SPOT);
    await store.executeSql(CREATE_TRIP_LOG);
    this.store = store;
  }

  private db(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('DbHelper is not initialized. Call init(context) first.');
    }
    return this.store;
  }

  // ---------- catch_record ----------

  async insertCatch(record: CatchRecord): Promise<number> {
    const bucket: relationalStore.ValuesBucket = {
      'species': record.species,
      'length_cm': record.lengthCm,
      'weight_g': record.weightG,
      'count': record.count,
      'method': record.method,
      'spot_id': record.spotId,
      'date': record.date,
      'weather': record.weather,
      'note': record.note
    };
    return await this.db().insert('catch_record', bucket);
  }

  async updateCatch(record: CatchRecord): Promise<number> {
    const bucket: relationalStore.ValuesBucket = {
      'species': record.species,
      'length_cm': record.lengthCm,
      'weight_g': record.weightG,
      'count': record.count,
      'method': record.method,
      'spot_id': record.spotId,
      'date': record.date,
      'weather': record.weather,
      'note': record.note
    };
    const predicates = new relationalStore.RdbPredicates('catch_record');
    predicates.equalTo('id', record.id);
    return await this.db().update(bucket, predicates);
  }

  async queryCatches(): Promise<CatchRecord[]> {
    const predicates = new relationalStore.RdbPredicates('catch_record');
    predicates.orderByDesc('date');
    predicates.orderByDesc('id');
    const resultSet = await this.db().query(predicates);
    const list: CatchRecord[] = [];
    try {
      while (resultSet.goToNextRow()) {
        const record = new CatchRecord();
        record.id = resultSet.getLong(resultSet.getColumnIndex('id'));
        record.species = resultSet.getString(resultSet.getColumnIndex('species'));
        record.lengthCm = resultSet.getDouble(resultSet.getColumnIndex('length_cm'));
        record.weightG = resultSet.getDouble(resultSet.getColumnIndex('weight_g'));
        record.count = resultSet.getLong(resultSet.getColumnIndex('count'));
        record.method = resultSet.getString(resultSet.getColumnIndex('method'));
        record.spotId = resultSet.getLong(resultSet.getColumnIndex('spot_id'));
        record.date = resultSet.getString(resultSet.getColumnIndex('date'));
        record.weather = resultSet.getString(resultSet.getColumnIndex('weather'));
        record.note = resultSet.getString(resultSet.getColumnIndex('note'));
        list.push(record);
      }
    } finally {
      resultSet.close();
    }
    return list;
  }

  async queryCatchById(id: number): Promise<CatchRecord | null> {
    const predicates = new relationalStore.RdbPredicates('catch_record');
    predicates.equalTo('id', id);
    const resultSet = await this.db().query(predicates);
    let record: CatchRecord | null = null;
    try {
      if (resultSet.goToFirstRow()) {
        record = new CatchRecord();
        record.id = resultSet.getLong(resultSet.getColumnIndex('id'));
        record.species = resultSet.getString(resultSet.getColumnIndex('species'));
        record.lengthCm = resultSet.getDouble(resultSet.getColumnIndex('length_cm'));
        record.weightG = resultSet.getDouble(resultSet.getColumnIndex('weight_g'));
        record.count = resultSet.getLong(resultSet.getColumnIndex('count'));
        record.method = resultSet.getString(resultSet.getColumnIndex('method'));
        record.spotId = resultSet.getLong(resultSet.getColumnIndex('spot_id'));
        record.date = resultSet.getString(resultSet.getColumnIndex('date'));
        record.weather = resultSet.getString(resultSet.getColumnIndex('weather'));
        record.note = resultSet.getString(resultSet.getColumnIndex('note'));
      }
    } finally {
      resultSet.close();
    }
    return record;
  }

  async deleteCatch(id: number): Promise<number> {
    const predicates = new relationalStore.RdbPredicates('catch_record');
    predicates.equalTo('id', id);
    return await this.db().delete(predicates);
  }

  // ---------- fishing_spot ----------

  async insertSpot(spot: FishingSpot): Promise<number> {
    const bucket: relationalStore.ValuesBucket = {
      'name': spot.name,
      'water_type': spot.waterType,
      'location': spot.location,
      'rating': spot.rating
    };
    return await this.db().insert('fishing_spot', bucket);
  }

  async updateSpot(spot: FishingSpot): Promise<number> {
    const bucket: relationalStore.ValuesBucket = {
      'name': spot.name,
      'water_type': spot.waterType,
      'location': spot.location,
      'rating': spot.rating
    };
    const predicates = new relationalStore.RdbPredicates('fishing_spot');
    predicates.equalTo('id', spot.id);
    return await this.db().update(bucket, predicates);
  }

  async querySpots(): Promise<FishingSpot[]> {
    const predicates = new relationalStore.RdbPredicates('fishing_spot');
    predicates.orderByDesc('rating');
    predicates.orderByDesc('id');
    const resultSet = await this.db().query(predicates);
    const list: FishingSpot[] = [];
    try {
      while (resultSet.goToNextRow()) {
        const spot = new FishingSpot();
        spot.id = resultSet.getLong(resultSet.getColumnIndex('id'));
        spot.name = resultSet.getString(resultSet.getColumnIndex('name'));
        spot.waterType = resultSet.getString(resultSet.getColumnIndex('water_type'));
        spot.location = resultSet.getString(resultSet.getColumnIndex('location'));
        spot.rating = resultSet.getLong(resultSet.getColumnIndex('rating'));
        list.push(spot);
      }
    } finally {
      resultSet.close();
    }
    return list;
  }

  async deleteSpot(id: number): Promise<number> {
    const predicates = new relationalStore.RdbPredicates('fishing_spot');
    predicates.equalTo('id', id);
    return await this.db().delete(predicates);
  }

  // ---------- trip_log ----------

  async insertTrip(trip: TripLog): Promise<number> {
    const bucket: relationalStore.ValuesBucket = {
      'date': trip.date,
      'spot_name': trip.spotName,
      'weather': trip.weather,
      'mood': trip.mood,
      'fish_count': trip.fishCount
    };
    return await this.db().insert('trip_log', bucket);
  }

  async updateTrip(trip: TripLog): Promise<number> {
    const bucket: relationalStore.ValuesBucket = {
      'date': trip.date,
      'spot_name': trip.spotName,
      'weather': trip.weather,
      'mood': trip.mood,
      'fish_count': trip.fishCount
    };
    const predicates = new relationalStore.RdbPredicates('trip_log');
    predicates.equalTo('id', trip.id);
    return await this.db().update(bucket, predicates);
  }

  async queryTrips(): Promise<TripLog[]> {
    const predicates = new relationalStore.RdbPredicates('trip_log');
    predicates.orderByDesc('date');
    predicates.orderByDesc('id');
    const resultSet = await this.db().query(predicates);
    const list: TripLog[] = [];
    try {
      while (resultSet.goToNextRow()) {
        const trip = new TripLog();
        trip.id = resultSet.getLong(resultSet.getColumnIndex('id'));
        trip.date = resultSet.getString(resultSet.getColumnIndex('date'));
        trip.spotName = resultSet.getString(resultSet.getColumnIndex('spot_name'));
        trip.weather = resultSet.getString(resultSet.getColumnIndex('weather'));
        trip.mood = resultSet.getString(resultSet.getColumnIndex('mood'));
        trip.fishCount = resultSet.getLong(resultSet.getColumnIndex('fish_count'));
        list.push(trip);
      }
    } finally {
      resultSet.close();
    }
    return list;
  }

  async deleteTrip(id: number): Promise<number> {
    const predicates = new relationalStore.RdbPredicates('trip_log');
    predicates.equalTo('id', id);
    return await this.db().delete(predicates);
  }

  // ---------- aggregates ----------

  async queryMonthlySummary(): Promise<MonthAgg[]> {
    const sql: string = `SELECT substr(date,1,7) AS ym, SUM(count) AS cnt, SUM(weight_g*count) AS w
      FROM catch_record GROUP BY ym ORDER BY ym ASC`;
    const resultSet = await this.db().querySql(sql);
    const list: MonthAgg[] = [];
    try {
      while (resultSet.goToNextRow()) {
        const item = new MonthAgg();
        item.ym = resultSet.getString(resultSet.getColumnIndex('ym'));
        item.count = resultSet.getLong(resultSet.getColumnIndex('cnt'));
        item.weightG = resultSet.getDouble(resultSet.getColumnIndex('w'));
        list.push(item);
      }
    } finally {
      resultSet.close();
    }
    return list;
  }

  async querySpeciesSummary(): Promise<SpeciesAgg[]> {
    const sql: string = `SELECT species AS sp, SUM(count) AS cnt, SUM(weight_g*count) AS w, MAX(weight_g) AS mw
      FROM catch_record GROUP BY species ORDER BY cnt DESC`;
    const resultSet = await this.db().querySql(sql);
    const list: SpeciesAgg[] = [];
    try {
      while (resultSet.goToNextRow()) {
        const item = new SpeciesAgg();
        item.species = resultSet.getString(resultSet.getColumnIndex('sp'));
        item.count = resultSet.getLong(resultSet.getColumnIndex('cnt'));
        item.weightG = resultSet.getDouble(resultSet.getColumnIndex('w'));
        item.maxWeightG = resultSet.getDouble(resultSet.getColumnIndex('mw'));
        list.push(item);
      }
    } finally {
      resultSet.close();
    }
    return list;
  }

  async querySpotSummary(): Promise<SpotAgg[]> {
    const sql: string = `SELECT s.id AS sid, s.name AS name, SUM(c.count) AS cnt
      FROM catch_record c INNER JOIN fishing_spot s ON c.spot_id = s.id
      GROUP BY s.id ORDER BY cnt DESC`;
    const resultSet = await this.db().querySql(sql);
    const list: SpotAgg[] = [];
    try {
      while (resultSet.goToNextRow()) {
        const item = new SpotAgg();
        item.spotId = resultSet.getLong(resultSet.getColumnIndex('sid'));
        item.name = resultSet.getString(resultSet.getColumnIndex('name'));
        item.count = resultSet.getLong(resultSet.getColumnIndex('cnt'));
        list.push(item);
      }
    } finally {
      resultSet.close();
    }
    return list;
  }

  async queryMethodSummary(): Promise<LabelAgg[]> {
    const sql: string = `SELECT method AS label, SUM(count) AS cnt FROM catch_record
      GROUP BY method ORDER BY cnt DESC`;
    const resultSet = await this.db().querySql(sql);
    const list: LabelAgg[] = [];
    try {
      while (resultSet.goToNextRow()) {
        const item = new LabelAgg();
        item.label = resultSet.getString(resultSet.getColumnIndex('label'));
        item.count = resultSet.getLong(resultSet.getColumnIndex('cnt'));
        list.push(item);
      }
    } finally {
      resultSet.close();
    }
    return list;
  }
}
