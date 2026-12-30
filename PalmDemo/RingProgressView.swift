import UIKit

/// Progress ring of the camera screen.
final class RingProgressView: UIView {

    /// From 0 to 1.
    var progress: CGFloat = 0 {
        didSet {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            ring.strokeEnd = min(max(progress, 0), 1)
            CATransaction.commit()
        }
    }

    private let track = CAShapeLayer()
    private let ring = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        track.strokeColor = Theme.ringBackground.cgColor
        ring.strokeColor = Theme.ring.cgColor
        ring.strokeEnd = 0
        for shape in [track, ring] {
            shape.fillColor = nil
            layer.addSublayer(shape)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = min(bounds.width, bounds.height)
        let width = size / 6
        let path = UIBezierPath(
            arcCenter: CGPoint(x: bounds.midX, y: bounds.midY), radius: (size - width) / 2,
            startAngle: -.pi / 2, endAngle: .pi * 3 / 2, clockwise: true
        ).cgPath
        for shape in [track, ring] {
            shape.frame = bounds
            shape.lineWidth = width
            shape.path = path
        }
    }
}
