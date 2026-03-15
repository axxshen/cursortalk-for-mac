import AppKit
import SwiftUI

struct NativeRootView: View {
  @ObservedObject var model: NativeAppModel

  var body: some View {
    NavigationSplitView {
      sidebar
    } detail: {
      detail
    }
    .navigationSplitViewStyle(.balanced)
    .sheet(isPresented: $model.showsOnboarding) {
      OnboardingView(model: model)
    }
    .onAppear { model.onAppear() }
    .onDisappear { model.onDisappear() }
    .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
      model.appDidBecomeActive()
    }
  }

  private var sidebar: some View {
    List {
      Section {
        ForEach(NativeAppModel.Tab.allCases) { tab in
          Button {
            model.selectedTab = tab
          } label: {
            Label(tab.rawValue, systemImage: tab.symbol)
              .frame(maxWidth: .infinity, alignment: .leading)
              .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
          .padding(.vertical, 6)
          .padding(.horizontal, 10)
          .background(model.selectedTab == tab ? Color.accentColor.opacity(0.14) : Color.clear)
          .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
          .listRowInsets(EdgeInsets(top: 3, leading: 10, bottom: 3, trailing: 10))
          .listRowBackground(Color.clear)
        }
      }
    }
    .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 260)
    .scrollContentBackground(.hidden)
    .background(Color(nsColor: .controlBackgroundColor))
    .listStyle(.sidebar)
  }

  private var detail: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 24) {
        detailHeader
        detailContent
      }
      .frame(maxWidth: 820, alignment: .leading)
      .padding(28)
    }
    .background(Color(nsColor: .windowBackgroundColor))
  }

  private var detailHeader: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text(model.selectedTab.rawValue)
        .font(.largeTitle.weight(.semibold))
      Text(headerSubtitle)
        .font(.body)
        .foregroundStyle(.secondary)
    }
  }

  private var headerSubtitle: String {
    switch model.selectedTab {
    case .home:
      return "CursorTalk stays in the menu bar and lets you start dictation from anywhere."
    case .shortcut:
      return "Choose the shortcut you want to use globally across macOS."
    case .permissions:
      return "Grant system permissions once so CursorTalk can listen and type into other apps."
    case .licensing:
      return "Manage your free trial, activate a license, and restore access on this Mac."
    }
  }

  @ViewBuilder
  private var detailContent: some View {
    switch model.selectedTab {
    case .home:
      homeView
    case .shortcut:
      shortcutView
    case .permissions:
      permissionsView
    case .licensing:
      licensingView
    }
  }

  private var homeView: some View {
    VStack(alignment: .leading, spacing: 18) {
      statusCard(
        title: model.homeTitle,
        subtitle: model.homeSubtitle,
        systemImage: model.isRecording ? "waveform.circle.fill" : (model.isReadyToDictate ? "checkmark.circle.fill" : "exclamationmark.circle")
      )

      Form {
        Section("Welcome") {
          LabeledContent("App") {
            Text("CursorTalk")
          }
          LabeledContent("Behavior") {
            Text("Menu bar app")
          }
          LabeledContent("Access") {
            Text(model.licensingTitle)
              .foregroundStyle(.secondary)
          }
          LabeledContent("Ready for Dictation") {
            readinessLabel
          }
        }

        Section("How it works") {
          Text("Press \(model.currentHotkey.display) to start dictation. Press it again to stop and insert the final text into the currently focused app.")
          Text("After setup is complete, you can close this window and keep using CursorTalk from the menu bar.")
            .foregroundStyle(.secondary)
        }
      }
      .formStyle(.grouped)
      .scrollDisabled(true)
      .frame(maxWidth: .infinity, minHeight: 320)
    }
  }

  private var shortcutView: some View {
    Form {
      Section("Global Shortcut") {
        LabeledContent("Current") {
          Text(model.currentHotkey.display)
            .foregroundStyle(.secondary)
        }
        Text("Press once to start dictation. Press again to stop and insert.")
          .foregroundStyle(.secondary)
        ShortcutRecorderRepresentable(model: model)
          .frame(width: 420, height: 42)
        Text(model.shortcutHint)
          .font(.caption)
          .foregroundStyle(.secondary)
      }

      Section("Usage") {
        Text("Press the shortcut once to start listening.")
        Text("Press the same shortcut again to stop and insert the final text into the focused app.")
          .foregroundStyle(.secondary)
      }
    }
    .formStyle(.grouped)
    .scrollDisabled(true)
    .frame(maxWidth: .infinity, minHeight: 280)
  }

  private var permissionsView: some View {
    Form {
      Section("Permissions") {
        permissionRow(
          title: "Microphone",
          description: "Lets CursorTalk hear your voice.",
          status: model.microphoneStatus,
          actionTitle: model.microphoneStatus == "Granted" ? "Granted" : (model.microphoneStatus == "Open Settings" ? "Open Settings" : "Allow"),
          action: { model.requestMicrophone() },
          disabled: model.microphoneStatus == "Granted"
        )

        permissionRow(
          title: "Accessibility",
          description: "Lets CursorTalk insert text into other apps.",
          status: model.accessibilityStatus,
          actionTitle: model.accessibilityStatus == "Granted" ? "Granted" : "Open Settings",
          action: { model.openAccessibilitySetup() },
          disabled: model.accessibilityStatus == "Granted"
        )
      }

      Section("Status") {
        LabeledContent("CursorTalk") {
          readinessLabel
        }
        Text(model.permissionsSummary)
          .foregroundStyle(.secondary)
      }

      Section("Tips") {
        Text("If macOS still shows Open Settings after you grant a permission, switch back to CursorTalk once and the status should refresh.")
          .foregroundStyle(.secondary)
      }
    }
    .formStyle(.grouped)
    .scrollDisabled(true)
    .frame(maxWidth: .infinity, minHeight: 380)
  }

  private var licensingView: some View {
    Form {
      Section("Access") {
        LabeledContent("Status") {
          HStack(spacing: 8) {
            Text(model.licensingTitle)
            badge(model.accessBadgeTitle, color: model.accessBadgeColor)
          }
        }
        Text(model.licensingDetail)
          .foregroundStyle(.secondary)
        if !model.deviceUsageSummary.isEmpty {
          LabeledContent("Devices") {
            Text(model.deviceUsageSummary)
              .foregroundStyle(.secondary)
          }
        }
        if !model.customerEmail.isEmpty {
          LabeledContent("Email") {
            Text(model.customerEmail)
              .foregroundStyle(.secondary)
          }
        }
        if !model.currentLicenseKey.isEmpty {
          LabeledContent("Current key") {
            Text(model.currentLicenseKey)
              .font(.system(.body, design: .monospaced))
              .foregroundStyle(.secondary)
          }
        }
      }

      Section("License Key") {
        TextField("Enter license key", text: $model.licenseKeyInput)
          .textFieldStyle(.roundedBorder)
        Text(model.licensingStatusSummary)
          .foregroundStyle(.secondary)
      }

      Section("Actions") {
        HStack(spacing: 12) {
          Button("Buy License") {
            model.openCheckout()
          }
          Button("Activate") {
            model.activateEnteredLicense()
          }
        }

        HStack(spacing: 12) {
          Button("Refresh Access") {
            model.refreshAccess()
          }
          Button("Manage Billing") {
            model.openBillingPortal()
          }
          .disabled(!model.canManageBilling)
        }

        Button("Remove This Mac") {
          model.removeThisMac()
        }
        .disabled(!model.canDeactivateThisMac)
      }
    }
    .formStyle(.grouped)
    .scrollDisabled(false)
    .frame(maxWidth: .infinity, minHeight: 320)
  }

  private var readinessLabel: some View {
    Label(model.isReadyToDictate ? "Ready" : "Setup Required", systemImage: model.isReadyToDictate ? "checkmark.circle.fill" : "exclamationmark.circle")
      .foregroundStyle(model.isReadyToDictate ? .green : .secondary)
  }

  private func statusCard(title: String, subtitle: String, systemImage: String) -> some View {
    HStack(alignment: .top, spacing: 16) {
      Image(systemName: systemImage)
        .font(.system(size: 28, weight: .semibold))
        .foregroundStyle(model.isReadyToDictate ? .green : .accentColor)
        .frame(width: 38)

      VStack(alignment: .leading, spacing: 6) {
        Text(title)
          .font(.title3.weight(.semibold))
        Text(subtitle)
          .foregroundStyle(.secondary)
      }

      Spacer()
    }
    .padding(20)
    .background(
      RoundedRectangle(cornerRadius: 18, style: .continuous)
        .fill(Color(nsColor: .controlBackgroundColor))
    )
  }

  private func badge(_ title: String, color: NSColor) -> some View {
    Text(title)
      .font(.caption.weight(.semibold))
      .padding(.horizontal, 10)
      .padding(.vertical, 4)
      .background(Color(nsColor: color.withAlphaComponent(0.14)))
      .foregroundStyle(Color(nsColor: color))
      .clipShape(Capsule())
  }

  private func permissionRow(
    title: String,
    description: String,
    status: String,
    actionTitle: String,
    action: @escaping () -> Void,
    disabled: Bool
  ) -> some View {
    HStack(alignment: .center, spacing: 16) {
      VStack(alignment: .leading, spacing: 4) {
        Text(title)
        Text(description)
          .font(.callout)
          .foregroundStyle(.secondary)
      }

      Spacer()

      Text(status)
        .font(.callout.weight(.semibold))
        .foregroundStyle(disabled ? .green : .secondary)

      Button(actionTitle, action: action)
        .buttonStyle(.bordered)
        .controlSize(.regular)
        .disabled(disabled)
    }
    .padding(.vertical, 4)
  }
}
