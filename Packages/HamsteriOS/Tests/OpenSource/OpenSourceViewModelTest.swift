//
//  OpenSourceViewModelTest.swift
//  HamsteriOSTests
//
//  Created by morse on 2026/12/1.
//

import HamsterKit
import UIKit
import XCTest

@testable import HamsteriOS

final class OpenSourceViewModelTest: XCTestCase {
  func testOpenSourceListIncludesLibrimePluginsAndWanxiangAttribution() {
    let viewModel = OpenSourceViewModel()

    let urlsByName = Dictionary(
      uniqueKeysWithValues: viewModel.openSourceList.map { ($0.name, $0.projectURL) }
    )
    XCTAssertEqual(urlsByName["librime"], "https://github.com/rime/librime")
    XCTAssertEqual(urlsByName["librime-octagram"], "https://github.com/lotem/librime-octagram")
    XCTAssertEqual(urlsByName["librime-lua"], "https://github.com/hchunhui/librime-lua")
    XCTAssertEqual(urlsByName["OpenCC"], "https://github.com/BYVoid/OpenCC")
    XCTAssertEqual(urlsByName["Boost"], "https://github.com/boostorg/boost")
    XCTAssertEqual(urlsByName["glog"], "https://github.com/google/glog")
    XCTAssertEqual(urlsByName["LevelDB"], "https://github.com/google/leveldb")
    XCTAssertEqual(urlsByName["marisa-trie"], "https://github.com/s-yata/marisa-trie")
    XCTAssertEqual(urlsByName["yaml-cpp"], "https://github.com/jbeder/yaml-cpp")
    XCTAssertEqual(
      urlsByName["rime-base-shared-support"],
      "https://github.com/imfuxiao/rime-base-shared-support"
    )
    XCTAssertEqual(urlsByName["filebrowser"], "https://github.com/filebrowser/filebrowser")

    XCTAssertEqual(viewModel.sections.count, 2)
    let wanxiangItems = viewModel.sections[1].items
    XCTAssertEqual(wanxiangItems.count, 3)

    XCTAssertEqual(wanxiangItems[0].name, "rime-wanxiang（万象拼音）")
    XCTAssertEqual(wanxiangItems[0].projectURL, "https://github.com/amzxyz/rime-wanxiang")
    XCTAssertTrue(wanxiangItems[0].displaySubtitle.contains("amzxyz"))
    XCTAssertTrue(wanxiangItems[0].displaySubtitle.contains("CC BY 4.0"))

    XCTAssertEqual(wanxiangItems[1].name, "wanxiang-mini")
    XCTAssertEqual(wanxiangItems[1].projectURL, "https://github.com/imfuxiao/wanxiang-mini")
    XCTAssertTrue(wanxiangItems[1].displaySubtitle.contains("CC BY 4.0"))

    XCTAssertEqual(wanxiangItems[2].name, "万象拼音许可：CC BY 4.0")
    XCTAssertEqual(wanxiangItems[2].projectURL, "https://creativecommons.org/licenses/by/4.0/")
  }

  @MainActor
  func testOpenSourceRootViewRendersSectionsAndMultiLineAttribution() {
    let viewModel = OpenSourceViewModel()
    let rootView = OpenSourceRootView(
      frame: CGRect(x: 0, y: 0, width: 393, height: 1200),
      openSourceViewModel: viewModel
    )
    rootView.layoutIfNeeded()

    XCTAssertEqual(rootView.tableView.style, .insetGrouped)
    XCTAssertEqual(rootView.tableView.numberOfSections, 2)
    XCTAssertEqual(rootView.tableView.numberOfRows(inSection: 1), 3)

    let cell = rootView.tableView(
      rootView.tableView,
      cellForRowAt: IndexPath(row: 0, section: 1)
    ) as? OpenSourceTableViewCell
    XCTAssertNotNil(cell)
    cell?.updateConfiguration(using: cell!.configurationState)
    let config = cell?.contentConfiguration as? UIListContentConfiguration
    XCTAssertEqual(config?.text, "rime-wanxiang（万象拼音）")
    XCTAssertEqual(config?.secondaryTextProperties.numberOfLines, 0)
    XCTAssertEqual(cell?.accessoryType, .disclosureIndicator)
  }

  func testRemoteResourceDownloadServicePreCancelReturnsCancelledError() async {
    let service = RemoteResourceDownloadService()
    service.cancel()

    let item = RemoteResourceItem(
      name: "测试下载",
      downloadURL: URL(string: "https://example.com/test.zip")!
    )
    do {
      _ = try await service.download(item: item) { _, _, _ in }
      XCTFail("Expected cancelled error")
    } catch let error as RemoteResourceDownloadService.DownloadError {
      XCTAssertEqual(error, .cancelled)
    } catch {
      XCTFail("Unexpected error: \(error)")
    }
  }
}
