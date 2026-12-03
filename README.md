# 美食（MeiShi）

记录你吃过的好店，分享给身边的人。

## 功能

- **餐厅列表**：照片缩略图、店名、星级评分、菜系和人均价格，按最新记录排序，支持按店名搜索。
- **添加 / 编辑餐厅**：店名（必填）、菜系、人均价格、1～5 星点选评分、笔记。
- **照片**：从相册多选上传，图片自动压缩后存在本地数据库里。
- **位置**：在地图上点一下落图钉，也可以点“使用当前位置”；支持填写地址文字。列表里会显示这家店离你多远。
- **详情页**：照片左右滑动浏览、星级、笔记、地图图钉、一键在苹果地图里导航。
- **分享**：通过系统分享面板把店名、评分、地址和第一张照片发给朋友。
- **删除**：左滑删除或详情页删除，删除前会二次确认。
- **数据**：全部存在手机本地（SwiftData），没有后端、没有账号、没有任何网络请求。

## 技术

- SwiftUI，iOS 17+
- SwiftData 本地持久化
- MapKit + Core Location 定位与地图
- PhotosUI 相册选择

## 在 Xcode 里打开

1. 需要一台 Mac，安装 Xcode 16。
2. 打开 `MeiShi.xcodeproj`。
3. 选一台模拟器或真机，点运行（⌘R）。

第一次打开时，Xcode 可能会提示选择开发团队（Signing & Capabilities），选你自己的团队即可；项目里的 Bundle ID 默认是 `com.example.meishi`，发布前请改成你自己的。

## 用 GitHub Actions 编出未签名的 IPA

仓库里已经配好了 `.github/workflows/build-ipa.yml`：

- 推送到 `main` 分支，或在 GitHub 的 Actions 页面手动点 **Run workflow**，都会触发。
- 流程跑在 `macos-15` 上，用 Xcode 16，以 `CODE_SIGNING_ALLOWED=NO` 方式归档（不签名），然后把 `.app` 打包成 `MeiShi-unsigned.ipa`，作为名为 `unsigned-ipa` 的产物（artifact）上传。
- 构建完成后，在那次运行的页面底部下载 `unsigned-ipa`，解压得到 `MeiShi-unsigned.ipa`。

## 自己签名安装

1. 用你自己的企业签名工具给 `MeiShi-unsigned.ipa` 签名（把 Bundle ID 改成你企业证书对应的 ID）。
2. 签好后分发安装到手机上。

项目里不包含任何证书、签名身份或描述文件，签名这一步完全在你那边完成。

> 2026-12-03：首次推送，触发自动编译。
