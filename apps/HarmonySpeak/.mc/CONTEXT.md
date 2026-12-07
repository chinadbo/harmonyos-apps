# HarmonyOS 编码规范（必须遵守）

## 装饰器体系
- 统一使用 V1 体系：@Component + @State/@Prop/@Link/@StorageProp/@StorageLink
- 禁止使用 @ComponentV2/@ObservedV2/@Trace/@Param/@Local/@Monitor/@Computed
- 禁止在同一项目中混用 V1 和 V2 装饰器

## Import 风格
- 统一使用 @ohos.* 风格（如 `import media from '@ohos.multimedia.media'`）
- 不使用 @kit.* 风格

## 常见陷阱（禁止踩坑）
- BasicDataSource 不是框架内置类，必须自行实现 IDataSource 接口
- fs.listFile() 返回 string[]，不是迭代器，没有 .next() 方法
- 不存在 media.fetchAVFileDescriptor，获取音频 metadata 用 media.createAVMetadataExtractor()
- @Reusable 只用于 V1 @Component，不用于 @ComponentV2
- PlayMode 是系统动画枚举，自定义播放模式枚举命名避免冲突（用 SpeakPlayMode 等）
- onContinue 返回值类型是 AbilityConstant.OnContinueResult，不是 string
- getContext() 不能强转为 Ability 实例

## AVRecorder/AVPlayer 要点（本工程重点）
- AVRecorder prepare 参数：{ audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC, url: 'fd://N', format: media.ContainerFormatType.CFT_MPEG_4A }，profile 可选；url 的 fd 用 fs.openSync(path, READ_WRITE|CREATE).fd 获得；录音结束 fs.closeSync
- AVRecorder 状态机 idle→prepared→started→paused→stopped→released，必须在 aboutToDisappear/onPageHide release
- AVPlayer 用 fdSrc 播放本地文件；监听 'stateChange'，在 prepared 后再调 play；错误回调 'error' 必须 register
- 麦克风权限 ohos.permission.MICROPHONE 需在 module.json5 声明 reason + usedScene，并运行时 requestPermissionsFromUser

## 项目必备文件
- AppScope/app.json5 + resources
- entry/src/main/module.json5
- entry/src/main/ets/entryability/EntryAbility.ets
- entry/src/main/resources/base/profile/main_pages.json
- build-profile.json5 + oh-package.json5
- privacy_statement.json（隐私声明）
- README.md（功能说明 + 架构 + 构建方式）

## 权限最小化
- 只申请实际用到的权限
- 本工程仅 MICROPHONE，禁止申请 READ_MEDIA 等大范围权限
