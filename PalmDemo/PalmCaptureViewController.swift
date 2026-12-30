import AVFoundation
import UIKit
import palmsdk

/// Registers or verifies a palm with the back camera.
final class PalmCaptureViewController: UIViewController {

    enum Mode {
        case register, verify
    }

    enum Result {
        case registered(image: UIImage, template: Data)
        case verified(name: String, score: Float)
    }

    /// Called once on the main thread. Not called if the user closes the screen.
    var onFinish: ((Result) -> Void)?

    /// Minimum detection confidence of a frame used for a template.
    private static let qualityThreshold: Float = 0.8

    private let mode: Mode
    private let people: [PalmPerson]

    // Used only on the session queue.
    private let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "com.kbyai.palmdemo.session")
    private var device: AVCaptureDevice?
    private var configured = false

    // Used only on the analysis queue.
    private let analysisQueue = DispatchQueue(label: "com.kbyai.palmdemo.analysis", qos: .userInitiated)
    private let handDetector = HandDetector()
    private var previousTemplate: Data?
    private var quality: Float = 0
    private var finished = false

    private let previewView = PreviewView()
    private let statusLabel = UILabel("", size: 25, color: .white)
    private let roiView = UIImageView()
    private let ringView = RingProgressView()
    private var previousBrightness: CGFloat?

    init(mode: Mode, people: [PalmPerson]) {
        self.mode = mode
        self.people = people
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        buildLayout()
        previewView.previewLayer.session = session
        previewView.previewLayer.videoGravity = .resizeAspectFill

        let center = NotificationCenter.default
        center.addObserver(
            self, selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification, object: nil
        )
        center.addObserver(
            self, selector: #selector(appWillResignActive),
            name: UIApplication.willResignActiveNotification, object: nil
        )
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setScreenBright(true)
        startCamera()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        setScreenBright(false)
        analysisQueue.async { self.finished = true }
        sessionQueue.async {
            self.setTorch(false)
            self.session.stopRunning()
        }
    }

    // iOS switches the torch off when the app leaves the foreground.
    @objc private func appDidBecomeActive() {
        guard viewIfLoaded?.window != nil else { return }
        setScreenBright(true)
        sessionQueue.async { self.setTorch(true) }
    }

    @objc private func appWillResignActive() {
        setScreenBright(false)
    }

    /// Keeps the screen on at full brightness, or restores the settings of the user.
    private func setScreenBright(_ bright: Bool) {
        UIApplication.shared.isIdleTimerDisabled = bright
        guard let screen = view.window?.windowScene?.screen else { return }
        if bright {
            if previousBrightness == nil { previousBrightness = screen.brightness }
            screen.brightness = 1
        } else if let brightness = previousBrightness {
            screen.brightness = brightness
            previousBrightness = nil
        }
    }

    // MARK: - Camera, on the session queue

    private func startCamera() {
        sessionQueue.async {
            if !self.configured { self.configured = self.configure() }
            guard self.configured else {
                DispatchQueue.main.async { self.statusLabel.text = "Cannot open the camera" }
                return
            }
            self.session.startRunning()
            self.focusOnCenter()
            self.setTorch(true)
        }
    }

    private func configure() -> Bool {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
            let input = try? AVCaptureDeviceInput(device: device)
        else { return false }

        let output = AVCaptureVideoDataOutput()
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: analysisQueue)

        session.beginConfiguration()
        defer { session.commitConfiguration() }
        guard session.canAddInput(input), session.canAddOutput(output) else { return false }
        session.addInput(input)
        session.addOutput(output)
        session.automaticallyConfiguresCaptureDeviceForWideColor = false
        session.sessionPreset = session.canSetSessionPreset(.hd1920x1080) ? .hd1920x1080 : .high

        // Deliver upright portrait frames of 1080 x 1920 pixels.
        guard let connection = output.connection(with: .video) else { return false }
        if #available(iOS 17.0, *) {
            guard connection.isVideoRotationAngleSupported(90) else { return false }
            connection.videoRotationAngle = 90
        } else {
            guard connection.isVideoOrientationSupported else { return false }
            connection.videoOrientation = .portrait
        }
        self.device = device
        return true
    }

    private func focusOnCenter() {
        guard let device = device, (try? device.lockForConfiguration()) != nil else { return }
        defer { device.unlockForConfiguration() }
        let center = CGPoint(x: 0.5, y: 0.5)
        if device.isFocusPointOfInterestSupported { device.focusPointOfInterest = center }
        if device.isFocusModeSupported(.continuousAutoFocus) { device.focusMode = .continuousAutoFocus }
        if device.isExposurePointOfInterestSupported { device.exposurePointOfInterest = center }
        if device.isExposureModeSupported(.continuousAutoExposure) {
            device.exposureMode = .continuousAutoExposure
        }
    }

    private func setTorch(_ on: Bool) {
        guard let device = device, device.hasTorch, session.isRunning,
            device.isTorchModeSupported(on ? .on : .off),
            (try? device.lockForConfiguration()) != nil
        else { return }
        device.torchMode = on ? .on : .off
        device.unlockForConfiguration()
    }

    // MARK: - Recognition, on the analysis queue

    private func process(_ frame: CVPixelBuffer) {
        guard handDetector.hasHand(frame), let palm = PalmSDK.palmDetection(pixelBuffer: frame) else {
            previousTemplate = nil
            update(confidence: 0, status: "No palm detected!", roi: nil)
            return
        }
        guard palm.confidence >= Self.qualityThreshold else {
            previousTemplate = nil
            update(confidence: palm.confidence, status: "Hold still", roi: palm.roi)
            return
        }
        guard let template = PalmSDK.templateExtraction(palm) else { return }
        switch mode {
        case .register: register(palm, template)
        case .verify: verify(palm, template)
        }
    }

    /// Registers only if two frames in a row agree, so no blurred frame is stored.
    private func register(_ palm: PalmResult, _ template: Data) {
        let previous = previousTemplate
        previousTemplate = template
        update(confidence: palm.confidence, status: "Hold still", roi: palm.roi)
        if let previous = previous,
            PalmSDK.similarityCalculation(previous, template2: template) > PalmSDK.matchThreshold {
            finish(.registered(image: palm.roi, template: template))
        }
    }

    private func verify(_ palm: PalmResult, _ template: Data) {
        var bestName = ""
        var bestScore: Float = 0
        for person in people {
            let score = PalmSDK.similarityCalculation(template, template2: person.template)
            if score > bestScore {
                bestScore = score
                bestName = person.name
            }
        }
        update(confidence: palm.confidence, status: String(format: "Score: %.2f", bestScore), roi: palm.roi)
        if bestScore > PalmSDK.matchThreshold {
            finish(.verified(name: bestName, score: bestScore))
        }
    }

    private func finish(_ result: Result) {
        finished = true
        DispatchQueue.main.async {
            // Not if the user has just closed the screen.
            guard !self.isBeingDismissed, let onFinish = self.onFinish else { return }
            self.onFinish = nil
            onFinish(result)
        }
    }

    private func update(confidence: Float, status: String, roi: UIImage?) {
        quality = confidence * 2 / 3 + quality / 3
        let value = CGFloat(quality)
        DispatchQueue.main.async {
            self.statusLabel.text = status
            self.roiView.image = roi
            self.ringView.progress = value
        }
    }

    // MARK: - Layout

    private func buildLayout() {
        view.backgroundColor = .black
        statusLabel.textAlignment = .center

        let outline = UIImageView(image: UIImage(named: "palm_enroll"))
        outline.contentMode = .scaleToFill

        let closeButton = UIButton(type: .system)
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.tintColor = .white
        closeButton.accessibilityLabel = "Close"
        closeButton.addAction(UIAction { [weak self] _ in
            self?.onFinish = nil
            self?.dismiss(animated: true)
        }, for: .touchUpInside)

        for part in [previewView, outline, roiView, ringView, statusLabel, closeButton] as [UIView] {
            view.add(part)
        }
        let safe = view.safeAreaLayoutGuide
        var constraints = [
            statusLabel.topAnchor.constraint(equalTo: safe.topAnchor, constant: 20),
            statusLabel.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 60),
            statusLabel.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -60),

            closeButton.topAnchor.constraint(equalTo: safe.topAnchor, constant: 12),
            closeButton.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 8),
            closeButton.widthAnchor.constraint(equalToConstant: 44),
            closeButton.heightAnchor.constraint(equalToConstant: 44),

            roiView.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 10),
            ringView.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -10),
        ]
        for part in [previewView, outline] as [UIView] {
            constraints += [
                part.topAnchor.constraint(equalTo: view.topAnchor),
                part.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                part.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                part.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            ]
        }
        for part in [roiView, ringView] as [UIView] {
            constraints += [
                part.widthAnchor.constraint(equalToConstant: 100),
                part.heightAnchor.constraint(equalToConstant: 100),
                part.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -10),
            ]
        }
        NSLayoutConstraint.activate(constraints)
    }
}

extension PalmCaptureViewController: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection
    ) {
        guard !finished, let frame = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        autoreleasepool { process(frame) }
    }
}

private final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    var previewLayer: AVCaptureVideoPreviewLayer {
        // layerClass guarantees the type.
        layer as! AVCaptureVideoPreviewLayer
    }
}
