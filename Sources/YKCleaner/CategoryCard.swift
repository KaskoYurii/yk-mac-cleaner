import AppKit
import SwiftUI

/// A glass card per category. The whole card is a Button that toggles selection;
/// details live in the inspector (via the info button, context menu, or ⌥⌘I).
struct CategoryCard: View {
    let model: CleanerModel
    let category: CleanCategory

    private var isOn: Bool { model.selected.contains(category.id) }
    private var isScanning: Bool { model.scanning.contains(category.id) }
    private var locked: Bool { model.isLocked(category) }
    private var itemCount: Int { model.items(for: category).count }
    @ViewState private var showAccessHelp = false

    var body: some View {
        Button {
            if locked { showAccessHelp = true } else { model.toggle(category) }
        } label: {
            content
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: 148, alignment: .topLeading)
                .contentShape(RoundedRectangle(cornerRadius: 22))
                .glassCard(cornerRadius: 22, tint: isOn ? category.tint.opacity(0.22) : nil, interactive: true)
        }
        .buttonStyle(.plain)
        .popover(isPresented: $showAccessHelp, arrowEdge: .bottom) {
            FullDiskAccessHelp(areaName: category.name, openSettings: model.openFullDiskAccess) {
                showAccessHelp = false
            }
        }
        .overlay(alignment: .bottomTrailing) { infoButton.padding(10) }
        .animation(.smooth(duration: 0.25), value: isOn)
        .contextMenu { menu }
        .help(category.detail)
        .accessibilityLabel(category.name)
        .accessibilityValue(accessibilityValue)
        .accessibilityHint(locked ? "Explains how to give YK Cleaner Full Disk Access" : "Toggles whether this area is cleaned")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                Image(systemName: category.symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(category.tint.gradient, in: Circle())
                Spacer()
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isOn ? category.tint : .secondary)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }

            Text(category.name)
                .font(.headline)
                .lineLimit(1)

            sizeView

            Text(caption)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .padding(.trailing, 28) // room for the info button
        }
    }

    @ViewBuilder
    private var sizeView: some View {
        if isScanning {
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("Scanning").foregroundStyle(.secondary)
            }
            .font(.system(.title3, design: .rounded))
            .frame(height: 30, alignment: .leading)
        } else if locked {
            Label("Locked", systemImage: "lock.fill")
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(.orange)
                .frame(height: 30, alignment: .leading)
        } else {
            Text(Format.bytes(model.size(of: category)))
                .font(.system(.title, design: .rounded).weight(.bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .contentTransition(.numericText())
                .frame(height: 30, alignment: .leading)
        }
    }

    private var infoButton: some View {
        Button {
            model.showDetails(for: category)
        } label: {
            Image(systemName: "info")
                .font(.system(size: 11, weight: .bold))
                .frame(width: 24, height: 24)
                .contentShape(Circle())
                .glassCircle(interactive: true)
        }
        .buttonStyle(.plain)
        .disabled(isScanning || locked)
        .opacity(isScanning || locked ? 0 : 1)
        .help("Show items")
        .accessibilityLabel("Show \(category.name) items")
    }

    @ViewBuilder
    private var menu: some View {
        if locked {
            Button("Grant Full Disk Access…") { showAccessHelp = true }
        } else {
            Button(isOn ? "Don't Clean" : "Clean This Area") { model.toggle(category) }
            Button("Show Items") { model.showDetails(for: category) }
        }
        Divider()
        Button("Show in Finder") {
            let existing = category.roots.filter { FileManager.default.fileExists(atPath: $0.path) }
            NSWorkspace.shared.activateFileViewerSelecting(existing)
        }
    }

    private var caption: String {
        if isScanning { return "Looking for junk…" }
        if locked { return "Needs Full Disk Access" }
        return itemCount == 0 ? "Already clean" : "\(itemCount) item\(itemCount == 1 ? "" : "s")"
    }

    private var accessibilityValue: String {
        if isScanning { return "Scanning" }
        if locked { return "Locked, needs Full Disk Access" }
        return "\(Format.bytes(model.size(of: category))), \(isOn ? "selected" : "not selected")"
    }
}

/// Explains why an area is locked and how to unlock it, before anything opens System Settings.
struct FullDiskAccessHelp: View {
    let areaName: String
    var openSettings: () -> Void
    var dismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Full Disk Access Needed", systemImage: "lock.shield")
                .font(.headline)
            Text("macOS protects \(areaName). To clean it, allow YK Cleaner to access it:")
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 6) {
                step(1, "Click Open System Settings, then open Full Disk Access in Privacy & Security.")
                // macOS 27.3 no longer lists apps by itself and defaults to per-folder access.
                if #available(macOS 27.3, *) {
                    step(2, "Click +, choose YK Cleaner in Applications, then click Bypass System Protections (not Choose Folders) and confirm.")
                } else {
                    step(2, "Turn on YK Cleaner. If it isn't listed, add it with +.")
                }
                step(3, "Quit and reopen YK Cleaner.")
            }
            Text("After updating YK Cleaner, macOS may treat it as a new app. If it shows Locked again, remove it from the list with − and add it back.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button("Not Now", action: dismiss)
                    .keyboardShortcut(.cancelAction)
                Button("Open System Settings") {
                    dismiss()
                    openSettings()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(18)
        .frame(width: 320)
    }

    private func step(_ n: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("\(n).").monospacedDigit().foregroundStyle(.secondary)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
    }
}
