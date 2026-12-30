import Vision

/// Looks for a hand with the Vision framework. Frames without a hand are skipped before the palm
/// models run. The Android demo uses MediaPipe for this. Use it from one thread only.
final class HandDetector {

    private let request: VNDetectHumanHandPoseRequest = {
        let request = VNDetectHumanHandPoseRequest()
        request.maximumHandCount = 1
        return request
    }()

    /// The frame must be upright.
    func hasHand(_ pixelBuffer: CVPixelBuffer) -> Bool {
        do {
            try VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up).perform([request])
            return !(request.results ?? []).isEmpty
        } catch {
            // The palm detector also works alone, only slower.
            return true
        }
    }
}
