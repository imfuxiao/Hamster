//
//  OpenSourceInfo.swift
//
//
//  Created by morse on 2023/7/7.
//

import Foundation

public struct OpenSourceInfo: Hashable {
  public let name: String
  public let projectURL: String
  public let detail: String?

  public init(name: String, projectURL: String, detail: String? = nil) {
    self.name = name
    self.projectURL = projectURL
    self.detail = detail
  }

  public var displaySubtitle: String {
    guard let detail, !detail.isEmpty else {
      return projectURL
    }
    return "\(projectURL)\n\(detail)"
  }
}

public struct OpenSourceSection: Hashable {
  public let title: String?
  public let items: [OpenSourceInfo]

  public init(title: String? = nil, items: [OpenSourceInfo]) {
    self.title = title
    self.items = items
  }
}
