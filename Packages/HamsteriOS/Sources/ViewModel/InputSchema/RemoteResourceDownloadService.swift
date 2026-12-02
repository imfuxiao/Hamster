//
//  RemoteResourceDownloadService.swift
//  HamsteriOS
//
//  Created by morse on 2026/12/1.
//

import Foundation
import HamsterKit

/// 远程输入方案与语法模型下载结果
public struct RemoteDownloadedFile: Sendable {
  public let localURL: URL
  public let suggestedFilename: String?
}

/// 远程下载实时进度状态
public enum RemoteDownloadState: Equatable, Sendable {
  case idle
  case downloading(name: String, progress: Double?, bytesWritten: Int64, bytesExpected: Int64)
  case processing(message: String)
}

/// 远程资源下载器（支持自定义 HTTP Headers、HTTP 状态码校验、实时进度回调与线程安全取消）
public final class RemoteResourceDownloadService: NSObject, @unchecked Sendable {
  public enum DownloadError: LocalizedError, Equatable {
    case httpStatus(Int)
    case missingDownloadedFile
    case cancelled

    public var errorDescription: String? {
      switch self {
      case .httpStatus(let code):
        return "下载失败，HTTP 状态码 \(code)"
      case .missingDownloadedFile:
        return "下载文件读取失败"
      case .cancelled:
        return "已取消下载"
      }
    }
  }

  private let lock = NSLock()
  private var continuation: CheckedContinuation<RemoteDownloadedFile, Error>?
  private var onProgress: ((Double?, Int64, Int64) -> Void)?
  private var session: URLSession?
  private var downloadedFile: RemoteDownloadedFile?
  private var downloadError: Error?
  private var isCancelled = false

  public func download(
    item: RemoteResourceItem,
    onProgress: @escaping (Double?, Int64, Int64) -> Void
  ) async throws -> RemoteDownloadedFile {
    var request = URLRequest(url: item.downloadURL)
    for header in item.headers where !header.key.isEmpty {
      request.addValue(header.value, forHTTPHeaderField: header.key)
    }

    return try await withCheckedThrowingContinuation { continuation in
      let config = URLSessionConfiguration.default
      let session = URLSession(configuration: config, delegate: self, delegateQueue: nil)

      lock.lock()
      if isCancelled {
        lock.unlock()
        session.invalidateAndCancel()
        continuation.resume(throwing: DownloadError.cancelled)
        return
      }
      self.continuation = continuation
      self.onProgress = onProgress
      self.session = session
      self.downloadedFile = nil
      self.downloadError = nil
      lock.unlock()

      let task = session.downloadTask(with: request)
      task.resume()
    }
  }

  public func cancel() {
    lock.lock()
    isCancelled = true
    onProgress = nil
    let activeSession = session
    lock.unlock()

    activeSession?.invalidateAndCancel()
  }

  private func finishIfNeeded(with result: Result<RemoteDownloadedFile, Error>) {
    lock.lock()
    guard let continuation else {
      lock.unlock()
      return
    }
    self.continuation = nil
    self.onProgress = nil
    let activeSession = self.session
    self.session = nil
    lock.unlock()

    activeSession?.finishTasksAndInvalidate()
    continuation.resume(with: result)
  }
}

extension RemoteResourceDownloadService: URLSessionDownloadDelegate {
  public func urlSession(
    _ session: URLSession,
    downloadTask: URLSessionDownloadTask,
    didWriteData bytesWritten: Int64,
    totalBytesWritten: Int64,
    totalBytesExpectedToWrite: Int64
  ) {
    lock.lock()
    let cancelled = isCancelled
    let progressHandler = onProgress
    lock.unlock()

    guard !cancelled, let progressHandler else { return }

    let progress: Double?
    if totalBytesExpectedToWrite > 0 {
      progress = min(max(Double(totalBytesWritten) / Double(totalBytesExpectedToWrite), 0), 1)
    } else {
      progress = nil
    }
    progressHandler(progress, totalBytesWritten, totalBytesExpectedToWrite)
  }

  public func urlSession(
    _ session: URLSession,
    downloadTask: URLSessionDownloadTask,
    didFinishDownloadingTo location: URL
  ) {
    lock.lock()
    let cancelledBeforeMove = isCancelled
    lock.unlock()

    if cancelledBeforeMove {
      try? FileManager.default.removeItem(at: location)
      return
    }

    if let httpResponse = downloadTask.response as? HTTPURLResponse,
       !(200..<300).contains(httpResponse.statusCode)
    {
      try? FileManager.default.removeItem(at: location)
      lock.lock()
      downloadError = DownloadError.httpStatus(httpResponse.statusCode)
      lock.unlock()
      return
    }

    let fm = FileManager.default
    let stagingDir = fm.temporaryDirectory.appendingPathComponent("HamsterRemoteDownloads", isDirectory: true)
    let fileExt = location.pathExtension.isEmpty ? "tmp" : location.pathExtension
    let dstURL = stagingDir.appendingPathComponent("\(UUID().uuidString).\(fileExt)")

    do {
      try FileManager.createDirectory(override: false, dst: stagingDir)
      if fm.fileExists(atPath: dstURL.path) {
        try fm.removeItem(at: dstURL)
      }
      // URLSession 回调返回后会立即清理 location，必须同步搬移至临时目录
      try fm.moveItem(at: location, to: dstURL)

      lock.lock()
      if isCancelled {
        lock.unlock()
        try? fm.removeItem(at: dstURL)
        return
      }
      downloadedFile = RemoteDownloadedFile(
        localURL: dstURL,
        suggestedFilename: downloadTask.response?.suggestedFilename
      )
      lock.unlock()
    } catch {
      lock.lock()
      downloadError = error
      lock.unlock()
    }
  }

  public func urlSession(
    _ session: URLSession,
    task: URLSessionTask,
    didCompleteWithError error: Error?
  ) {
    lock.lock()
    let cancelled = isCancelled
    let stagedFile = downloadedFile
    let storedError = downloadError
    lock.unlock()

    if cancelled || (error as? URLError)?.code == .cancelled {
      if let stagedFile {
        try? FileManager.default.removeItem(at: stagedFile.localURL)
      }
      finishIfNeeded(with: .failure(DownloadError.cancelled))
      return
    }

    if let error {
      finishIfNeeded(with: .failure(error))
    } else if let storedError {
      finishIfNeeded(with: .failure(storedError))
    } else if let stagedFile {
      finishIfNeeded(with: .success(stagedFile))
    } else {
      finishIfNeeded(with: .failure(DownloadError.missingDownloadedFile))
    }
  }
}
