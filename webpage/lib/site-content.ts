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
    kicker: "Menu bar app",
    title: "Always one shortcut away.",
    body: "Start dictation from anywhere on your Mac without changing apps.",
  },
  {
    kicker: "Direct insertion",
    title: "Talk, stop, and keep typing.",
    body: "CursorTalk inserts the final text into the field you are already using.",
  },
  {
    kicker: "On-device",
    title: "Private by default.",
    body: "Audio stays on your Mac. No cloud transcription, no browser tab.",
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
    body: "Allow Microphone and Accessibility.",
  },
  {
    step: "02",
    title: "Use one shortcut anywhere",
    body: "Start speaking from your editor, notes app, or chat window.",
  },
  {
    step: "03",
    title: "Stop and insert",
    body: "Stop recording and CursorTalk inserts the text.",
  },
];

export const requirements = [
  "macOS 13 or later",
  "Apple Silicon or Intel Mac",
  "Microphone permission",
  "Accessibility permission for text insertion",
];
