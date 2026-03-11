# CursorTalk

This repository now centers on the native macOS version of CursorTalk.

## Main app

The macOS application lives in:

- [cursortalk-macos](/Users/aoshen/Documents/01_Projects/axxshen/better-dictation/cursortalk-macos)

That folder contains:

- the native Swift sources
- bundled model resources
- Supabase licensing functions and schema
- Paddle checkout page assets
- build scripts for the `.app` and `.dmg`

## Build

```bash
cd cursortalk-macos
bash build-dmg.sh
```

The generated installer will be written to:

- [cursortalk-macos/dist/CursorTalk.dmg](/Users/aoshen/Documents/01_Projects/axxshen/better-dictation/cursortalk-macos/dist/CursorTalk.dmg)

## Notes

- The native app uses local SenseVoice inference through `sherpa-onnx`.
- Licensing and checkout integration live under:
  - [cursortalk-macos/commerce/supabase](/Users/aoshen/Documents/01_Projects/axxshen/better-dictation/cursortalk-macos/commerce/supabase)
  - [cursortalk-macos/commerce/web](/Users/aoshen/Documents/01_Projects/axxshen/better-dictation/cursortalk-macos/commerce/web)
