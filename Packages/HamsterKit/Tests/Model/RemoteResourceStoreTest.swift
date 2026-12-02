//
//  RemoteResourceStoreTest.swift
//  HamsterKitTests
//
//  Created by morse on 2026/12/1.
//

import Foundation
import XCTest
import ZIPFoundation

@testable import HamsterKit

final class RemoteResourceStoreTest: XCTestCase {
  private var suiteName: String!
  private var defaults: UserDefaults!
  private var store: RemoteResourceStore!
  private var tempDir: URL!

  override func setUpWithError() throws {
    suiteName = "com.ihsiao.hamster.tests.\(UUID().uuidString)"
    defaults = UserDefaults(suiteName: suiteName)!
    defaults.removePersistentDomain(forName: suiteName)
    store = RemoteResourceStore(userDefaults: defaults)

    tempDir = FileManager.default.temporaryDirectory
      .appendingPathComponent("HamsterKitTests-\(UUID().uuidString)", isDirectory: true)
    try FileManager.createDirectory(override: true, dst: tempDir)
  }

  override func tearDownWithError() throws {
    defaults.removePersistentDomain(forName: suiteName)
    try? FileManager.default.removeItem(at: tempDir)
  }

  func testDefaultInputSchemaSeedsAndIdempotency() throws {
    let items = store.items(for: .inputSchema)
    XCTAssertEqual(items.count, 3)
    XCTAssertEqual(items[0].name, "万象Pure（国内）")
    XCTAssertEqual(
      items[0].downloadURL.absoluteString,
      "https://cnb.cool/amzxyz/rime-wanxiang/-/releases/download/v1.0.0/rime-wanxiang-pure.zip"
    )
    XCTAssertEqual(items[1].name, "万象Pure（国外）")
    XCTAssertEqual(
      items[1].downloadURL.absoluteString,
      "https://github.com/amzxyz/rime-wanxiang/releases/latest/download/rime-wanxiang-pure.zip"
    )
    XCTAssertEqual(items[2].name, "雾凇拼音")
    XCTAssertEqual(
      items[2].downloadURL.absoluteString,
      "https://codeload.github.com/iDvel/rime-ice/zip/refs/heads/main"
    )
    XCTAssertEqual(items[2].license, "GPL-3.0")

    // 删除预置项后再次读取不应重复写入
    store.delete(id: items[2].id, kind: .inputSchema)
    let afterDelete = store.items(for: .inputSchema)
    XCTAssertEqual(afterDelete.count, 2)
    XCTAssertFalse(afterDelete.contains(where: { $0.name == "雾凇拼音" }))
  }

  func testDefaultGrammarModelSeedsAndIdempotency() throws {
    let items = store.items(for: .grammarModel)
    XCTAssertEqual(items.count, 2)
    XCTAssertEqual(items[0].name, "万象语法模型（国内）")
    XCTAssertEqual(
      items[0].downloadURL.absoluteString,
      "https://cnb.cool/amzxyz/rime-wanxiang/-/releases/download/model/wanxiang-lts-zh-hans.gram"
    )
    XCTAssertEqual(items[1].name, "万象语法模型（国外）")
    XCTAssertEqual(
      items[1].downloadURL.absoluteString,
      "https://github.com/amzxyz/RIME-LMDG/releases/download/LTS/wanxiang-lts-zh-hans.gram"
    )

    store.delete(id: items[0].id, kind: .grammarModel)
    let afterDelete = store.items(for: .grammarModel)
    XCTAssertEqual(afterDelete.count, 1)
    XCTAssertEqual(afterDelete[0].name, "万象语法模型（国外）")
  }

  func testSaveValidationAndEdit() throws {
    XCTAssertThrowsError(
      try store.save(kind: .grammarModel, name: "  ", downloadURL: "https://example.com/a.gram")
    ) { error in
      XCTAssertEqual(error as? RemoteResourceStore.ValidationError, .emptyName(.grammarModel))
    }

    XCTAssertThrowsError(
      try store.save(kind: .grammarModel, name: "测试", downloadURL: "ftp://example.com/a.gram")
    ) { error in
      XCTAssertEqual(error as? RemoteResourceStore.ValidationError, .invalidDownloadURL(.grammarModel))
    }

    XCTAssertThrowsError(
      try store.save(
        kind: .grammarModel,
        name: "测试",
        downloadURL: "https://example.com/a.gram",
        headers: [.init(key: "Authorization", value: "令牌")]
      )
    ) { error in
      XCTAssertEqual(error as? RemoteResourceStore.ValidationError, .nonASCIIHeaderValue)
    }

    let created = try store.save(
      kind: .grammarModel,
      name: "自定义模型",
      downloadURL: "https://example.com/custom.gram",
      headers: [.init(key: "Authorization", value: "Bearer token123")]
    )
    XCTAssertEqual(created.headers.count, 1)

    // 重复名称报错
    XCTAssertThrowsError(
      try store.save(
        kind: .grammarModel,
        name: "自定义模型",
        downloadURL: "https://example.com/other.gram"
      )
    ) { error in
      XCTAssertEqual(error as? RemoteResourceStore.ValidationError, .duplicateName(.grammarModel))
    }

    // 编辑自身允许保留同名
    let updated = try store.save(
      id: created.id,
      kind: .grammarModel,
      name: "自定义模型",
      downloadURL: "https://example.com/custom-v2.gram",
      headers: []
    )
    XCTAssertEqual(updated.id, created.id)
    XCTAssertEqual(updated.downloadURL.absoluteString, "https://example.com/custom-v2.gram")
  }

  func testGrammarModelFileNameResolver() {
    let directURL = URL(string: "https://example.com/releases/wanxiang-lts-zh-hans.gram")!
    XCTAssertEqual(
      RemoteGrammarModelFileNameResolver.preferredFileName(from: directURL),
      "wanxiang-lts-zh-hans.gram"
    )

    let noExtURL = URL(string: "https://example.com/download/latest")!
    XCTAssertEqual(RemoteGrammarModelFileNameResolver.preferredFileName(from: noExtURL), "")
    XCTAssertEqual(
      RemoteGrammarModelFileNameResolver.resolvedFileName(
        preferredFileName: "",
        suggestedFilename: "custom.gram",
        fallbackName: "万象语法模型"
      ),
      "custom.gram"
    )
    XCTAssertEqual(
      RemoteGrammarModelFileNameResolver.resolvedFileName(
        preferredFileName: "",
        suggestedFilename: "Unknown",
        fallbackName: "wanxiang"
      ),
      "wanxiang.gram"
    )
  }

  func testExtractWrappedSchemaArchiveAndInstallGrammarModel() async throws {
    let fm = FileManager.default
    let zipURL = tempDir.appendingPathComponent("rime-ice-main.zip")
    let archive = try Archive(url: zipURL, accessMode: .create, pathEncoding: .utf8)

    let schemaData = Data("schema:\n  schema_id: rime_ice\n".utf8)
    try archive.addEntry(
      with: "rime-ice-main/rime_ice.schema.yaml",
      type: .file,
      uncompressedSize: Int64(schemaData.count),
      provider: { position, size in
        schemaData.subdata(in: Int(position) ..< Int(position) + size)
      }
    )
    let junkData = Data("junk".utf8)
    try archive.addEntry(
      with: "__MACOSX/._rime_ice.schema.yaml",
      type: .file,
      uncompressedSize: Int64(junkData.count),
      provider: { position, size in
        junkData.subdata(in: Int(position) ..< Int(position) + size)
      }
    )

    let dstDir = tempDir.appendingPathComponent("Rime", isDirectory: true)
    try FileManager.createDirectory(override: true, dst: dstDir)

    // 先放一个已有语法模型，测试覆盖安装时保留该文件
    let existingGram = dstDir.appendingPathComponent("wanxiang-lts-zh-hans.gram")
    try Data("old-gram".utf8).write(to: existingGram)

    try await fm.extractInputSchemaArchive(zipURL, to: dstDir, replace: false)
    XCTAssertTrue(fm.fileExists(atPath: dstDir.appendingPathComponent("rime_ice.schema.yaml").path))
    XCTAssertFalse(fm.fileExists(atPath: dstDir.appendingPathComponent("rime-ice-main").path))
    XCTAssertFalse(fm.fileExists(atPath: dstDir.appendingPathComponent("__MACOSX").path))
    XCTAssertTrue(fm.fileExists(atPath: existingGram.path))

    // 替换安装应清空旧文件
    try await fm.extractInputSchemaArchive(zipURL, to: dstDir, replace: true)
    XCTAssertTrue(fm.fileExists(atPath: dstDir.appendingPathComponent("rime_ice.schema.yaml").path))
    XCTAssertFalse(fm.fileExists(atPath: existingGram.path))

    // 安装新语法模型文件
    let downloadedGram = tempDir.appendingPathComponent("download.tmp")
    try Data("new-gram".utf8).write(to: downloadedGram)
    try await fm.installGrammarModel(
      from: downloadedGram,
      into: dstDir,
      fileName: "wanxiang-lts-zh-hans.gram"
    )
    XCTAssertEqual(try String(contentsOf: existingGram, encoding: .utf8), "new-gram")
  }

  func testExtractResourceOnlyFolderArchivePreservesTopLevelDirectory() async throws {
    let fm = FileManager.default
    let dstDir = tempDir.appendingPathComponent("RimeResourceTest", isDirectory: true)
    try FileManager.createDirectory(override: true, dst: dstDir)

    // 1. 仅含 lua/ 目录的局部资源包：不应剥离 lua/
    let luaZip = tempDir.appendingPathComponent("lua-only.zip")
    let luaArchive = try Archive(url: luaZip, accessMode: .create, pathEncoding: .utf8)
    let luaData = Data("return {}\n".utf8)
    try luaArchive.addEntry(
      with: "lua/custom_filter.lua",
      type: .file,
      uncompressedSize: Int64(luaData.count),
      provider: { position, size in
        luaData.subdata(in: Int(position) ..< Int(position) + size)
      }
    )

    try await fm.extractInputSchemaArchive(luaZip, to: dstDir, replace: false)
    XCTAssertTrue(fm.fileExists(atPath: dstDir.appendingPathComponent("lua/custom_filter.lua").path))
    XCTAssertFalse(fm.fileExists(atPath: dstDir.appendingPathComponent("custom_filter.lua").path))

    // 2. 仅含 cn_dicts/ 目录（含 .dict.yaml，但不含 .schema.yaml / default.yaml）：也不应剥离 cn_dicts/
    let dictZip = tempDir.appendingPathComponent("dicts-only.zip")
    let dictArchive = try Archive(url: dictZip, accessMode: .create, pathEncoding: .utf8)
    let dictData = Data("name: custom\n".utf8)
    try dictArchive.addEntry(
      with: "cn_dicts/extra.dict.yaml",
      type: .file,
      uncompressedSize: Int64(dictData.count),
      provider: { position, size in
        dictData.subdata(in: Int(position) ..< Int(position) + size)
      }
    )

    try await fm.extractInputSchemaArchive(dictZip, to: dstDir, replace: false)
    XCTAssertTrue(fm.fileExists(atPath: dstDir.appendingPathComponent("cn_dicts/extra.dict.yaml").path))
    XCTAssertFalse(fm.fileExists(atPath: dstDir.appendingPathComponent("extra.dict.yaml").path))
  }
}
