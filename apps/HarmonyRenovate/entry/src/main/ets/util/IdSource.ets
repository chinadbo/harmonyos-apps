import { PhotoItem } from '../model/PhotoItem'

export class BasicDataSource implements IDataSource {
  private listeners: DataChangeListener[] = []
  private dataArray: PhotoItem[] = []

  totalCount(): number {
    return this.dataArray.length
  }

  getData(index: number): PhotoItem {
    return this.dataArray[index]
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener)
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const idx: number = this.listeners.indexOf(listener)
    if (idx >= 0) {
      this.listeners.splice(idx, 1)
    }
  }

  setData(arr: PhotoItem[]): void {
    this.dataArray = arr
    this.notifyReload()
  }

  pushData(item: PhotoItem): void {
    this.dataArray.push(item)
    this.notifyReload()
  }

  removeAt(index: number): void {
    if (index >= 0 && index < this.dataArray.length) {
      this.dataArray.splice(index, 1)
      this.notifyReload()
    }
  }

  getAll(): PhotoItem[] {
    return this.dataArray
  }

  notifyReload(): void {
    for (let i = 0; i < this.listeners.length; i++) {
      this.listeners[i].onDataReloaded()
    }
  }
}
