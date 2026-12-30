import AVFoundation
import PhotosUI
import UIKit
import UniformTypeIdentifiers
import palmsdk

final class MainViewController: UIViewController {

    // License for the bundle identifier of this app. See README.md.
    private static let license = """
        gK8gi/DpR8Yqd+1lFIr+4ezoS5TSh/1RDcXrO3eWmICMA+Mk39WVDZHJVUpV94Hz2tfTYV4zqsVa
        5TfMdGdit3jm/8SS8DqLbOf5OyZM0w30tvla+S2YS+D/i85ydWLJ6n+3HaKMtTZQarcowDHGRB+E
        csg8timoiJu8fX9LLJ7Vs72IRqEhUQ6iMAdVX4g4Ts8Rj66S6wPBvH1ZHwTX5E93jbcqN6uJomJ3
        FhVqjxNUBHZg4dXqfaMsCNFtaNtSvzB3QqJYjxhcPGeks0/uyudxSFrazmh1+YwJkMb7EueriPFL
        nsABOUnFDF7B8fEHxYHEv5BdONu2IPW3IZK+pQ==
        """

    private var ready = false
    private var enrolling = false

    private lazy var enrollButton = button("Enroll", "person.badge.plus") { [weak self] in self?.pickPhoto() }
    private lazy var identifyButton = button("Identify", "person.fill.viewfinder") { [weak self] in
        guard let self = self else { return }
        if PalmStore.shared.people.isEmpty {
            self.view.toast("Enroll a palm first")
        } else {
            self.openCamera(.verify)
        }
    }
    private lazy var captureButton = button("Capture", "camera.fill") { [weak self] in self?.openCamera(.register) }
    private lazy var aboutButton = button("About", "info.circle.fill") { [weak self] in
        self?.present(AboutViewController(), animated: true)
    }
    private let tableView = UITableView()
    private let warningLabel = UILabel("", size: 14, color: Theme.onError)

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        buildLayout()
        updateButtons()
        activate()
    }

    // MARK: - SDK

    /// Loading the models takes too long for the main thread.
    private func activate() {
        DispatchQueue.global(qos: .userInitiated).async {
            var ret = PalmSDK.setActivation(Self.license)
            if ret == SDK_SUCCESS.rawValue { ret = PalmSDK.initSDK() }
            DispatchQueue.main.async {
                self.ready = ret == SDK_SUCCESS.rawValue
                self.updateButtons()
                self.warningLabel.isHidden = self.ready
                self.warningLabel.text = Self.message(for: ret)
            }
        }
    }

    private static func message(for error: Int32) -> String {
        switch error {
        case SDK_SUCCESS.rawValue: return ""
        case SDK_LICENSE_KEY_ERROR.rawValue: return "Invalid license!"
        case SDK_LICENSE_APPID_ERROR.rawValue:
            return "The license is not for \(Bundle.main.bundleIdentifier ?? "this app")!"
        case SDK_LICENSE_EXPIRED.rawValue: return "License expired!"
        case SDK_NO_ACTIVATED.rawValue: return "Not activated!"
        default: return "Init error!"
        }
    }

    private func updateButtons() {
        for button in [enrollButton, identifyButton, captureButton] {
            button.isEnabled = ready && !enrolling
        }
    }

    // MARK: - Enroll from the photo library

    private func pickPhoto() {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    private func enroll(_ provider: NSItemProvider) {
        enrolling = true
        updateButtons()
        // The completion handler runs on a background thread.
        provider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { data, _ in
            var message = "Cannot read the image"
            var enrolled: (image: UIImage, template: Data)?
            if let image = data.flatMap(GalleryImage.load) {
                if let palm = PalmSDK.palmDetection(image), let template = PalmSDK.templateExtraction(palm) {
                    enrolled = (palm.roi, template)
                    message = "Palm enrolled!"
                } else {
                    message = "No palm detected!"
                }
            }
            DispatchQueue.main.async { [enrolled, message] in
                if let enrolled = enrolled {
                    PalmStore.shared.add(image: enrolled.image, template: enrolled.template)
                }
                self.enrolling = false
                self.updateButtons()
                self.tableView.reloadData()
                self.view.toast(message)
            }
        }
    }

    // MARK: - Camera

    private func openCamera(_ mode: PalmCaptureViewController.Mode) {
        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            DispatchQueue.main.async {
                guard let self = self else { return }
                guard granted else {
                    self.view.toast("The camera permission is required")
                    return
                }
                guard self.presentedViewController == nil else { return }
                let capture = PalmCaptureViewController(mode: mode, people: PalmStore.shared.people)
                capture.onFinish = { [weak self] result in self?.finish(result) }
                capture.modalPresentationStyle = .fullScreen
                self.present(capture, animated: true)
            }
        }
    }

    private func finish(_ result: PalmCaptureViewController.Result) {
        dismiss(animated: true)
        switch result {
        case .registered(let image, let template):
            let person = PalmStore.shared.add(image: image, template: template)
            tableView.reloadData()
            view.toast("Register succeed! \(person.name)")
        case .verified(let name, let score):
            view.toast("Verify succeed! ID: \(name) (\(String(format: "%.2f", score)))")
        }
    }

    // MARK: - Layout

    private func button(_ title: String, _ symbol: String, action: @escaping () -> Void) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.image = UIImage(systemName: symbol)
        configuration.imagePadding = 8
        configuration.cornerStyle = .large
        configuration.baseBackgroundColor = Theme.primaryContainer
        configuration.baseForegroundColor = Theme.onPrimaryContainer
        let button = UIButton(configuration: configuration, primaryAction: UIAction { _ in action() })
        button.heightAnchor.constraint(equalToConstant: 48).isActive = true
        return button
    }

    private func buildLayout() {
        view.backgroundColor = Theme.background

        let title = UILabel("Palm Print", size: 22)
        title.textAlignment = .center

        let tip = UIImageView(image: UIImage(systemName: "lightbulb"))
        tip.tintColor = .white
        tip.setContentHuggingPriority(.required, for: .horizontal)
        tip.setContentCompressionResistancePriority(.required, for: .horizontal)
        let brandText = UILabel(
            "KBY-AI offers SDKs for face recognition, liveness detection, and id document recognition.",
            size: 14
        )
        let card = UIStackView(arrangedSubviews: [tip, brandText])
        card.spacing = 10
        card.alignment = .top
        card.isLayoutMarginsRelativeArrangement = true
        card.directionalLayoutMargins = .init(top: 16, leading: 10, bottom: 16, trailing: 10)
        card.backgroundColor = Theme.card
        card.layer.cornerRadius = 8

        let row1 = UIStackView(arrangedSubviews: [enrollButton, identifyButton])
        let row2 = UIStackView(arrangedSubviews: [captureButton, aboutButton])
        for row in [row1, row2] {
            row.spacing = 20
            row.distribution = .fillEqually
        }

        let top = UIStackView(arrangedSubviews: [title, card, row1, row2])
        top.axis = .vertical
        top.spacing = 16

        tableView.dataSource = self
        tableView.rowHeight = 80
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.register(PalmCell.self, forCellReuseIdentifier: PalmCell.identifier)

        warningLabel.backgroundColor = Theme.error
        warningLabel.textAlignment = .center
        warningLabel.isHidden = true

        let logo = UIImageView(image: UIImage(named: "ic_kby"))
        logo.contentMode = .scaleAspectFit
        let company = UILabel("KBY-AI Technology", size: 14, color: Theme.onSurfaceVariant)
        let brand = UIStackView(arrangedSubviews: [logo, company])
        brand.alignment = .center
        brand.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openWebsite)))

        for part in [top, tableView, warningLabel, brand] as [UIView] { view.add(part) }
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            top.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
            top.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            top.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),

            tableView.topAnchor.constraint(equalTo: top.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: brand.topAnchor),

            warningLabel.centerYAnchor.constraint(equalTo: tableView.centerYAnchor),
            warningLabel.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            warningLabel.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
            warningLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 40),

            logo.widthAnchor.constraint(equalToConstant: 50),
            logo.heightAnchor.constraint(equalToConstant: 50),
            brand.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            brand.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
        ])
    }

    @objc private func openWebsite() {
        guard let url = URL(string: "https://kby-ai.com") else { return }
        UIApplication.shared.open(url)
    }
}

extension MainViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        if let provider = results.first?.itemProvider { enroll(provider) }
    }
}

extension MainViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        PalmStore.shared.people.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: PalmCell.identifier, for: indexPath)
        if let cell = cell as? PalmCell {
            let person = PalmStore.shared.people[indexPath.row]
            cell.show(person)
            cell.onDelete = { [weak self] in
                PalmStore.shared.remove(person)
                self?.tableView.reloadData()
            }
        }
        return cell
    }
}
