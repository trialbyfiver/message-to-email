# Msg → Email

An iOS app that uses Claude AI to turn your iMessage conversations into professional emails.

## How it works

1. In the iOS **Messages app**, long-press a message bubble → tap **More** → select the messages you want → tap **Copy**
2. Open **Msg → Email**, paste the messages, enter the contact's name
3. Tap **Generate Email** — Claude composes a professional email from the conversation
4. Copy or share the result

## Setup

### Requirements

- Xcode 15+
- iOS 16+ device or simulator
- [Anthropic API key](https://console.anthropic.com)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

### Build

```bash
git clone https://github.com/YOUR_USERNAME/message-to-email
cd message-to-email
xcodegen generate
open MessageToEmail.xcodeproj
```

Then in Xcode: select your device target → **Run** (⌘R).

### API Key

On first launch, tap **⚙ Settings** and enter your Anthropic API key. It is stored securely in the iOS Keychain and never leaves your device.

## Project structure

```
MessageToEmail/
├── MessageToEmailApp.swift   # App entry point
├── ContentView.swift         # Main paste + generate UI
├── EmailResultView.swift     # Generated email display
├── SettingsView.swift        # API key management
├── AnthropicClient.swift     # Claude API (claude-opus-4-6)
└── KeychainStorage.swift     # Secure API key storage
project.yml                   # XcodeGen project definition
```

## Notes

- iOS sandboxing prevents apps from reading the Messages database directly. This app uses text you copy from the Messages app.
- The API key is stored in the iOS Keychain and is never transmitted anywhere except Anthropic's API.
- Uses `claude-opus-4-6` with adaptive thinking for best email quality.
