//
//  ScreenshotWatcher.swift
//  DropBasket
//
//  Author: lalitaalaalitah
//  Website: https://www.lalitaalaalitah.com
//  GitHub Profile: https://github.com/lalitaalaalitah
//

import Foundation
import CoreServices

@MainActor
public final class ScreenshotWatcher {
    public static let shared = ScreenshotWatcher()

    public var onScreenshotDetected: ((URL) -> Void)?

    private var dirFd: Int32 = -1
    private var source: DispatchSourceFileSystemObject?
    private var debounceWorkItem: DispatchWorkItem?
    private var knownPaths: Set<String> = []
    private var watchedURL: URL?

    private static let supportedExtensions: Set<String> = [
        "png", "jpg", "jpeg", "tiff", "tif", "heic", "gif", "pdf", "mov"
    ]

    private init() {}

    public var isRunning: Bool {
        return source != nil
    }

    public static func resolvedScreenshotSourceDirectory() -> URL {
        let defaults = UserDefaults(suiteName: "com.apple.screencapture")
        if let raw = defaults?.string(forKey: "location"), !raw.isEmpty {
            let expanded = (raw as NSString).expandingTildeInPath
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: expanded, isDirectory: &isDir), isDir.boolValue {
                return URL(fileURLWithPath: expanded, isDirectory: true)
            }
        }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop", isDirectory: true)
    }

    public static func configuredScreenshotPrefix() -> String? {
        return UserDefaults(suiteName: "com.apple.screencapture")?.string(forKey: "name")
    }

    public static func isScreenshotFilename(_ filename: String, customPrefix: String? = nil) -> Bool {
        guard !filename.hasPrefix(".") else { return false }
        let ext = (filename as NSString).pathExtension.lowercased()
        guard supportedExtensions.contains(ext) else { return false }

        let lower = filename.lowercased()
        if lower.hasPrefix("screenshot ") || lower.hasPrefix("screen shot ") || lower.hasPrefix("screen recording ") {
            return true
        }
        if let prefix = customPrefix?.trimmingCharacters(in: .whitespacesAndNewlines), !prefix.isEmpty {
            if lower.hasPrefix(prefix.lowercased()) {
                return true
            }
        }
        return false
    }

    public static func isScreenshotFile(at url: URL, customPrefix: String? = nil) -> Bool {
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), !isDir.boolValue else {
            return false
        }
        let filename = url.lastPathComponent
        guard !filename.hasPrefix(".") else { return false }
        let ext = url.pathExtension.lowercased()
        guard supportedExtensions.contains(ext) else { return false }

        if isScreenshotFilename(filename, customPrefix: customPrefix) {
            return true
        }

        // Fallback: check Spotlight metadata kMDItemIsScreenCapture
        if let mdItem = MDItemCreateWithURL(kCFAllocatorDefault, url as CFURL),
           let isCapture = MDItemCopyAttribute(mdItem, "kMDItemIsScreenCapture" as CFString) as? Bool,
           isCapture {
            return true
        }
        return false
    }

    public func start() {
        stop()
        guard AppSettings.shared.watchScreenshots else { return }

        let dirURL = Self.resolvedScreenshotSourceDirectory()
        watchedURL = dirURL
        seedKnownFiles(in: dirURL)

        let fd = open(dirURL.path, O_EVTONLY)
        guard fd >= 0 else {
            print("[\(Metadata.appName)] ScreenshotWatcher failed to open \(dirURL.path)")
            return
        }
        dirFd = fd

        let src = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fd,
            eventMask: [.write, .rename],
            queue: .main
        )
        src.setEventHandler { [weak self] in
            self?.scheduleScan()
        }
        src.setCancelHandler { [weak self] in
            if let fd = self?.dirFd, fd >= 0 {
                close(fd)
                self?.dirFd = -1
            }
        }
        src.resume()
        source = src
        print("[\(Metadata.appName)] Watching screenshots in: \(dirURL.path)")
    }

    public func stop() {
        debounceWorkItem?.cancel()
        debounceWorkItem = nil
        source?.cancel()
        source = nil
        knownPaths.removeAll()
        watchedURL = nil
    }

    private func seedKnownFiles(in dirURL: URL) {
        knownPaths.removeAll()
        if let contents = try? FileManager.default.contentsOfDirectory(at: dirURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) {
            for url in contents {
                knownPaths.insert(url.standardizedFileURL.path)
            }
        }
    }

    private func scheduleScan() {
        debounceWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.scanForNewScreenshots()
        }
        debounceWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: item)
    }

    private func scanForNewScreenshots() {
        guard let dirURL = watchedURL else { return }
        guard let contents = try? FileManager.default.contentsOfDirectory(
            at: dirURL,
            includingPropertiesForKeys: [.creationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        let customPrefix = Self.configuredScreenshotPrefix()
        let currentPaths = Set(contents.map { $0.standardizedFileURL.path })

        // Prune deleted files from knownPaths
        knownPaths = knownPaths.intersection(currentPaths)

        let newURLs = contents.filter { !knownPaths.contains($0.standardizedFileURL.path) }
        for url in newURLs {
            let stdURL = url.standardizedFileURL
            knownPaths.insert(stdURL.path)
            if Self.isScreenshotFile(at: stdURL, customPrefix: customPrefix) {
                onScreenshotDetected?(stdURL)
            }
        }
    }
}
