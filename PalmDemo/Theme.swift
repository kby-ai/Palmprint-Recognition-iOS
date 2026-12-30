import UIKit

/// Colors of the Android demo.
enum Theme {
    static let primary = color(0xD0BCFF)
    static let primaryContainer = color(0x4F378B)
    static let onPrimaryContainer = color(0xEADDFF)
    static let error = color(0xF2B8B5)
    static let onError = color(0x601410)
    static let background = color(0x1C1B1F)
    static let onBackground = color(0xE6E1E5)
    static let onSurfaceVariant = color(0xCAC4D0)
    static let card = color(0x252525)
    static let ring = color(0xFF5722)
    static let ringBackground = color(0xA8A8A8)

    private static func color(_ rgb: Int) -> UIColor {
        UIColor(
            red: CGFloat(rgb >> 16 & 0xFF) / 255, green: CGFloat(rgb >> 8 & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255, alpha: 1
        )
    }
}

extension UILabel {
    convenience init(_ text: String, size: CGFloat, color: UIColor = Theme.onBackground) {
        self.init()
        self.text = text
        font = .systemFont(ofSize: size)
        textColor = color
        numberOfLines = 0
    }
}

extension UIView {
    /// Adds a view that is laid out with constraints.
    func add(_ view: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        addSubview(view)
    }

    /// Short message at the bottom of the view.
    func toast(_ text: String) {
        let label = UILabel(text, size: 14)
        label.textAlignment = .center

        let box = UIView()
        box.backgroundColor = UIColor(white: 0.25, alpha: 0.95)
        box.layer.cornerRadius = 18
        box.isUserInteractionEnabled = false
        box.add(label)
        add(box)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: box.topAnchor, constant: 9),
            label.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -9),
            label.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 18),
            label.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -18),
            box.centerXAnchor.constraint(equalTo: centerXAnchor),
            box.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, constant: -48),
            box.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -72),
        ])
        UIAccessibility.post(notification: .announcement, argument: text)

        box.alpha = 0
        UIView.animate(withDuration: 0.2) { box.alpha = 1 }
        UIView.animate(withDuration: 0.3, delay: 2.2, options: []) {
            box.alpha = 0
        } completion: { _ in
            box.removeFromSuperview()
        }
    }
}
