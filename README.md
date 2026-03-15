# CursorTalk

This repository contains the current open-source, free-beta version of
CursorTalk for macOS.

## Main App

The macOS application lives in:

- [cursortalk-macos](/Users/aoshen/Documents/01_Projects/axxshen/cursortalk/cursortalk-macos)

That folder contains:

- the native Swift sources
- bundled local model resources
- build scripts for the `.app` and `.dmg`
- the menu bar dictation app itself

## Website

The public website lives in:

- [webpage](/Users/aoshen/Documents/01_Projects/axxshen/cursortalk/webpage)

It currently serves as a dry-launch site for the free-beta version of
CursorTalk.

## Documentation

Project docs are organized under:

- [docs/README.md](/Users/aoshen/Documents/01_Projects/axxshen/cursortalk/docs/README.md)

Recommended starting points:

- [docs/project-structure.md](/Users/aoshen/Documents/01_Projects/axxshen/cursortalk/docs/project-structure.md)
- [docs/release-process.md](/Users/aoshen/Documents/01_Projects/axxshen/cursortalk/docs/release-process.md)
- [docs/contributing.md](/Users/aoshen/Documents/01_Projects/axxshen/cursortalk/docs/contributing.md)

## Build

```bash
cd cursortalk-macos
bash build-dmg.sh
```

The generated installer will be written to:

- [cursortalk-macos/dist/CursorTalk.dmg](/Users/aoshen/Documents/01_Projects/axxshen/cursortalk/cursortalk-macos/dist/CursorTalk.dmg)

## Notes

- CursorTalk uses local SenseVoice inference through `sherpa-onnx`.
- The current public release is fully unlocked during the free beta.

## License

This repository is dual-licensed:

- `AGPL-3.0-or-later` for open-source use
- a separate commercial license for proprietary use

See [LICENSE](/Users/aoshen/Documents/01_Projects/axxshen/cursortalk/LICENSE) and [COMMERCIAL_LICENSE.md](/Users/aoshen/Documents/01_Projects/axxshen/cursortalk/COMMERCIAL_LICENSE.md).
