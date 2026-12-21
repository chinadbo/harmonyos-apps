import relationalStore from '@ohos.data.relationalStore';
import { DbUtil } from './DbUtil';
import { Member } from '../model/Member';

const TABLE: string = 'member';
const COLUMNS: string[] = ['id', 'name', 'color', 'active', 'created_at'];

export class MemberDao {
  private getStore(): relationalStore.RdbStore {
    return DbUtil.getStore();
  }

  private toModel(rs: relationalStore.ResultSet): Member {
    const m: Member = new Member();
    m.id = rs.getLong(rs.getColumnIndex('id'));
    m.name = rs.getString(rs.getColumnIndex('name'));
    m.colorHex = rs.getString(rs.getColumnIndex('color'));
    m.offDuty = rs.getLong(rs.getColumnIndex('active')) === 0;
    m.createdAt = rs.getLong(rs.getColumnIndex('created_at'));
    return m;
  }

  private toBucket(m: Member): relationalStore.ValuesBucket {
    const vb: relationalStore.ValuesBucket = {
      name: m.name,
      color: m.colorHex,
      active: m.offDuty ? 0 : 1,
      created_at: m.createdAt
    };
    return vb;
  }

  async queryAll(): Promise<Member[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.orderByAsc('id');
    const rs: relationalStore.ResultSet = await this.getStore().query(p, COLUMNS);
    const list: Member[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryActive(): Promise<Member[]> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('active', 1);
    p.orderByAsc('id');
    const rs: relationalStore.ResultSet = await this.getStore().query(p, COLUMNS);
    const list: Member[] = [];
    while (rs.goToNextRow()) {
      list.push(this.toModel(rs));
    }
    rs.close();
    return list;
  }

  async queryById(id: number): Promise<Member | null> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const rs: relationalStore.ResultSet = await this.getStore().query(p, COLUMNS);
    let result: Member | null = null;
    if (rs.goToNextRow()) {
      result = this.toModel(rs);
    }
    rs.close();
    return result;
  }

  async insert(m: Member): Promise<number> {
    const rowId: number = await this.getStore().insert(TABLE, this.toBucket(m));
    if (rowId > 0) {
      m.id = rowId;
    }
    return rowId;
  }

  async update(m: Member): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', m.id);
    const vb: relationalStore.ValuesBucket = {
      name: m.name,
      color: m.colorHex,
      active: m.offDuty ? 0 : 1
    };
    return await this.getStore().update(vb, p);
  }

  async setOffDuty(id: number, offDuty: boolean): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    const vb: relationalStore.ValuesBucket = { active: offDuty ? 0 : 1 };
    return await this.getStore().update(vb, p);
  }

  async delete(id: number): Promise<number> {
    await DbUtil.execute('DELETE FROM chore_log WHERE member_id = ?', [id]);
    const p = new relationalStore.RdbPredicates(TABLE);
    p.equalTo('id', id);
    return await this.getStore().delete(p);
  }

  async count(): Promise<number> {
    const p = new relationalStore.RdbPredicates(TABLE);
    const rs: relationalStore.ResultSet = await this.getStore().query(p, ['id']);
    const total: number = rs.rowCount;
    rs.close();
    return total;
  }

  async countLogs(memberId: number): Promise<number> {
    const rs: relationalStore.ResultSet = await DbUtil.query(
      'SELECT COUNT(*) AS cnt FROM chore_log WHERE member_id = ?', [memberId]);
    let total: number = 0;
    if (rs.goToNextRow()) {
      total = rs.getLong(rs.getColumnIndex('cnt'));
    }
    rs.close();
    return total;
  }
}
