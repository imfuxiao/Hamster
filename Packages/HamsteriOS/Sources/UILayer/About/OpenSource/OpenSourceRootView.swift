//
//  OpenSourceRootView.swift
//
//
//  Created by morse on 2023/7/7.
//

import HamsterUIKit
import UIKit

class OpenSourceRootView: NibLessView {
  private let openSourceViewModel: OpenSourceViewModel

  init(frame: CGRect = .zero, openSourceViewModel: OpenSourceViewModel) {
    self.openSourceViewModel = openSourceViewModel
    super.init(frame: frame)

    constructViewHierarchy()
    activateViewConstraints()
  }

  let tableView: UITableView = {
    let tableView = UITableView(frame: .zero, style: .insetGrouped)
    tableView.register(OpenSourceTableViewCell.self, forCellReuseIdentifier: OpenSourceTableViewCell.identifier)
    return tableView
  }()

  override func constructViewHierarchy() {
    addSubview(tableView)
    tableView.delegate = self
    tableView.dataSource = self
  }

  override func activateViewConstraints() {
    tableView.fillSuperview()
  }
}

extension OpenSourceRootView: UITableViewDataSource {
  func numberOfSections(in tableView: UITableView) -> Int {
    openSourceViewModel.sections.count
  }

  func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
    openSourceViewModel.sections[section].title
  }

  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    openSourceViewModel.sections[section].items.count
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: OpenSourceTableViewCell.identifier, for: indexPath)

    if let cell = cell as? OpenSourceTableViewCell {
      cell.openSourceInfo = openSourceViewModel.sections[indexPath.section].items[indexPath.row]
    }

    return cell
  }
}

extension OpenSourceRootView: UITableViewDelegate {
  func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    tableView.deselectRow(at: indexPath, animated: true)
    let openSourceInfo = openSourceViewModel.sections[indexPath.section].items[indexPath.row]
    if let url = URL(string: openSourceInfo.projectURL) {
      UIApplication.shared.open(url)
    }
  }
}
