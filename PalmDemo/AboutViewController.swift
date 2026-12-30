import UIKit

final class AboutViewController: UIViewController {

    private static let about = """
        KBY-AI offers SDKs for face recognition, liveness detection, and id document recognition.

        Our expertise lies in machine learning, with a focus on computer vision technologies such as \
        license plate recognition, super resolution, image segmentation, palm vein/print recognition, \
        and object detection.

        Our experienced team is skilled in developing deep learning products, improving their accuracy, \
        and optimizing their speed on mobile and embedded devices.

        We are actively seeking opportunities to develop machine learning technologies and also offer \
        Android/iOS app development and web application development services.


        Please contact us:
        """

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background

        let title = UILabel("About KBY-AI", size: 22)
        title.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [
            title,
            UILabel(Self.about, size: 14),
            contact(
                "Email: contact@kby-ai.com", UIImage(systemName: "envelope.fill"),
                "mailto:contact@kby-ai.com?subject=License%20Request"
            ),
            contact("Telegram: @kbyaisupport", UIImage(named: "ic_telegram"), "https://t.me/kbyaisupport"),
            contact("WhatsApp: +13348402323", UIImage(named: "ic_whatsapp"), "https://wa.me/+13348402323"),
            contact("Github: https://github.com/kby-ai", UIImage(named: "ic_github"), "https://github.com/kby-ai"),
        ])
        stack.axis = .vertical
        stack.spacing = 8
        stack.setCustomSpacing(16, after: title)

        let scrollView = UIScrollView()
        view.add(scrollView)
        scrollView.add(stack)
        let content = scrollView.contentLayoutGuide
        let frame = scrollView.frameLayoutGuide
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: frame.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: frame.trailingAnchor, constant: -16),
        ])
    }

    private func contact(_ text: String, _ icon: UIImage?, _ link: String) -> UIView {
        let size = CGSize(width: 24, height: 24)
        let scaled = UIGraphicsImageRenderer(size: size).image { _ in
            guard let icon = icon, icon.size.width > 0, icon.size.height > 0 else { return }
            let scale = min(size.width / icon.size.width, size.height / icon.size.height)
            let fitted = CGSize(width: icon.size.width * scale, height: icon.size.height * scale)
            icon.draw(in: CGRect(
                x: (size.width - fitted.width) / 2, y: (size.height - fitted.height) / 2,
                width: fitted.width, height: fitted.height
            ))
        }

        var configuration = UIButton.Configuration.plain()
        configuration.title = text
        configuration.image = scaled.withRenderingMode(.alwaysTemplate)
        configuration.imagePadding = 8
        configuration.baseForegroundColor = Theme.primary
        configuration.titleTextAttributesTransformer = .init { attributes in
            var attributes = attributes
            attributes.font = UIFont.systemFont(ofSize: 14)
            return attributes
        }
        let button = UIButton(configuration: configuration, primaryAction: UIAction { _ in
            guard let url = URL(string: link) else { return }
            UIApplication.shared.open(url)
        })
        button.contentHorizontalAlignment = .leading
        return button
    }
}
