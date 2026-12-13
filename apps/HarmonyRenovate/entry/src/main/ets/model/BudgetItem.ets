export class BudgetItem {
  id: number
  space: string
  category: string
  name: string
  planned: number
  actual: number
  paid: number
  payNode: string
  date: string

  constructor(id: number = 0, space: string = '', category: string = '', name: string = '',
    planned: number = 0, actual: number = 0, paid: number = 0, payNode: string = '',
    date: string = '') {
    this.id = id
    this.space = space
    this.category = category
    this.name = name
    this.planned = planned
    this.actual = actual
    this.paid = paid
    this.payNode = payNode
    this.date = date
  }
}
