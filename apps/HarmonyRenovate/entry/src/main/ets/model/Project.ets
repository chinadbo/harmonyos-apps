export class Project {
  id: number
  name: string
  startDate: string
  endDate: string
  totalBudget: number
  area: number
  note: string

  constructor(id: number = 0, name: string = '', startDate: string = '', endDate: string = '',
    totalBudget: number = 0, area: number = 0, note: string = '') {
    this.id = id
    this.name = name
    this.startDate = startDate
    this.endDate = endDate
    this.totalBudget = totalBudget
    this.area = area
    this.note = note
  }
}
