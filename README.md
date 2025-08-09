# App Monitor - Window Screenshot Tool

A macOS CLI application written in Swift that allows you to monitor any open window and automatically capture screenshots every 2 seconds.

## Features

- 🖥️ Lists all open application windows
- 🎯 Select specific windows to monitor (including multiple windows from the same app)
- 📸 Captures screenshots every 2 seconds
- 📁 Saves screenshots to a timestamped folder on your Desktop
- 🎨 Colorful CLI interface for easy navigation
- ⚡ Native macOS performance using Swift

## Requirements

- macOS 12.0 (Monterey) or later
- Swift 5.9 or later (comes with Xcode)
- Screen Recording permission (will be prompted on first run)

## Building the Application

### Option 1: Build and Run Directly

```bash
# Navigate to the project directory
cd app-monitor  # or the folder you cloned

# Build and run in one command
swift run
```

### Option 2: Build for Release

```bash
# Build the release version (optimized)
swift build -c release

# The executable will be at:
# .build/release/AppMonitor
```

### Option 3: Install to System

```bash
# Build release version
swift build -c release

# Copy to a location in your PATH
sudo cp .build/release/AppMonitor /usr/local/bin/app-monitor

# Now you can run from anywhere:
app-monitor
```

## Usage

1. **Run the application:**
   ```bash
   swift run
   # or if installed:
   app-monitor
   ```

2. **Select a window:**
   - The app will display a numbered list of all open windows
   - Each entry shows the application name and window title
   - Type the number of the window you want to monitor
   - Press Enter

3. **Monitoring begins:**
   - Screenshots will be saved every 2 seconds
   - A new folder is created on your Desktop with timestamp
   - Each screenshot is numbered sequentially
   - The terminal shows when each screenshot is captured

4. **Stop monitoring:**
   - Press `Ctrl+C` to stop
   - The app will exit gracefully

## Permissions

On first run, macOS will ask for **Screen Recording** permission:

1. When prompted, click "Open System Preferences"
2. Go to Privacy & Security → Screen Recording
3. Enable the checkbox next to Terminal (or your terminal app)
4. Restart the terminal and run the app again

## Screenshot Storage

Screenshots are saved to:
```
~/Desktop/AppMonitor_YYYY-MM-DD_HH-mm-ss/
├── screenshot_0001_HH-mm-ss-SSS.png
├── screenshot_0002_HH-mm-ss-SSS.png
├── screenshot_0003_HH-mm-ss-SSS.png
└── ...
```

## Features in Detail

### Window Detection
- Detects all visible windows on screen
- Shows both application name and window title
- Handles multiple windows from the same application
- Automatically excludes desktop elements

### Automatic Monitoring
- Takes screenshots exactly every 2 seconds
- Continues until you stop it or the window closes
- Automatically stops if the monitored window is closed
- Numbers screenshots sequentially for easy sorting

### Error Handling
- Gracefully handles window closure during monitoring
- Validates user input for window selection
- Creates screenshot folder with unique timestamps to avoid conflicts

## Troubleshooting

**"No windows found"**
- Make sure you have at least one application window open
- Check that Screen Recording permission is granted

**"Failed to capture screenshot"**
- Ensure Screen Recording permission is enabled in System Preferences
- The window might have been minimized or closed

**Permission denied when building**
- Make sure you have write permissions in the project directory
- Try running with `sudo` if installing to system directories

## Technical Details

Built with:
- Swift 5.9
- CoreGraphics for window management
- Cocoa for image handling
- No external dependencies

The app uses native macOS APIs:
- `CGWindowListCopyWindowInfo` for window enumeration
- `CGWindowListCreateImage` for screenshot capture
- Timer-based polling for periodic captures

## License

This tool is provided as-is for personal use. Feel free to modify and extend as needed.
