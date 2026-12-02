# 「仓」输入法

一款基于「[中州韻輸入法引擎／Rime Input Method Engine](https://github.com/rime/librime)」的 iOS 版本输入法.

## 许可证（License）

MIT 授权限于相关权利人已按 MIT 授权的内容。历史贡献已有的 GPL-3.0 授权继续有效，补充 MIT 授权的征询见 [#802](https://github.com/imfuxiao/Hamster/issues/802)。第三方组件及代码适用各自的许可证。

- [LICENSE.txt](LICENSE.txt) — MIT 许可证正文及适用范围
- [LICENSES/GPL-3.0.txt](LICENSES/GPL-3.0.txt) — 历史 GPL-3.0 许可证正文
- [LICENSING.md](LICENSING.md) — 许可证变更历史及补充授权说明
- [AUTHORS.md](AUTHORS.md) — 项目作者及历史贡献者名单

# 如何编译运行

1. 构建共享配置与默认内置方案（`SharedSupport.zip` 与 `wanxiang-mini.zip`）：

```sh
make schema
```

2. Xcode 打开项目并运行（我个人使用的开发环境 Intel X86，MacOS 14，XCode 15）：

```sh
xed .
```

# 第三方库与内置方案

仓输入法的功能的开发离不开这些开源项目：

* [librime](https://github.com/rime/librime) (BSD-3-Clause)
* [librime-octagram](https://github.com/lotem/librime-octagram) (BSD-3-Clause)
* [librime-lua](https://github.com/hchunhui/librime-lua) (BSD-3-Clause)
* [OpenCC](https://github.com/BYVoid/OpenCC) (Apache-2.0)
* [Boost](https://github.com/boostorg/boost) (BSL-1.0)
* [glog](https://github.com/google/glog) (BSD-3-Clause)
* [LevelDB](https://github.com/google/leveldb) (BSD-3-Clause)
* [marisa-trie](https://github.com/s-yata/marisa-trie) (BSD-2-Clause / LGPL-2.1)
* [yaml-cpp](https://github.com/jbeder/yaml-cpp) (MIT License)
* [rime-base-shared-support](https://github.com/imfuxiao/rime-base-shared-support) (MIT License)
* [rime-wanxiang（万象拼音）](https://github.com/amzxyz/rime-wanxiang) / [wanxiang-mini](https://github.com/imfuxiao/wanxiang-mini) (CC BY 4.0)
* [KeyboardKit](https://github.com/KeyboardKit/KeyboardKit.git) (MIT License)
* [Runestone](https://github.com/simonbs/Runestone.git) (MIT License)
* [tree-sitter](https://github.com/tree-sitter/tree-sitter) (MIT License)
* [ProgressHUD](https://github.com/relatedcode/ProgressHUD) (MIT License)
* [ZIPFoundation](https://github.com/weichsel/ZIPFoundation) (MIT License)
* [Yams](https://github.com/jpsim/Yams) (MIT License)
* [GCDWebServer](https://github.com/swisspol/GCDWebServer) (BSD-3-Clause)
* [filebrowser](https://github.com/filebrowser/filebrowser) (Apache-2.0)

# 致谢

感谢 TF 版本交流群中的 @一梦浮生，@CZ36P9z9 等等伙伴对测试版本的反馈与帮助，也感谢 @王牌饼干 为输入法制作的工具。

# 捐赠

如果「仓」对您有帮助，可以请我吃份「煎饼果子」，感激不尽~

> 注意：不接收有偿咨询服务，请勿因此打赏，谢谢。

<img src="https://ihsiao.com/aliPay.jpeg" width="207" height="281" />
<img src="https://ihsiao.com/wechatPay.jpeg"  width="207" height="281" />


### AppStore

<a href="https://apps.apple.com/cn/app/%E4%BB%93%E8%BE%93%E5%85%A5%E6%B3%95/id6446617683?itscg=30200&amp;itsct=apps_box_appicon" style="width: 170px; height: 170px; border-radius: 22%; overflow: hidden; display: inline-block; vertical-align: middle;"><img src="https://is4-ssl.mzstatic.com/image/thumb/Purple126/v4/16/b3/b8/16b3b836-12aa-206a-f849-79e37bf6528c/AppIcon-0-1x_U007emarketing-0-10-0-85-220.png/540x540bb.jpg" alt="仓输入法" style="width: 170px; height: 170px; border-radius: 22%; overflow: hidden; display: inline-block; vertical-align: middle;"></a>

<a href="https://apps.apple.com/cn/app/%E4%BB%93%E8%BE%93%E5%85%A5%E6%B3%95/id6446617683?itsct=apps_box_badge&amp;itscg=30200" style="display: inline-block; overflow: hidden; border-radius: 13px; width: 250px; height: 83px;"><img src="https://tools.applemediaservices.com/api/badges/download-on-the-app-store/black/en-us?size=250x83&amp;releaseDate=1680912000" alt="Download on the App Store" style="border-radius: 13px; width: 250px; height: 83px;"></a>
