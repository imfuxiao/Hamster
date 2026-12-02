import Foundation
import HamsterKit
import XCTest
import ZIPFoundation

@testable import RimeKit

final class RimeKitTests: XCTestCase {
  func testWanxiangMiniDeploymentAndInput() throws {
    let repoRoot = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent() // RimeKitTests
      .deletingLastPathComponent() // Tests
      .deletingLastPathComponent() // RimeKit
      .deletingLastPathComponent() // Packages
      .deletingLastPathComponent() // Hamster

    let sharedZip = repoRoot.appendingPathComponent("Resources/SharedSupport/SharedSupport.zip")
    let schemaZip = repoRoot.appendingPathComponent("Resources/SharedSupport/wanxiang-mini.zip")

    try XCTSkipUnless(
      FileManager.default.fileExists(atPath: sharedZip.path)
        && FileManager.default.fileExists(atPath: schemaZip.path),
      "Run `make schema` first to generate SharedSupport.zip and wanxiang-mini.zip"
    )

    let workDir = FileManager.default.temporaryDirectory
      .appendingPathComponent("RimeKitWanxiangTest-\(UUID().uuidString)", isDirectory: true)
    let sharedDir = workDir.appendingPathComponent("SharedSupport", isDirectory: true)
    let userDir = workDir.appendingPathComponent("Rime", isDirectory: true)
    try FileManager.createDirectory(override: true, dst: sharedDir)
    try FileManager.createDirectory(override: true, dst: userDir)
    defer {
      Rime.shared.shutdown()
      try? FileManager.default.removeItem(at: workDir)
    }

    try FileManager.default.unzipItem(at: sharedZip, to: sharedDir, pathEncoding: .utf8)
    try FileManager.default.unzipItem(at: schemaZip, to: userDir, pathEncoding: .utf8)

    let traits = Rime.createTraits(sharedSupportDir: sharedDir.path, userDataDir: userDir.path)
    Rime.shared.start(traits, maintenance: true, fullCheck: true)

    let schemas = Rime.shared.getSchemas()
    print("[WanxiangTest] deployed schemas (\(schemas.count)): \(schemas.map { "\($0.schemaId):\($0.schemaName)" })")
    XCTAssertFalse(schemas.isEmpty, "Expected deployed schemas to be non-empty")
    XCTAssertTrue(schemas.contains(where: { $0.schemaId == "wanxiang" }), "Expected wanxiang schema to be deployed")

    // Test wanxiang pinyin input
    XCTAssertTrue(Rime.shared.setSchema("wanxiang"))
    for ch in "nihao" {
      _ = Rime.shared.inputKey(String(ch))
    }
    let wanxiangCandidates = Rime.shared.candidateListWithIndex(index: 0, andCount: 5)
    print("[WanxiangTest] wanxiang 'nihao' candidates: \(wanxiangCandidates.map(\.text))")
    XCTAssertFalse(wanxiangCandidates.isEmpty, "Expected candidates for 'nihao'")
    XCTAssertTrue(wanxiangCandidates.contains(where: { $0.text == "你好" }), "Expected '你好' in candidates")
    Rime.shared.cleanComposition()

    // Test s2t option toggle (simplified -> traditional)
    Rime.shared.setSimplifiedChineseMode(key: "s2t", value: true)
    for ch in "zhongguo" {
      _ = Rime.shared.inputKey(String(ch))
    }
    let tradCandidates = Rime.shared.candidateListWithIndex(index: 0, andCount: 5)
    print("[WanxiangTest] wanxiang s2t=true 'zhongguo' candidates: \(tradCandidates.map(\.text))")
    XCTAssertTrue(tradCandidates.contains(where: { $0.text == "中國" }), "Expected '中國' when s2t is enabled")
    Rime.shared.cleanComposition()
    Rime.shared.setSimplifiedChineseMode(key: "s2t", value: false)

    // Test Lua translator (super_calculator: V1+2)
    for ch in "V1+2" {
      _ = Rime.shared.inputKey(String(ch))
    }
    let calcCandidates = Rime.shared.candidateListWithIndex(index: 0, andCount: 5)
    print("[WanxiangTest] wanxiang lua calc 'V1+2' candidates: \(calcCandidates.map(\.text))")
    Rime.shared.cleanComposition()

    // Test t9 schema if present
    if schemas.contains(where: { $0.schemaId == "t9" }) {
      let selectedT9 = Rime.shared.setSchema("t9")
      for ch in "64426" {
        _ = Rime.shared.inputKey(String(ch))
      }
      let t9Candidates = Rime.shared.candidateListWithIndex(index: 0, andCount: 5)
      print("[WanxiangTest] t9 selected=\(selectedT9), '64426' candidates: \(t9Candidates.map(\.text))")
      Rime.shared.cleanComposition()
    }
  }
}
