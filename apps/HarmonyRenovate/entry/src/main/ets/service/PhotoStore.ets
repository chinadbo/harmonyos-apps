import fs from '@ohos.file.fs'
import common from '@ohos.app.ability.common'
import { BusinessError } from '@ohos.base'

export class PhotoStore {
  // 确保沙箱照片目录存在，返回目录路径（以 / 结尾）
  static ensureDir(context: common.Context): string {
    const dir: string = context.filesDir + '/photos/'
    let exists: boolean = false
    try {
      exists = fs.accessSync(dir)
    } catch (err) {
      exists = false
    }
    if (!exists) {
      try {
        fs.mkdirSync(dir)
      } catch (err) {
        const e: BusinessError = err as BusinessError
        console.error(`[PhotoStore] mkdirSync failed: code=${e.code} message=${e.message}`)
        throw e
      }
    }
    return dir
  }

  // 将系统相册选中的 uri 拷贝到沙箱，返回沙箱绝对路径
  static async importFromUri(context: common.Context, uri: string): Promise<string> {
    const dir: string = PhotoStore.ensureDir(context)
    const fileName: string =
      'img_' + Date.now().toString() + '_' + Math.floor(Math.random() * 1000000).toString() + '.jpg'
    const destPath: string = dir + fileName
    let srcFile: fs.File | null = null
    try {
      srcFile = fs.openSync(uri, fs.OpenMode.READ_ONLY)
      fs.copyFileSync(srcFile.fd, destPath)
      return destPath
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[PhotoStore] importFromUri failed: code=${e.code} message=${e.message}`)
      throw e
    } finally {
      if (srcFile !== null) {
        try {
          fs.closeSync(srcFile.fd)
        } catch (closeErr) {
          const ce: BusinessError = closeErr as BusinessError
          console.error(`[PhotoStore] closeSync failed: code=${ce.code} message=${ce.message}`)
        }
      }
    }
  }

  // 删除沙箱照片，失败静默处理
  static delete(path: string): void {
    if (path === undefined || path === null || path.length === 0) {
      return
    }
    try {
      fs.unlinkSync(path)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      console.error(`[PhotoStore] unlinkSync failed: code=${e.code} message=${e.message}`)
    }
  }
}
