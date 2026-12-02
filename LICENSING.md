# Licensing History / 许可证变更历史

## 1. License History / 许可证历史

Hamster was originally released under the GNU General Public License v3.0 (GPL-3.0), and the [v2.1.0 source tag](https://github.com/imfuxiao/Hamster/blob/2.1.0/LICENSE.txt) contains that license. On February 26, 2025, [commit `8ab16ce`](https://github.com/imfuxiao/Hamster/commit/8ab16ce7688029df8036097203e4470ac2ea3894) changed the license notice on the main branch to MIT while retaining historical contributions. For example, the [Shengbi keyboard layout contribution](https://github.com/imfuxiao/Hamster/commit/9780d0658aed853a3cd68e9ae3da026065ae257c) is present in both v2.1.0 and the commit that introduced the MIT notice.

Hamster 最初按 GPL-3.0 发布，[v2.1.0 源码标签](https://github.com/imfuxiao/Hamster/blob/2.1.0/LICENSE.txt)也包含该许可证。2025 年 2 月 26 日，[提交 `8ab16ce`](https://github.com/imfuxiao/Hamster/commit/8ab16ce7688029df8036097203e4470ac2ea3894)将主分支的许可证声明改为 MIT，当时仍保留了历史贡献。例如，[声笔键盘布局的贡献](https://github.com/imfuxiao/Hamster/commit/9780d0658aed853a3cd68e9ae3da026065ae257c)同时存在于 v2.1.0 和引入 MIT 声明的提交中。

This review covers the public Git history. Whether later App Store builds contain those contributions still needs to be verified against their corresponding source.

以上核查依据公开 Git 历史。后续 App Store 版本是否仍包含这些贡献，需核对各版本的对应源码。

## 2. Contributor Relicensing / 贡献者重新授权

The maintainer confirmed in [issue #801](https://github.com/imfuxiao/Hamster/issues/801#issuecomment-7151078839) that historical contributors were not asked for consent before the MIT notice was introduced. The project is now requesting permission from the relevant rights holders to offer their contributions under MIT in addition to GPL-3.0.

项目维护者已在 [#801](https://github.com/imfuxiao/Hamster/issues/801#issuecomment-7151078839) 确认，引入 MIT 声明前未征询历史贡献者的同意。项目现向相关权利人征询，是否同意在 GPL-3.0 之外同时以 MIT 授权其贡献。

- Relicensing discussion / 授权征询 [GitHub issue #802](https://github.com/imfuxiao/Hamster/issues/802)
- Response deadline / 征询截止时间 2027-01-31 23:59 (UTC+8)
- Consented contributors (dual MIT + GPL-3.0, retroactive to v2.1.0) / 已明确同意补充 MIT 授权（追溯至 v2.1.0）的贡献者: `@amorphobia`, `@Attiv`, `@forfudan`, `@luojiedev`, `@maogm12`, `@tansongchen`
- Pending contributors (no response yet; remaining code independently rewritten or removed on `main`) / 尚未回复的贡献者（其残留在 `main` 分支的代码已先行独立重写或移除）: `@BrainKu`, `@iDvel`, `@zenzz`, `wangxianzheng`

Participation is voluntary. Silence does not constitute consent. Each grant applies only to the contributions and effective period covered by the rights holder's permission.

补充授权征询遵循自愿原则，未回复不视为同意授权。每份授权适用的贡献范围和生效时间以权利人的许可为准。

## 3. Contributions Without Relicensing Consent / 未取得重新授权的贡献

The maintainer reviewed all historical pull requests from contributors whose explicit MIT permission has not yet been obtained and proactively removed or independently reimplemented their remaining code on the `main` branch:

- `@BrainKu` (`2aa8aea`, paired-symbol cursor-back centering): independently reimplemented via `String.applyingCursorBack(wrapping:)` in `Packages/HamsterKit/Sources/Extensions/String+.swift` and `KeyboardInputViewController.swift`, with new unit tests.
- `@iDvel` (`e6ea0fd`, one-character `README.md` wording tweak): reverted to the original wording in `README.md`.
- `@zenzz` (`1b9f788`, v1.0 SwiftUI one-handed mode): superseded and deleted during the v2.0 UIKit rewrite; remaining commented-out stubs in `KeyboardInputViewController+.swift` and `ShortcutCommand.swift` have been removed.
- `wangxianzheng` (`2e762ba`, v1.0 haptic feedback case): original v1.0 files were removed during the v2.0 rewrite; no code from that commit remains on `main`.

项目维护者已对尚未取得明确 MIT 授权的历史贡献逐一审查，并在 `main` 分支先行完成了移除或独立重新实现：

- `@BrainKu`（`2aa8aea`，多字符成对符号光标居中）：已在 `Packages/HamsterKit/Sources/Extensions/String+.swift` 与 `KeyboardInputViewController.swift` 中独立重新实现 `String.applyingCursorBack(wrapping:)` 并补充单元测试。
- `@iDvel`（`e6ea0fd`，`README.md` 单字修改）：已恢复 `README.md` 原有表述。
- `@zenzz`（`1b9f788`，v1.0 SwiftUI 单手模式）：已在 v2.0 UIKit 重构时整体移除，本次同步清理了 `KeyboardInputViewController+.swift` 与 `ShortcutCommand.swift` 中残留的注释占位。
- `wangxianzheng`（`2e762ba`，v1.0 点击反馈枚举项）：原 v1.0 文件已在 v2.0 重构时整体删除，`main` 分支不再包含该提交代码。

Before any future version can be distributed under MIT alone, contributions that require additional permission must be covered by that permission, removed, or independently reimplemented, and the applicable terms for third-party material must be satisfied.

如未来版本拟仅按 MIT 分发，须先对需要额外授权的贡献取得许可、移除相关内容或独立重新实现，并满足第三方内容的适用许可条款。

The deadline is an administrative deadline for the consent process and does not alter any existing copyright or licensing obligations.

上述截止日期仅为授权征询的管理期限，不改变任何既有的著作权或许可证义务。

## 4. Copyright and Attribution / 著作权及贡献者署名

Copyright in individual contributions remains with their respective copyright holders unless otherwise agreed.

Relicensing does not constitute a transfer of copyright ownership.

除非另有约定，各项贡献的著作权仍归其相应著作权人所有。重新授权不涉及著作权转让。

Applicable copyright notices and license notices shall be preserved in accordance with the relevant license requirements.

项目将依据适用的许可证要求，保留相关版权声明及许可声明。

Historical contributors are acknowledged in [AUTHORS.md](AUTHORS.md), regardless of whether they have consented to relicensing or whether their contributions remain in subsequent versions.

历史贡献者均在 [AUTHORS.md](AUTHORS.md) 中予以署名，不因其是否同意重新授权，或其贡献是否保留在后续版本中而受到影响。

Inclusion in the contributor list does not imply consent to relicensing.

列入贡献者名单不代表其已同意许可证变更。

## 5. Third-Party Components / 第三方组件

Third-party components and incorporated third-party code remain subject to their respective applicable licenses and copyright notices.

The project's license transition does not independently alter the licensing terms of third-party components.

Following community feedback in [issue #802](https://github.com/imfuxiao/Hamster/issues/802#issuecomment-7296026370), the maintainer audited the repository for third-party copyleft (GPL/LGPL) code and resources on the `main` branch:

- **Squirrel (GPL-3.0) removal**:
  - Removed `Packages/HamsterKit/Sources/Utilities/OSXKeyCode.swift` (unused keycode/mapping code derived from `rime/squirrel`). Extracted only the referenced `RimeModifier` bitmask definitions into `Packages/HamsterKit/Sources/Utilities/RimeModifier.swift` with attribution to `rime/librime` (`key_table.h`, BSD-3-Clause).
  - Replaced `solarized_dark` / `solarized_light` color schema snippets derived from `squirrel.yaml` in `Resources/SharedSupport/hamster.yaml` and configuration test fixtures with original `hamster_dark` / `hamster_light` schemas.
  - Independently rewrote `rimeNotificationHandler` and `startMaintenance:` in `Packages/RimeKit/Sources/ObjC/irime_api.m` and removed the `squirrel.yaml` deployment call.
- **Third-party input schemas (GPL-3.0 / LGPL-3.0) removed from builds and replaced with non-GPL dependencies**:
  - Removed `rime/plum`, `rime-prelude` / `rime-essay` / `rime-emoji` (LGPL-3.0), and bundled `iDvel/rime-ice` (GPL-3.0-or-later) from `InputSchemaBuild.sh` and the Xcode build pipeline.
  - Replaced shared Rime base dependencies in `SharedSupport.zip` with Apache-2.0 OpenCC dictionaries (extracted from `rime/librime` release deps) and MIT-licensed [`imfuxiao/rime-base-shared-support`](https://github.com/imfuxiao/rime-base-shared-support) (`default.yaml`, `key_bindings.yaml`, `punctuation.yaml`, `symbols.yaml`) alongside `hamster.yaml`.
  - Replaced the bundled default input schema with [`imfuxiao/wanxiang-mini`](https://github.com/imfuxiao/wanxiang-mini) (CC BY 4.0, adapted from [`amzxyz/rime-wanxiang`](https://github.com/amzxyz/rime-wanxiang)), with full attribution and license links provided in-app under **关于 → 使用开源库列表** and in `README.md`.
  - Third-party schemas (such as `amzxyz/rime-wanxiang` Pure under CC BY 4.0 and `iDvel/rime-ice` under GPL-3.0-or-later) and optional grammar models (`wanxiang-lts-zh-hans.gram`) are NOT bundled with the application; users may optionally download them on demand via the in-app remote download feature, subject to each upstream project's own license terms.

Historical releases that contained Squirrel code or bundled copyleft schemas remain governed by GPL-3.0 / their respective licenses.

项目所使用的第三方组件及引入的第三方代码，仍受其各自适用的许可证及版权声明约束。

项目自身的许可证变更不会单方面改变第三方组件的授权条款。

根据社区在 [#802](https://github.com/imfuxiao/Hamster/issues/802#issuecomment-7296026370) 中的反馈，维护者已对 `main` 分支中涉及 GPL/LGPL 的第三方代码与构建资源完成排查清理：

- **移除 Squirrel（GPL-3.0）相关内容**：
  - 删除 `Packages/HamsterKit/Sources/Utilities/OSXKeyCode.swift`（其中源自 `rime/squirrel` 的键码及映射函数均未被调用）；仅将实际使用的 `RimeModifier` 位掩码拆出至 `Packages/HamsterKit/Sources/Utilities/RimeModifier.swift`，并注明其对应 `rime/librime`（`key_table.h`，BSD-3-Clause 许可）。
  - 将 `Resources/SharedSupport/hamster.yaml` 及测试样例中源自 `squirrel.yaml` 的 `solarized_dark` / `solarized_light` 配色替换为原创的 `hamster_dark` / `hamster_light`。
  - 独立重写 `Packages/RimeKit/Sources/ObjC/irime_api.m` 中的 `rimeNotificationHandler` 与 `startMaintenance:`，移除 `squirrel.yaml` 部署调用。
- **彻底移除构建脚本中的 GPL/LGPL 输入方案依赖并替换为非 GPL 依赖**：
  - 从 `InputSchemaBuild.sh` 与 Xcode 构建流程中彻底移除 `rime/plum`、`rime-prelude` / `rime-essay` / `rime-emoji`（LGPL-3.0）及内置 `iDvel/rime-ice`（GPL-3.0-or-later）。
  - `SharedSupport.zip` 中的 Rime 基础共享依赖改为从 `rime/librime` 依赖包提取 OpenCC 简繁转换词典（Apache-2.0），并引入独立编写的 MIT 许可基础配置 [`imfuxiao/rime-base-shared-support`](https://github.com/imfuxiao/rime-base-shared-support)（`default.yaml` / `key_bindings.yaml` / `punctuation.yaml` / `symbols.yaml`）及 `hamster.yaml`。
  - 内置默认输入方案替换为基于 [`amzxyz/rime-wanxiang`](https://github.com/amzxyz/rime-wanxiang) 精简修改的 [`imfuxiao/wanxiang-mini`](https://github.com/imfuxiao/wanxiang-mini)（CC BY 4.0 许可），并在应用内「关于 → 使用开源库列表」及 `README.md` 中完整注明版权归属与许可协议链接。
  - 第三方输入方案（如 CC BY 4.0 许可的万象 Pure、GPL-3.0 许可的雾凇拼音 `iDvel/rime-ice`）及语法模型（`wanxiang-lts-zh-hans.gram`）均不再内置于安装包内，用户可在应用内通过「方案下载 / 下载语法模型」按需自行远程下载使用，并遵循各上游项目的相应许可协议。

此前包含 Squirrel 代码或内置 GPL/LGPL 方案的历史版本继续受 GPL-3.0 及各自适用许可证约束。

## 6. Scope of Existing Grants / 既有授权的适用范围

The MIT grant in [LICENSE.txt](LICENSE.txt) covers the portions that xiao.fu has the right to license under MIT. Separate MIT grants from other rights holders apply within their stated scope. Previously granted GPL-3.0 rights and applicable obligations continue to apply, and the license text is available in [LICENSES/GPL-3.0.txt](LICENSES/GPL-3.0.txt).

[LICENSE.txt](LICENSE.txt) 中的 MIT 授权适用于 xiao.fu 有权按 MIT 授权的内容。其他权利人另行授予的 MIT 许可按各自的授权范围适用。既有 GPL-3.0 权利和适用义务继续有效，正文见 [LICENSES/GPL-3.0.txt](LICENSES/GPL-3.0.txt)。

## 7. Contact / 联系方式

For questions regarding copyright, licensing, attribution, or historical contributions, please contact the project maintainer through [GitHub Issues](https://github.com/imfuxiao/Hamster/issues).

如对著作权、许可证、贡献者署名或历史贡献存在任何疑问，欢迎通过 [GitHub Issues](https://github.com/imfuxiao/Hamster/issues) 联系项目维护者。

Thank you to everyone who has contributed to Hamster.

感谢所有曾经为 Hamster（仓输入法）作出贡献的开发者。
