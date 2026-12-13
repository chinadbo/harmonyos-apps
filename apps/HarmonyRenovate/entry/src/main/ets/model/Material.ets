import { MaterialStatus } from './Enums'

export class Material {
  id: number
  name: string
  brand: string
  spec: string
  space: string
  qty: number
  unit: string
  unitPrice: number
  totalPrice: number
  status: number
  arriveDate: string
  note: string

  constructor(id: number = 0, name: string = '', brand: string = '', spec: string = '',
    space: string = '', qty: number = 0, unit: string = '', unitPrice: number = 0,
    totalPrice: number = 0, status: number = MaterialStatus.TODO, arriveDate: string = '',
    note: string = '') {
    this.id = id
    this.name = name
    this.brand = brand
    this.spec = spec
    this.space = space
    this.qty = qty
    this.unit = unit
    this.unitPrice = unitPrice
    this.totalPrice = totalPrice
    this.status = status
    this.arriveDate = arriveDate
    this.note = note
  }
}
