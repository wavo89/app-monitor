import Foundation
import Cocoa
import CoreGraphics

// ANSI color codes for better terminal output
struct Colors {
    static let reset = "\u{001B}[0m"
    static let green = "\u{001B}[32m"
    static let blue = "\u{001B}[34m"
    static let yellow = "\u{001B}[33m"
    static let red = "\u{001B}[31m"
    static let cyan = "\u{001B}[36m"
}

// Window information structure
struct WindowInfo {
    let windowID: CGWindowID
    let appName: String
    let windowTitle: String
    let bounds: CGRect
}

// Function to get list of all windows
func getAllWindows() -> [WindowInfo] {
    var windows: [WindowInfo] = []
    
    // Get window list
    let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
    guard let windowList = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
        return windows
    }
    
    for windowInfo in windowList {
        // Skip windows without proper information
        guard let windowID = windowInfo[kCGWindowNumber as String] as? CGWindowID,
              let ownerName = windowInfo[kCGWindowOwnerName as String] as? String,
              let boundsDict = windowInfo[kCGWindowBounds as String] as? [String: Any],
              let x = boundsDict["X"] as? CGFloat,
              let y = boundsDict["Y"] as? CGFloat,
              let width = boundsDict["Width"] as? CGFloat,
              let height = boundsDict["Height"] as? CGFloat else {
            continue
        }
        
        // Skip windows with zero size
        if width <= 0 || height <= 0 {
            continue
        }
        
        // Get window title if available
        let windowTitle = windowInfo[kCGWindowName as String] as? String ?? "Untitled"
        
        let bounds = CGRect(x: x, y: y, width: width, height: height)
        windows.append(WindowInfo(windowID: windowID, appName: ownerName, windowTitle: windowTitle, bounds: bounds))
    }
    
    return windows
}

// Function to display windows and get user selection
func selectWindow() -> WindowInfo? {
    let windows = getAllWindows()
    
    if windows.isEmpty {
        print("\(Colors.red)No windows found.\(Colors.reset)")
        return nil
    }
    
    print("\n\(Colors.cyan)═══════════════════════════════════════════════════════\(Colors.reset)")
    print("\(Colors.green)Available Windows:\(Colors.reset)")
    print("\(Colors.cyan)═══════════════════════════════════════════════════════\(Colors.reset)")
    
    for (index, window) in windows.enumerated() {
        let number = String(format: "%2d", index + 1)
        let appName = window.appName.padding(toLength: 20, withPad: " ", startingAt: 0)
        let title = window.windowTitle.count > 40 ? 
            String(window.windowTitle.prefix(37)) + "..." : 
            window.windowTitle
        
        print("\(Colors.yellow)[\(number)]\(Colors.reset) \(Colors.blue)\(appName)\(Colors.reset) │ \(title)")
    }
    
    print("\(Colors.cyan)═══════════════════════════════════════════════════════\(Colors.reset)")
    print("\n\(Colors.green)Enter the number of the window to monitor (or 'q' to quit):\(Colors.reset) ", terminator: "")
    
    guard let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines) else {
        return nil
    }
    
    if input.lowercased() == "q" {
        return nil
    }
    
    guard let selection = Int(input), selection > 0, selection <= windows.count else {
        print("\(Colors.red)Invalid selection. Please try again.\(Colors.reset)")
        return selectWindow()
    }
    
    return windows[selection - 1]
}

// Function to create screenshot folder
func createScreenshotFolder() -> URL? {
    let desktopURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first!
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
    let folderName = "AppMonitor_\(dateFormatter.string(from: Date()))"
    let folderURL = desktopURL.appendingPathComponent(folderName)
    
    do {
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true, attributes: nil)
        return folderURL
    } catch {
        print("\(Colors.red)Failed to create screenshot folder: \(error)\(Colors.reset)")
        return nil
    }
}

// Function to capture window screenshot
func captureWindowScreenshot(windowID: CGWindowID, saveTo folderURL: URL, count: Int) -> Bool {
    // Create CGImage from window
    guard let image = CGWindowListCreateImage(.null, 
                                             .optionIncludingWindow, 
                                             windowID, 
                                             [.boundsIgnoreFraming, .nominalResolution]) else {
        return false
    }
    
    // Create NSImage from CGImage
    let nsImage = NSImage(cgImage: image, size: NSSize(width: image.width, height: image.height))
    
    // Convert to PNG data
    guard let tiffData = nsImage.tiffRepresentation,
          let bitmapImage = NSBitmapImageRep(data: tiffData),
          let pngData = bitmapImage.representation(using: .png, properties: [:]) else {
        return false
    }
    
    // Save to file
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "HH-mm-ss-SSS"
    let filename = "screenshot_\(String(format: "%04d", count))_\(dateFormatter.string(from: Date())).png"
    let fileURL = folderURL.appendingPathComponent(filename)
    
    do {
        try pngData.write(to: fileURL)
        return true
    } catch {
        print("\(Colors.red)Failed to save screenshot: \(error)\(Colors.reset)")
        return false
    }
}

// Function to check if window still exists
func windowExists(windowID: CGWindowID) -> Bool {
    let windows = getAllWindows()
    return windows.contains { $0.windowID == windowID }
}

// Main monitoring function
func startMonitoring(window: WindowInfo, folderURL: URL) {
    print("\n\(Colors.green)✓ Monitoring started for:\(Colors.reset) \(Colors.blue)\(window.appName)\(Colors.reset) - \(window.windowTitle)")
    print("\(Colors.green)✓ Screenshots saving to:\(Colors.reset) \(folderURL.path)")
    print("\(Colors.yellow)Press Ctrl+C to stop monitoring\(Colors.reset)\n")
    
    var screenshotCount = 0
    _ = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
        // Check if window still exists
        if !windowExists(windowID: window.windowID) {
            print("\n\(Colors.red)Window closed or no longer available. Stopping monitoring.\(Colors.reset)")
            exit(0)
        }
        
        screenshotCount += 1
        if captureWindowScreenshot(windowID: window.windowID, saveTo: folderURL, count: screenshotCount) {
            print("\(Colors.green)📸\(Colors.reset) Screenshot #\(screenshotCount) saved at \(Date())")
        } else {
            print("\(Colors.red)❌ Failed to capture screenshot #\(screenshotCount)\(Colors.reset)")
        }
    }
    
    // Take first screenshot immediately
    screenshotCount += 1
    if captureWindowScreenshot(windowID: window.windowID, saveTo: folderURL, count: screenshotCount) {
        print("\(Colors.green)📸\(Colors.reset) Screenshot #\(screenshotCount) saved at \(Date())")
    }
    
    // Keep the run loop alive
    RunLoop.current.run()
}

// Handle Ctrl+C gracefully
signal(SIGINT) { _ in
    print("\n\n\(Colors.yellow)Monitoring stopped by user.\(Colors.reset)")
    exit(0)
}

// Main execution
print("\(Colors.cyan)╔══════════════════════════════════════════════════════╗\(Colors.reset)")
print("\(Colors.cyan)║            \(Colors.green)App Monitor - Window Screenshot Tool\(Colors.cyan)      ║\(Colors.reset)")
print("\(Colors.cyan)╚══════════════════════════════════════════════════════╝\(Colors.reset)")

// Select window
guard let selectedWindow = selectWindow() else {
    print("\(Colors.yellow)No window selected. Exiting.\(Colors.reset)")
    exit(0)
}

// Create screenshot folder
guard let folderURL = createScreenshotFolder() else {
    print("\(Colors.red)Failed to create screenshot folder. Exiting.\(Colors.reset)")
    exit(1)
}

// Start monitoring
startMonitoring(window: selectedWindow, folderURL: folderURL)
