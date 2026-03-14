import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: SettingsModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Header
            HStack(spacing: 6) {
                Image(systemName: "cursorarrow.rays")
                    .foregroundColor(.accentColor)
                Text("Mouse Highlighter")
                    .font(.headline)
            }
            .padding(.bottom, 2)

            Divider()

            // Toggle
            Toggle("Show Highlighter", isOn: $settings.isEnabled)
                .onChange(of: settings.isEnabled) { _ in
                    if let delegate = NSApp.delegate as? AppDelegate {
                        delegate.updateStatusIcon()
                    }
                }

            Divider()

            // Radius
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text("Radius")
                        .font(.subheadline)
                    Spacer()
                    Text("\(Int(settings.radius)) px")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .monospacedDigit()
                }
                Slider(value: $settings.radius, in: 20...150, step: 1)
            }

            // Thickness
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text("Thickness")
                        .font(.subheadline)
                    Spacer()
                    Text("\(Int(settings.thickness)) px")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .monospacedDigit()
                }
                Slider(value: $settings.thickness, in: 1...20, step: 1)
            }

            // Color
            HStack {
                Text("Color")
                    .font(.subheadline)
                Spacer()
                ColorPicker("", selection: $settings.color, supportsOpacity: true)
                    .labelsHidden()
            }

            Divider()

            // Preview
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(NSColor.controlBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(Color.secondary.opacity(0.25), lineWidth: 1)
                    )

                ZStack {
                    // Crosshair representing cursor tip
                    Path { p in
                        p.move(to: CGPoint(x: -7, y: 0)); p.addLine(to: CGPoint(x: 7, y: 0))
                        p.move(to: CGPoint(x: 0, y: -7)); p.addLine(to: CGPoint(x: 0, y: 7))
                    }
                    .stroke(Color.primary.opacity(0.6), lineWidth: 1)

                    Circle()
                        .strokeBorder(settings.color, lineWidth: previewThickness)
                        .frame(width: previewDiameter, height: previewDiameter)
                        .shadow(color: settings.color.opacity(0.5), radius: previewThickness * 2)
                }
            }
            .frame(height: 100)

            Divider()

            // Quit
            Button(action: { NSApplication.shared.terminate(nil) }) {
                HStack {
                    Spacer()
                    Label("Quit", systemImage: "power")
                        .foregroundColor(.red)
                    Spacer()
                }
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .frame(width: 260)
    }

    private var previewDiameter: CGFloat {
        min(settings.radius * 2, 80)
    }

    private var previewThickness: CGFloat {
        let scale = previewDiameter / (settings.radius * 2)
        return max(settings.thickness * scale, 1)
    }
}
