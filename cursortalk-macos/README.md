# CursorTalk macOS

This folder contains the native macOS CursorTalk app, its local model assets,
and the commerce pieces used by the Swift client.

## What it does

- builds the vendored `sherpa-onnx` Swift runtime for macOS if needed
- compiles a tiny Swift CLI
- builds a native macOS `.app` and `.dmg`
- supports a global shortcut: `Control + Option + L`
- records from the microphone, transcribes locally, and tries to paste the text
- also supports file-based transcription for debugging
- runs local transcription with bundled model assets in:
  - `./Resources/Model/model.int8.onnx`
  - `./Resources/Model/tokens.txt`

## Quick start

```bash
cd /Users/aoshen/Documents/01_Projects/axxshen/better-dictation/cursortalk-macos
bash run.sh
```

With no argument, it will first try a local generated sample:

- `./sample.aiff`

If that sample does not exist, `run.sh` will generate it with macOS `say`.

If no local sample is present, it will then try the bundled sample wav inside
`Resources/Model/test_wavs/`.

To run your own file:

```bash
bash run.sh /absolute/path/to/audio.wav
```

## Input expectations

For the CLI tool, use a short mono WAV if possible.

## Files

- `decode-sensevoice.swift`: tiny CLI entry
- `build.sh`: builds the vendored `sherpa-onnx` macOS Swift libs if missing,
  then compiles the CLI binary
- `run.sh`: convenience wrapper to build and run
- `build-app.sh`: builds the `.app`
- `build-dmg.sh`: builds the `.dmg`
- `commerce/supabase`: Supabase functions, schema, and local env examples
- `commerce/web`: hosted checkout page assets

## Output

The program prints:

- selected model path
- selected audio path
- recognized text
- timestamps if the recognizer returns them
