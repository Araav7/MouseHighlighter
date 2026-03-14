import AppKit

class OverlayWindow: NSWindow {
    private let circleLayer = CAShapeLayer()

    init() {
        let screenFrame = NSScreen.screens.reduce(CGRect.null) { $0.union($1.frame) }
        super.init(
            contentRect: screenFrame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        configure()
        setupLayer()
        observeChanges()
    }

    private func configure() {
        isOpaque = false
        backgroundColor = .clear
        ignoresMouseEvents = true
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.maximumWindow)))
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
    }

    private func setupLayer() {
        guard let contentView = contentView else { return }
        let hostView = NSView(frame: contentView.bounds)
        hostView.wantsLayer = true
        hostView.autoresizingMask = [.width, .height]

        circleLayer.fillColor = NSColor.clear.cgColor
        circleLayer.strokeColor = NSColor.red.cgColor
        circleLayer.lineWidth = 3
        circleLayer.shadowOpacity = 0
        circleLayer.shadowOffset = .zero

        hostView.layer?.addSublayer(circleLayer)
        self.contentView = hostView
    }

    private func observeChanges() {
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(reassert),
            name: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    @objc private func reassert() {
        orderFrontRegardless()
    }

    @objc private func screenChanged() {
        let screenFrame = NSScreen.screens.reduce(CGRect.null) { $0.union($1.frame) }
        setFrame(screenFrame, display: true)
        orderFrontRegardless()
    }

    func updateCircle(at screenPoint: CGPoint, radius: CGFloat, thickness: CGFloat, color: NSColor, isVisible: Bool) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)

        if isVisible {
            let viewPoint = CGPoint(
                x: screenPoint.x - frame.origin.x,
                y: screenPoint.y - frame.origin.y
            )

            let rect = CGRect(
                x: viewPoint.x - radius,
                y: viewPoint.y - radius,
                width: radius * 2,
                height: radius * 2
            )

            circleLayer.path = CGPath(ellipseIn: rect, transform: nil)
            circleLayer.lineWidth = thickness
            circleLayer.strokeColor = color.cgColor
            circleLayer.shadowColor = color.cgColor
            circleLayer.shadowRadius = thickness * 2
            circleLayer.shadowOpacity = 0.55
            circleLayer.isHidden = false
        } else {
            circleLayer.isHidden = true
        }

        CATransaction.commit()
    }
}
