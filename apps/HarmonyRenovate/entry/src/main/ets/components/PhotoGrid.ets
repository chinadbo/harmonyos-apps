import { BasicDataSource } from '../util/IdSource'
import { PhotoItem } from '../model/PhotoItem'
import { EmptyState } from './EmptyState'

@Component
export struct PhotoGrid {
  @Prop dataSource: BasicDataSource
  onPhotoClick?: (item: PhotoItem) => void

  build() {
    Column() {
      if (this.dataSource.totalCount() === 0) {
        EmptyState({ icon: '📷', text: '还没有照片', hint: '拍摄后自动归档' })
      } else {
        Grid() {
          LazyForEach(this.dataSource, (item: PhotoItem) => {
            GridItem() {
              Image(item.path)
                .objectFit(ImageFit.Cover)
                .width('100%')
                .aspectRatio(1)
                .borderRadius(8)
            }
            .onClick(() => {
              const cb = this.onPhotoClick
              if (cb) {
                cb(item)
              }
            })
          }, (item: PhotoItem) => item.id.toString())
        }
        .columnsTemplate('1fr 1fr 1fr')
        .columnsGap(6)
        .rowsGap(6)
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
  }
}
