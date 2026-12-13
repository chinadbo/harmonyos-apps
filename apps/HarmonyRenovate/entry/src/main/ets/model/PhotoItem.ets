export class PhotoItem {
  id: number
  stageId: number
  path: string
  takenAt: string
  caption: string

  constructor(id: number = 0, stageId: number = 0, path: string = '', takenAt: string = '',
    caption: string = '') {
    this.id = id
    this.stageId = stageId
    this.path = path
    this.takenAt = takenAt
    this.caption = caption
  }
}
