//
//  RecentSearchCell.swift
//  Dictionary
//

import UIKit


final class RecentSearchCell: UITableViewCell {
    static let reuseID = "RecentSearchCell"

    private let leadingIcon = UIImageView(image: UIImage(systemName: "magnifyingglass"))
    private let titleLabel = UILabel()
    private let trailingIcon = UIImageView(image: UIImage(systemName: "chevron.right"))

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        selectionStyle = .none

        leadingIcon.tintColor = .secondaryLabel
        leadingIcon.contentMode = .scaleAspectFit
        trailingIcon.tintColor = .tertiaryLabel
        trailingIcon.contentMode = .scaleAspectFit

        titleLabel.font = .systemFont(ofSize: 16)
        titleLabel.textColor = .label

        [leadingIcon, titleLabel, trailingIcon].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            leadingIcon.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            leadingIcon.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            leadingIcon.widthAnchor.constraint(equalToConstant: 20),
            leadingIcon.heightAnchor.constraint(equalToConstant: 20),

            trailingIcon.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            trailingIcon.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            trailingIcon.widthAnchor.constraint(equalToConstant: 14),
            trailingIcon.heightAnchor.constraint(equalToConstant: 20),

            titleLabel.leadingAnchor.constraint(equalTo: leadingIcon.trailingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingIcon.leadingAnchor, constant: -12),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    func configure(text: String) {
        titleLabel.text = text
        accessibilityIdentifier = "recentCell_\(text)"
    }

}
