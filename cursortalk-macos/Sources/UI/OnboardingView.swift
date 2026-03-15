import SwiftUI

struct OnboardingView: View {
  @ObservedObject var model: NativeAppModel

  var body: some View {
    VStack(alignment: .leading, spacing: 24) {
      VStack(alignment: .leading, spacing: 10) {
        Text("Welcome to CursorTalk")
          .font(.largeTitle.weight(.bold))
        Text("Set up permissions once, choose your shortcut, and CursorTalk will stay out of the way until you need it.")
          .font(.title3)
          .foregroundStyle(.secondary)
      }

      HStack(alignment: .top, spacing: 16) {
        onboardingCard(
          title: "1. Permissions",
          body: "Grant microphone and Accessibility so CursorTalk can listen and type into any app.",
          done: model.isMicrophoneGranted && model.isAccessibilityGranted
        )
        onboardingCard(
          title: "2. Shortcut",
          body: "Use a single global shortcut to start dictation and press it again to insert the final text.",
          done: true
        )
        onboardingCard(
          title: "3. Access",
          body: "Try the free trial or activate your license when you are ready to unlock this Mac.",
          done: model.accessBadgeTitle == "Licensed" || model.accessBadgeTitle == "Trial"
        )
      }

      VStack(alignment: .leading, spacing: 12) {
        Text("Current setup")
          .font(.headline)
        ForEach(model.setupChecklist, id: \.0) { item in
          HStack(spacing: 10) {
            Image(systemName: item.1 ? "checkmark.circle.fill" : "circle")
              .foregroundStyle(item.1 ? .green : .secondary)
            Text(item.0)
            Spacer()
          }
        }
      }

      HStack {
        Button("Not now") {
          model.dismissOnboarding()
        }
        .buttonStyle(.bordered)

        Spacer()

        Button("Open Setup") {
          model.continueOnboarding()
        }
        .buttonStyle(.borderedProminent)
      }
    }
    .padding(28)
    .frame(minWidth: 760, minHeight: 420)
    .background(Color(nsColor: .windowBackgroundColor))
  }

  private func onboardingCard(title: String, body: String, done: Bool) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text(title)
          .font(.headline)
        Spacer()
        Image(systemName: done ? "checkmark.circle.fill" : "circle")
          .foregroundStyle(done ? .green : .secondary)
      }
      Text(body)
        .foregroundStyle(.secondary)
    }
    .padding(18)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      RoundedRectangle(cornerRadius: 18, style: .continuous)
        .fill(Color(nsColor: .controlBackgroundColor))
    )
  }
}
