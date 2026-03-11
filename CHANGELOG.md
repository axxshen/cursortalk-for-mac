# Changelog

All notable changes to CursorTalk will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] - 2026-03-03

### Changed
- **BREAKING**: Switched from MLX Whisper to SenseVoice Small
- Updated model to `iic/SenseVoiceSmall` for better multilingual support
- Language now defaults to `auto` for automatic detection
- Removed dependency on `uvx` and `wyoming-mlx-whisper`
- Created custom Wyoming server implementation for SenseVoice

### Added
- Support for Cantonese (yue) language
- Emotion detection capability (via SenseVoice)
- Better Chinese language recognition
- Works on both Apple Silicon and Intel Macs

### Improved
- Faster model loading
- Better accuracy for Asian languages
- Simplified installation process

## [0.1.0] - 2026-03-03

### Added
- Initial release
- Global hotkey support (Cmd+Shift+L)
- MLX Whisper integration via Wyoming protocol
- Audio recording from microphone
- Text insertion at cursor position
- Chinese language support by default
- Audio feedback (beeps on start/stop)
- Easy installation scripts
- Comprehensive documentation
- Troubleshooting guide
- Contributing guide

### Features
- **Audio Recording**: PyAudio-based recording with configurable sample rate
- **Speech Recognition**: Wyoming MLX Whisper server integration
- **Text Insertion**: AppleScript-based pasting with keyboard fallback
- **Hotkey Detection**: Global Cmd+Shift+L hotkey using pynput
- **Multi-language**: Support for all Whisper languages
- **Privacy**: All processing happens locally

### Scripts
- `install.sh`: One-command installation
- `start-server.sh`: Start Wyoming server
- `start-client.sh`: Start dictation client
- `quick-start.sh`: Start everything at once
- `update.sh`: Update to latest version
- `test-server.sh`: Test server connectivity

## [Unreleased]

### Planned
- GUI configuration tool
- System tray icon
- Multiple hotkey profiles
- Continuous dictation mode
- Punctuation commands
- Custom vocabulary support
- Recording visualization
