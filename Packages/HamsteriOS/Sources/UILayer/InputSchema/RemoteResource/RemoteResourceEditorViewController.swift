//
//  RemoteResourceEditorViewController.swift
//  HamsteriOS
//
//  Created by morse on 2026/12/1.
//

import HamsterKit
import HamsterUIKit
import ProgressHUD
import UIKit

/// 新增/编辑远程方案或语法模型下载项（支持自定义名称、URL 及 HTTP 请求头）
class RemoteResourceEditorViewController: NibLessViewController {
  private final class HeaderRowView: UIView {
    var onDelete: (() -> Void)?

    let keyField: UITextField = {
      let field = UITextField()
      field.placeholder = "Header Key"
      field.borderStyle = .roundedRect
      field.autocapitalizationType = .none
      field.autocorrectionType = .no
      field.font = .preferredFont(forTextStyle: .footnote)
      return field
    }()

    let valueField: UITextField = {
      let field = UITextField()
      field.placeholder = "Header Value"
      field.borderStyle = .roundedRect
      field.autocapitalizationType = .none
      field.autocorrectionType = .no
      field.font = .preferredFont(forTextStyle: .footnote)
      return field
    }()

    private lazy var deleteButton: UIButton = {
      let button = UIButton(type: .system)
      button.setImage(UIImage(systemName: "minus.circle.fill"), for: .normal)
      button.tintColor = .systemRed
      button.setContentHuggingPriority(.required, for: .horizontal)
      button.addAction(
        UIAction { [weak self] _ in
          self?.onDelete?()
        },
        for: .touchUpInside
      )
      return button
    }()

    var header: RemoteDownloadHTTPHeader {
      get {
        RemoteDownloadHTTPHeader(key: keyField.text ?? "", value: valueField.text ?? "")
      }
      set {
        keyField.text = newValue.key
        valueField.text = newValue.value
      }
    }

    init(header: RemoteDownloadHTTPHeader) {
      super.init(frame: .zero)
      self.header = header

      let stack = UIStackView(arrangedSubviews: [keyField, valueField, deleteButton])
      stack.axis = .horizontal
      stack.spacing = 8
      stack.alignment = .center
      stack.translatesAutoresizingMaskIntoConstraints = false
      addSubview(stack)

      NSLayoutConstraint.activate([
        stack.topAnchor.constraint(equalTo: topAnchor),
        stack.bottomAnchor.constraint(equalTo: bottomAnchor),
        stack.leadingAnchor.constraint(equalTo: leadingAnchor),
        stack.trailingAnchor.constraint(equalTo: trailingAnchor),
        keyField.widthAnchor.constraint(equalTo: valueField.widthAnchor, multiplier: 0.7),
      ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
      fatalError("init(coder:) has not been implemented")
    }
  }

  private let kind: RemoteResourceKind
  private let editingItem: RemoteResourceItem?
  private let store: RemoteResourceStore
  private let onSaved: () -> Void
  private var headerRows: [HeaderRowView] = []

  private lazy var scrollView: UIScrollView = {
    let view = UIScrollView(frame: .zero)
    view.alwaysBounceVertical = true
    view.keyboardDismissMode = .interactive
    view.translatesAutoresizingMaskIntoConstraints = false
    return view
  }()

  private lazy var contentStack: UIStackView = {
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 16
    stack.translatesAutoresizingMaskIntoConstraints = false
    return stack
  }()

  private lazy var nameLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .headline)
    label.text = kind == .inputSchema ? "方案名称" : "模型名称"
    return label
  }()

  private lazy var nameTextField: UITextField = {
    let field = UITextField()
    field.borderStyle = .roundedRect
    field.placeholder = kind == .inputSchema ? "输入方案名称，如万象拼音" : "输入语法模型名称，如万象语法模型"
    field.clearButtonMode = .whileEditing
    return field
  }()

  private lazy var urlLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .headline)
    label.text = "下载地址"
    return label
  }()

  private lazy var urlTextField: UITextField = {
    let field = UITextField()
    field.borderStyle = .roundedRect
    field.placeholder = "https://..."
    field.keyboardType = .URL
    field.autocapitalizationType = .none
    field.autocorrectionType = .no
    field.clearButtonMode = .whileEditing
    return field
  }()

  private lazy var headersTitleLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .headline)
    label.text = "HTTP 请求头（可选）"
    return label
  }()

  private lazy var headersStackView: UIStackView = {
    let stack = UIStackView()
    stack.axis = .vertical
    stack.spacing = 10
    return stack
  }()

  private lazy var addHeaderButton: UIButton = {
    var config = UIButton.Configuration.plain()
    config.image = UIImage(systemName: "plus.circle")
    config.title = "添加请求头"
    config.imagePadding = 6
    config.contentInsets = .zero
    let button = UIButton(configuration: config)
    button.contentHorizontalAlignment = .leading
    button.addAction(
      UIAction { [weak self] _ in
        self?.addHeaderRow()
      },
      for: .touchUpInside
    )
    return button
  }()

  private lazy var saveButton: UIButton = {
    var config = UIButton.Configuration.filled()
    config.cornerStyle = .capsule
    config.title = "保存"
    config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 20)
    let button = UIButton(configuration: config)
    button.addAction(
      UIAction { [weak self] _ in
        self?.saveTapped()
      },
      for: .touchUpInside
    )
    return button
  }()

  init(
    kind: RemoteResourceKind,
    item: RemoteResourceItem?,
    store: RemoteResourceStore = .shared,
    onSaved: @escaping () -> Void
  ) {
    self.kind = kind
    self.editingItem = item
    self.store = store
    self.onSaved = onSaved
    super.init()
  }

  override func loadView() {
    let container = UIView(frame: .zero)
    container.backgroundColor = .systemBackground

    container.addSubview(scrollView)
    scrollView.addSubview(contentStack)

    let nameGroup = makeFieldGroup(label: nameLabel, field: nameTextField)
    let urlGroup = makeFieldGroup(label: urlLabel, field: urlTextField)

    contentStack.addArrangedSubview(nameGroup)
    contentStack.addArrangedSubview(urlGroup)
    contentStack.addArrangedSubview(headersTitleLabel)
    contentStack.addArrangedSubview(headersStackView)
    contentStack.addArrangedSubview(addHeaderButton)
    contentStack.addArrangedSubview(saveButton)

    NSLayoutConstraint.activate([
      scrollView.topAnchor.constraint(equalTo: container.safeAreaLayoutGuide.topAnchor),
      scrollView.leadingAnchor.constraint(equalTo: container.safeAreaLayoutGuide.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: container.safeAreaLayoutGuide.trailingAnchor),
      scrollView.bottomAnchor.constraint(equalTo: container.keyboardLayoutGuide.topAnchor),

      contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
      contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
      contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
      contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
    ])

    let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
    tapGesture.cancelsTouchesInView = false
    container.addGestureRecognizer(tapGesture)

    view = container
  }

  override func viewDidLoad() {
    super.viewDidLoad()

    let isEditing = editingItem != nil
    switch kind {
    case .inputSchema:
      title = isEditing ? "编辑方案源" : "添加方案源"
    case .grammarModel:
      title = isEditing ? "编辑语法模型" : "添加语法模型"
    }

    if let item = editingItem {
      nameTextField.text = item.name
      urlTextField.text = item.downloadURL.absoluteString
      for header in item.headers {
        addHeaderRow(header)
      }
    }
  }

  private func makeFieldGroup(label: UILabel, field: UITextField) -> UIStackView {
    let stack = UIStackView(arrangedSubviews: [label, field])
    stack.axis = .vertical
    stack.spacing = 8
    return stack
  }

  private func addHeaderRow(_ header: RemoteDownloadHTTPHeader = .init(key: "", value: "")) {
    let row = HeaderRowView(header: header)
    row.onDelete = { [weak self, weak row] in
      guard let self, let row else { return }
      self.headerRows.removeAll { $0 === row }
      self.headersStackView.removeArrangedSubview(row)
      row.removeFromSuperview()
    }
    headerRows.append(row)
    headersStackView.addArrangedSubview(row)
  }

  @objc private func dismissKeyboard() {
    view.endEditing(true)
  }

  private func saveTapped() {
    dismissKeyboard()
    let name = nameTextField.text ?? ""
    let url = urlTextField.text ?? ""
    let headers = headerRows.map(\.header)

    do {
      try store.save(
        id: editingItem?.id,
        kind: kind,
        name: name,
        downloadURL: url,
        headers: headers
      )
      onSaved()
      navigationController?.popViewController(animated: true)
    } catch {
      ProgressHUD.banner(kind.displayTitle, error.localizedDescription, delay: 3)
    }
  }
}
