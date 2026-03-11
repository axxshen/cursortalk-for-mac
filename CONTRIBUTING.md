# Contributing to CursorTalk

Thank you for your interest in contributing! This project is designed to be easy to understand, modify, and extend.

## 🎯 Project Goals

- **Easy to install**: Minimal dependencies, clear setup process
- **Easy to use**: Simple hotkey-based interface
- **Easy to understand**: Clear code structure, well-commented
- **Easy to extend**: Modular architecture, configurable
- **Privacy-focused**: All processing happens locally

## 🏗️ Architecture Overview

### Components

1. **Audio Recorder** (`audio.py`)
   - Captures microphone input
   - Converts to WAV format
   - Runs in a separate thread

2. **Wyoming Client** (`wyoming_client.py`)
   - Communicates with Wyoming server
   - Sends audio for transcription
   - Returns text results

3. **SenseVoice Server** (`sensevoice_server.py`)
   - Custom Wyoming server implementation
   - Uses FunASR and SenseVoice for transcription
   - Handles Wyoming protocol events

3. **Text Inserter** (`inserter.py`)
   - Inserts text at cursor position
   - Uses AppleScript for pasting
   - Falls back to character-by-character typing

4. **Main Client** (`client.py`)
   - Listens for global hotkey
   - Orchestrates recording and transcription
   - Provides user feedback

5. **Configuration** (`config.py`)
   - Centralized settings
   - Easy to modify

### Data Flow

```
User presses Cmd+Shift+L
    ↓
Client starts AudioRecorder
    ↓
AudioRecorder captures audio
    ↓
User presses Cmd+Shift+L again
    ↓
AudioRecorder stops, returns WAV data
    ↓
WyomingClient sends to server
    ↓
SenseVoice Server transcribes audio
    ↓
Client receives text
    ↓
TextInserter pastes at cursor
```

## 🛠️ Development Setup

1. **Fork and clone the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/cursortalk.git
   cd cursortalk
   ```

2. **Run installation**
   ```bash
   ./scripts/install.sh
   ```

3. **Make your changes**

4. **Test your changes**
   ```bash
   ./scripts/quick-start.sh
   ```

## 📝 Coding Guidelines

### Style
- Follow PEP 8 for Python code
- Use meaningful variable and function names
- Add docstrings to classes and functions
- Keep functions focused and small

### Example
```python
def transcribe_audio(self, audio_data: bytes) -> str:
    """Transcribe audio data to text.
    
    Args:
        audio_data: WAV format audio bytes
        
    Returns:
        Transcribed text, or empty string if transcription fails
    """
    # Implementation...
```

### Comments
- Explain *why*, not *what*
- Add comments for complex logic
- Keep comments up-to-date

## 🧪 Testing

Before submitting:

1. Test basic functionality:
   - Does hotkey work?
   - Does recording start/stop?
   - Does transcription work?
   - Does text insert correctly?

2. Test edge cases:
   - Very short recordings
   - Very long recordings
   - Background noise
   - Different applications

3. Test on clean install:
   ```bash
   rm -rf venv
   ./scripts/install.sh
   ./scripts/quick-start.sh
   ```

## 🎁 Types of Contributions

### Bug Fixes
- Check existing issues first
- Include steps to reproduce
- Test your fix thoroughly

### New Features
- Open an issue to discuss first
- Keep changes focused
- Update documentation
- Add configuration options when appropriate

### Documentation
- Fix typos and unclear explanations
- Add examples
- Improve README
- Add troubleshooting tips

### Performance
- Profile before optimizing
- Measure improvements
- Don't sacrifice readability without good reason

## 📋 Pull Request Process

1. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes**
   - Write clean, documented code
   - Test thoroughly
   - Update README if needed

3. **Commit with clear messages**
   ```bash
   git commit -m "Add support for custom hotkeys"
   ```

4. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

5. **Open a Pull Request**
   - Describe what you changed and why
   - Link any related issues
   - Include screenshots if UI changes

## 💡 Ideas for Contributions

### Easy
- Add more sound options for feedback
- Improve error messages
- Add more configuration options
- Better logging

### Medium
- Support for different hotkeys
- GUI for configuration
- System tray icon
- Recording visualization

### Advanced
- Support for continuous dictation
- Punctuation commands ("period", "comma")
- Custom vocabulary
- Multiple language switching

## 🐛 Reporting Bugs

Include:
- macOS version
- Python version
- Steps to reproduce
- Expected vs actual behavior
- Error messages (full output)
- Screenshots if applicable

## 💬 Questions?

- Open an issue for discussion
- Tag it with `question` label

## 📜 License

By contributing, you agree that your contributions will be licensed under the MIT License.

## 🙏 Thank You!

Every contribution helps make CursorTalk better for everyone!
