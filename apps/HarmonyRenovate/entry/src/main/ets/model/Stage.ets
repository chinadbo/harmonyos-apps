import { StageStatus } from './Enums'

export class Stage {
  id: number
  name: string
  seq: number
  planStart: string
  planEnd: string
  actualEnd: string
  progress: number
  status: number
  budgetEst: number
  note: string

  constructor(id: number = 0, name: string = '', seq: number = 0, planStart: string = '',
    planEnd: string = '', actualEnd: string = '', progress: number = 0,
    status: number = StageStatus.NOT_STARTED, budgetEst: number = 0, note: string = '') {
    this.id = id
    this.name = name
    this.seq = seq
    this.planStart = planStart
    this.planEnd = planEnd
    this.actualEnd = actualEnd
    this.progress = progress
    this.status = status
    this.budgetEst = budgetEst
    this.note = note
  }
}
