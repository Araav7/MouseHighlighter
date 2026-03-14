import AppKit
import SwiftUI

class SettingsModel: ObservableObject {
    @Published var isEnabled: Bool {
        didSet { UserDefaults.standard.set(isEnabled, forKey: "isEnabled") }
    }
    @Published var radius: CGFloat {
        didSet { UserDefaults.standard.set(Double(radius), forKey: "radius") }
    }
    @Published var thickness: CGFloat {
        didSet { UserDefaults.standard.set(Double(thickness), forKey: "thickness") }
    }
    @Published var color: Color {
        didSet { saveColor(color) }
    }

    init() {
        let savedEnabled = UserDefaults.standard.object(forKey: "isEnabled") as? Bool
        isEnabled = savedEnabled ?? true

        let savedRadius = UserDefaults.standard.double(forKey: "radius")
        radius = savedRadius > 0 ? CGFloat(savedRadius) : 40

        let savedThickness = UserDefaults.standard.double(forKey: "thickness")
        thickness = savedThickness > 0 ? CGFloat(savedThickness) : 3

        color = Self.loadColor()
    }

    private func saveColor(_ color: Color) {
        guard let nsColor = NSColor(color).usingColorSpace(.deviceRGB) else { return }
        UserDefaults.standard.set([
            Double(nsColor.redComponent),
            Double(nsColor.greenComponent),
            Double(nsColor.blueComponent),
            Double(nsColor.alphaComponent)
        ], forKey: "colorComponents")
    }

    private static func loadColor() -> Color {
        guard let components = UserDefaults.standard.array(forKey: "colorComponents") as? [Double],
              components.count == 4 else { return .red }
        return Color(.sRGB, red: components[0], green: components[1], blue: components[2], opacity: components[3])
    }
}
