//
//  RemoteResourceItem.swift
//  HamsterKit
//
//  Created by morse on 2026/12/1.
//

import Foundation

/// 远程下载请求附带的自定义 HTTP Header
public struct RemoteDownloadHTTPHeader: Codable, Hashable, Sendable {
  public var key: String
  public var value: String

  public init(key: String, value: String) {
    self.key = key
    self.value = value
  }
}

/// 远程下载资源类型
public enum RemoteResourceKind: String, Codable, Hashable, Sendable {
  case inputSchema
  case grammarModel

  public var displayTitle: String {
    switch self {
    case .inputSchema:
      return "输入方案"
    case .grammarModel:
      return "语法模型"
    }
  }
}

/// 远程下载项（输入方案或语法模型）
public struct RemoteResourceItem: Codable, Hashable, Identifiable, Sendable {
  public var id: UUID
  public var name: String
  public var downloadURL: URL
  public var date: Date
  public var headers: [RemoteDownloadHTTPHeader]
  public var license: String?

  public init(
    id: UUID = UUID(),
    name: String,
    downloadURL: URL,
    date: Date = Date(),
    headers: [RemoteDownloadHTTPHeader] = [],
    license: String? = nil
  ) {
    self.id = id
    self.name = name
    self.downloadURL = downloadURL
    self.date = date
    self.headers = headers
    self.license = license
  }
}

public extension RemoteResourceItem {
  struct Seed: Hashable, Sendable {
    public let name: String
    public let downloadURL: URL
    public let license: String?

    public init(name: String, downloadURL: URL, license: String? = nil) {
      self.name = name
      self.downloadURL = downloadURL
      self.license = license
    }
  }

  /// 预置远程输入方案下载源（国内源在前、国外源居中，并保留 GPL-3.0 雾凇拼音按需远程下载）
  static let builtInInputSchemaSeeds: [Seed] = [
    Seed(
      name: "万象Pure（国内）",
      downloadURL: URL(
        string: "https://cnb.cool/amzxyz/rime-wanxiang/-/releases/download/v1.0.0/rime-wanxiang-pure.zip"
      )!,
      license: "CC BY 4.0"
    ),
    Seed(
      name: "万象Pure（国外）",
      downloadURL: URL(
        string: "https://github.com/amzxyz/rime-wanxiang/releases/latest/download/rime-wanxiang-pure.zip"
      )!,
      license: "CC BY 4.0"
    ),
    Seed(
      name: "雾凇拼音",
      downloadURL: URL(
        string: "https://codeload.github.com/iDvel/rime-ice/zip/refs/heads/main"
      )!,
      license: "GPL-3.0"
    ),
  ]

  /// 预置语法模型下载源（按展示顺序排列：国内源在前，国外源在后）
  static let builtInGrammarModelSeeds: [Seed] = [
    Seed(
      name: "万象语法模型（国内）",
      downloadURL: URL(
        string: "https://cnb.cool/amzxyz/rime-wanxiang/-/releases/download/model/wanxiang-lts-zh-hans.gram"
      )!,
      license: "CC BY 4.0"
    ),
    Seed(
      name: "万象语法模型（国外）",
      downloadURL: URL(
        string: "https://github.com/amzxyz/RIME-LMDG/releases/download/LTS/wanxiang-lts-zh-hans.gram"
      )!,
      license: "CC BY 4.0"
    ),
  ]

  static func builtInSeeds(for kind: RemoteResourceKind) -> [Seed] {
    switch kind {
    case .inputSchema:
      return builtInInputSchemaSeeds
    case .grammarModel:
      return builtInGrammarModelSeeds
    }
  }
}

/// 语法模型文件名解析工具
public enum RemoteGrammarModelFileNameResolver {
  public static func preferredFileName(from url: URL) -> String {
    let candidate = FileManager.sanitizeFileName(url.lastPathComponent)
    guard !candidate.isEmpty, candidate != "/", candidate.contains(".") else { return "" }
    return candidate
  }

  public static func resolvedFileName(
    preferredFileName: String,
    suggestedFilename: String?,
    fallbackName: String
  ) -> String {
    let preferred = FileManager.sanitizeFileName(preferredFileName)
    if !preferred.isEmpty { return preferred }

    if let suggestedFilename {
      let suggested = FileManager.sanitizeFileName(suggestedFilename)
      if !suggested.isEmpty, suggested != "Unknown" { return suggested }
    }

    let fallback = FileManager.sanitizeFileName(fallbackName)
    if fallback.isEmpty { return "model.gram" }
    return fallback.contains(".") ? fallback : "\(fallback).gram"
  }
}

/// 远程方案与语法模型下载列表持久化存储（首次幂等预置默认源，用户编辑或删除后不再重复写入）
public final class RemoteResourceStore {
  public enum ValidationError: LocalizedError, Equatable {
    case emptyName(RemoteResourceKind)
    case emptyDownloadURL(RemoteResourceKind)
    case invalidDownloadURL(RemoteResourceKind)
    case duplicateName(RemoteResourceKind)
    case nonASCIIHeaderValue

    public var errorDescription: String? {
      switch self {
      case .emptyName(.inputSchema):
        return "请填写输入方案名称"
      case .emptyName(.grammarModel):
        return "请填写模型名称"
      case .emptyDownloadURL(.inputSchema):
        return "请填写输入方案下载地址"
      case .emptyDownloadURL(.grammarModel):
        return "请填写模型下载地址"
      case .invalidDownloadURL(.inputSchema):
        return "输入方案下载地址格式不正确（仅支持 http/https）"
      case .invalidDownloadURL(.grammarModel):
        return "模型下载地址格式不正确（仅支持 http/https）"
      case .duplicateName(.inputSchema):
        return "方案名称重复"
      case .duplicateName(.grammarModel):
        return "模型名称重复"
      case .nonASCIIHeaderValue:
        return "请求头的值不能包含非 ASCII 字符"
      }
    }
  }

  public static let shared = RemoteResourceStore()

  private let userDefaults: UserDefaults
  private let encoder = JSONEncoder()
  private let decoder = JSONDecoder()

  private static let urlRegex = try! NSRegularExpression(
    pattern: "^(http|https)://[a-zA-Z0-9\\-._~:/?#\\[\\]@!$&'()*+,;=%]+$",
    options: []
  )

  public init(userDefaults: UserDefaults = .standard) {
    self.userDefaults = userDefaults
  }

  private func storageKey(for kind: RemoteResourceKind) -> String {
    switch kind {
    case .inputSchema:
      return "com.ihsiao.hamster.remoteInputSchemas.items.v1"
    case .grammarModel:
      return "com.ihsiao.hamster.remoteGrammarModels.items.v1"
    }
  }

  private func seededFlagKey(for kind: RemoteResourceKind) -> String {
    switch kind {
    case .inputSchema:
      return "com.ihsiao.hamster.remoteInputSchemas.seeded.v1"
    case .grammarModel:
      return "com.ihsiao.hamster.remoteGrammarModels.seeded.v1"
    }
  }

  /// 确保首次或升级后幂等写入默认预置下载项
  public func seedDefaultsIfNeeded(for kind: RemoteResourceKind) {
    let flagKey = seededFlagKey(for: kind)
    guard !userDefaults.bool(forKey: flagKey) else { return }

    var current = loadRawItems(for: kind)
    let existingNames = Set(current.map(\.name))
    let existingURLs = Set(current.map(\.downloadURL))

    let now = Date()
    let seeds = RemoteResourceItem.builtInSeeds(for: kind)
    for (index, seed) in seeds.enumerated() {
      guard !existingNames.contains(seed.name), !existingURLs.contains(seed.downloadURL) else {
        continue
      }
      current.append(
        RemoteResourceItem(
          name: seed.name,
          downloadURL: seed.downloadURL,
          // 按 date 降序展示，保持 seeds 声明顺序
          date: now.addingTimeInterval(TimeInterval(seeds.count - index)),
          headers: [],
          license: seed.license
        )
      )
    }

    persistRawItems(current, for: kind)
    userDefaults.set(true, forKey: flagKey)
  }

  /// 获取按时间降序排列的远程资源列表
  public func items(for kind: RemoteResourceKind) -> [RemoteResourceItem] {
    seedDefaultsIfNeeded(for: kind)
    return loadRawItems(for: kind).sorted { $0.date > $1.date }
  }

  /// 新增或更新远程资源项
  @discardableResult
  public func save(
    id: UUID? = nil,
    kind: RemoteResourceKind,
    name rawName: String,
    downloadURL rawURL: String,
    headers rawHeaders: [RemoteDownloadHTTPHeader] = [],
    license: String? = nil
  ) throws -> RemoteResourceItem {
    seedDefaultsIfNeeded(for: kind)

    let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !name.isEmpty else {
      throw ValidationError.emptyName(kind)
    }

    let urlString = rawURL.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !urlString.isEmpty else {
      throw ValidationError.emptyDownloadURL(kind)
    }

    let range = NSRange(location: 0, length: urlString.utf16.count)
    guard Self.urlRegex.firstMatch(in: urlString, options: [], range: range) != nil,
          let parsedURL = URL(string: urlString)
    else {
      throw ValidationError.invalidDownloadURL(kind)
    }

    var current = loadRawItems(for: kind)
    if current.contains(where: { $0.name == name && $0.id != id }) {
      throw ValidationError.duplicateName(kind)
    }

    let cleanedHeaders = rawHeaders.compactMap { header -> RemoteDownloadHTTPHeader? in
      let key = header.key.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !key.isEmpty else { return nil }
      return RemoteDownloadHTTPHeader(key: key, value: header.value)
    }
    if cleanedHeaders.contains(where: { !$0.value.canBeConverted(to: .ascii) }) {
      throw ValidationError.nonASCIIHeaderValue
    }

    let resolvedLicense: String?
    if let license {
      let trimmed = license.trimmingCharacters(in: .whitespacesAndNewlines)
      resolvedLicense = trimmed.isEmpty ? nil : trimmed
    } else if let id, let existing = current.first(where: { $0.id == id }) {
      resolvedLicense = existing.license
    } else {
      resolvedLicense = nil
    }

    let item = RemoteResourceItem(
      id: id ?? UUID(),
      name: name,
      downloadURL: parsedURL,
      date: Date(),
      headers: cleanedHeaders,
      license: resolvedLicense
    )

    if let index = current.firstIndex(where: { $0.id == item.id }) {
      current[index] = item
    } else {
      current.append(item)
    }

    persistRawItems(current, for: kind)
    return item
  }

  /// 删除指定远程资源项
  public func delete(id: UUID, kind: RemoteResourceKind) {
    seedDefaultsIfNeeded(for: kind)
    var current = loadRawItems(for: kind)
    current.removeAll { $0.id == id }
    persistRawItems(current, for: kind)
  }

  private func loadRawItems(for kind: RemoteResourceKind) -> [RemoteResourceItem] {
    guard let data = userDefaults.data(forKey: storageKey(for: kind)) else {
      return []
    }
    return (try? decoder.decode([RemoteResourceItem].self, from: data)) ?? []
  }

  private func persistRawItems(_ items: [RemoteResourceItem], for kind: RemoteResourceKind) {
    guard let data = try? encoder.encode(items) else { return }
    userDefaults.set(data, forKey: storageKey(for: kind))
  }
}
