//
//  OpenSourceViewModel.swift
//
//
//  Created by morse on 2023/7/7.
//

import Foundation

public class OpenSourceViewModel {
  public static let wanxiangSourceURL = "https://github.com/amzxyz/rime-wanxiang"
  public static let wanxiangMiniURL = "https://github.com/imfuxiao/wanxiang-mini"
  public static let ccBy40LicenseURL = "https://creativecommons.org/licenses/by/4.0/"
  public static let wanxiangAttribution =
    "版权归原作者 amzxyz 及 amzxyz/rime-wanxiang 贡献者所有（其中 shijian.lua 包含 98wubi Group 原始贡献），采用 CC BY 4.0 许可协议。wanxiang-mini 基于该项目精简修改；按“现状（AS-IS）”提供，不提供任何明示或暗示的担保。"

  public static func defaultOpenSourceList() -> [OpenSourceInfo] {
    [
      .init(name: "librime", projectURL: "https://github.com/rime/librime"),
      .init(name: "librime-octagram", projectURL: "https://github.com/lotem/librime-octagram"),
      .init(name: "librime-lua", projectURL: "https://github.com/hchunhui/librime-lua"),
      .init(name: "OpenCC", projectURL: "https://github.com/BYVoid/OpenCC"),
      .init(name: "Boost", projectURL: "https://github.com/boostorg/boost"),
      .init(name: "glog", projectURL: "https://github.com/google/glog"),
      .init(name: "LevelDB", projectURL: "https://github.com/google/leveldb"),
      .init(name: "marisa-trie", projectURL: "https://github.com/s-yata/marisa-trie"),
      .init(name: "yaml-cpp", projectURL: "https://github.com/jbeder/yaml-cpp"),
      .init(name: "rime-base-shared-support", projectURL: "https://github.com/imfuxiao/rime-base-shared-support"),
      .init(name: "KeyboardKit", projectURL: "https://github.com/KeyboardKit/KeyboardKit"),
      .init(name: "Runestone", projectURL: "https://github.com/simonbs/Runestone"),
      .init(name: "tree-sitter", projectURL: "https://github.com/tree-sitter/tree-sitter"),
      .init(name: "ProgressHUD", projectURL: "https://github.com/relatedcode/ProgressHUD"),
      .init(name: "ZIPFoundation", projectURL: "https://github.com/weichsel/ZIPFoundation"),
      .init(name: "Yams", projectURL: "https://github.com/jpsim/Yams"),
      .init(name: "GCDWebServer", projectURL: "https://github.com/swisspol/GCDWebServer"),
      .init(name: "filebrowser", projectURL: "https://github.com/filebrowser/filebrowser"),
    ]
  }

  public static func defaultWanxiangItems() -> [OpenSourceInfo] {
    [
      .init(
        name: "rime-wanxiang（万象拼音）",
        projectURL: wanxiangSourceURL,
        detail: wanxiangAttribution
      ),
      .init(
        name: "wanxiang-mini",
        projectURL: wanxiangMiniURL,
        detail: "许可协议：CC BY 4.0"
      ),
      .init(
        name: "万象拼音许可：CC BY 4.0",
        projectURL: ccBy40LicenseURL
      ),
    ]
  }

  public let openSourceList: [OpenSourceInfo]
  public let wanxiangItems: [OpenSourceInfo]
  public let sections: [OpenSourceSection]

  public init() {
    let libraries = Self.defaultOpenSourceList()
    let wanxiang = Self.defaultWanxiangItems()
    self.openSourceList = libraries
    self.wanxiangItems = wanxiang
    self.sections = [
      OpenSourceSection(title: "开源库与组件", items: libraries),
      OpenSourceSection(title: "内置输入方案与许可声明", items: wanxiang),
    ]
  }
}
