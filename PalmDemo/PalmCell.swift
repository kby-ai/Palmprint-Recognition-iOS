import UIKit

/// Row of an enrolled palm.
final class PalmCell: UITableViewCell {

    static let identifier = "PalmCell"

    var onDelete: (() -> Void)?

    private let palmView = UIImageView()
    private let nameLabel = UILabel("", size: 15)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear

        let card = UIView()
        card.backgroundColor = Theme.card
        card.layer.cornerRadius = 8

        palmView.contentMode = .scaleAspectFill
        palmView.clipsToBounds = true
        palmView.layer.cornerRadius = 30

        let deleteButton = UIButton(type: .system)
        deleteButton.setImage(UIImage(systemName: "trash.fill"), for: .normal)
        deleteButton.tintColor = .white
        deleteButton.accessibilityLabel = "Delete"
        deleteButton.addAction(UIAction { [weak self] _ in self?.onDelete?() }, for: .touchUpInside)

        contentView.add(card)
        card.add(palmView)
        card.add(nameLabel)
        card.add(deleteButton)
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            palmView.widthAnchor.constraint(equalToConstant: 60),
            palmView.heightAnchor.constraint(equalToConstant: 60),
            palmView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            palmView.centerYAnchor.constraint(equalTo: card.centerYAnchor),

            nameLabel.leadingAnchor.constraint(equalTo: palmView.trailingAnchor, constant: 10),
            nameLabel.trailingAnchor.constraint(equalTo: deleteButton.leadingAnchor, constant: -8),
            nameLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),

            deleteButton.widthAnchor.constraint(equalToConstant: 44),
            deleteButton.heightAnchor.constraint(equalToConstant: 44),
            deleteButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -4),
            deleteButton.centerYAnchor.constraint(equalTo: card.centerYAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    func show(_ person: PalmPerson) {
        palmView.image = person.image
        nameLabel.text = person.name
    }
}
