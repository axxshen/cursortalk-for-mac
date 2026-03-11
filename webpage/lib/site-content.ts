export const specs = [
  { label: "Platform", value: "macOS 13+ (Ventura or later)" },
  {
    label: "Architecture",
    value: "Apple Silicon and Intel",
  },
  { label: "Privacy", value: "100% offline, on-device" },
];

export const features = [
  {
    kicker: "Native Menu Bar App",
    title: "Always ready, never in the way.",
    body: "CursorTalk lives in the menu bar, stays lightweight, and starts listening from anywhere with a single shortcut. No browser tabs, no floating recorder, no cloud dashboard.",
  },
  {
    kicker: "Global Shortcut",
    title: "Press once to talk. Press again to insert.",
    body: "Set one shortcut, speak naturally, and CursorTalk inserts the final text into the focused app. It is built for the real workflow: code editors, notes, email, docs, chat, and anywhere else you type.",
  },
  {
    kicker: "Absolute Privacy",
    title: "Your voice never leaves your Mac.",
    body: "CursorTalk runs a local SenseVoice model through sherpa-onnx. Audio is processed on-device, so sensitive writing, meetings, code comments, and personal notes stay private.",
  },
];

export const supportedLanguages = [
  "Auto-detect",
  "English",
  "Mandarin Chinese",
  "Japanese",
  "Korean",
  "Cantonese",
];

export const workflow = [
  {
    step: "01",
    title: "Grant permissions once",
    body: "Allow Microphone and Accessibility so CursorTalk can listen and type into other apps.",
  },
  {
    step: "02",
    title: "Use one shortcut anywhere",
    body: "Trigger dictation globally from your editor, browser, notes app, or chat window.",
  },
  {
    step: "03",
    title: "Stop and insert",
    body: "Press the same shortcut again and CursorTalk inserts the finished text into the focused field.",
  },
];

export const requirements = [
  "macOS 13 or later",
  "Apple Silicon or Intel Mac",
  "Microphone permission",
  "Accessibility permission for text insertion",
];
