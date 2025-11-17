//
//  DefinitionCell.swift
//  Dictionary
//


import UIKit

final class DefinitionCell: UITableViewCell {
    static let reuseID = "DefinitionCell"

    private let numberLabel = UILabel()
    private let posLabel = UILabel()
    private let definitionLabel = UILabel()
    private let exampleTitle = UILabel()
    private let exampleLabel = UILabel()
    private let separator = UIView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder); setupUI()
    }

    private func setupUI() {
        selectionStyle = .none

        numberLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        posLabel.font = .italicSystemFont(ofSize: 16)
        posLabel.textColor = .systemBlue

        definitionLabel.font = .systemFont(ofSize: 16)
        definitionLabel.textColor = .label
        definitionLabel.numberOfLines = 0

        exampleTitle.text = "Example"
        exampleTitle.font = .systemFont(ofSize: 14, weight: .semibold)
        exampleTitle.textColor = .secondaryLabel

        exampleLabel.font = .systemFont(ofSize: 14)
        exampleLabel.textColor = .tertiaryLabel
        exampleLabel.numberOfLines = 0

        separator.backgroundColor = .separator

        let topLine = UIStackView(arrangedSubviews: [numberLabel, posLabel, UIView()])
        topLine.axis = .horizontal
        topLine.spacing = 8
        topLine.alignment = .center

        let view = UIStackView(arrangedSubviews: [topLine, definitionLabel, exampleTitle, exampleLabel, separator])
        view.axis = .vertical
        view.spacing = 6

        contentView.addSubview(view)
        view.translatesAutoresizingMaskIntoConstraints = false
        separator.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),

            separator.heightAnchor.constraint(equalToConstant: 1)
        ])
    }

    func configure(index: Int, partOfSpeech: String, definition: String, example: String?) {
        numberLabel.text = "\(index)"
        posLabel.text = partOfSpeech
        definitionLabel.text = definition
        if let ex = example, !ex.isEmpty {
            exampleTitle.isHidden = false
            exampleLabel.isHidden = false
            exampleLabel.text = ex
        } else {
            exampleTitle.isHidden = true
            exampleLabel.isHidden = true
            exampleLabel.text = nil
        }
    }
}
