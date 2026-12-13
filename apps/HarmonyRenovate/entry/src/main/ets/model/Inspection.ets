export class Inspection {
  id: number
  stageId: number
  title: string
  checked: number
  passed: number
  note: string
  checkDate: string
  photoPath: string

  constructor(id: number = 0, stageId: number = 0, title: string = '', checked: number = 0,
    passed: number = 0, note: string = '', checkDate: string = '', photoPath: string = '') {
    this.id = id
    this.stageId = stageId
    this.title = title
    this.checked = checked
    this.passed = passed
    this.note = note
    this.checkDate = checkDate
    this.photoPath = photoPath
  }
}
