//
//  DetailViewController.swift
//  Dictionary
//

import UIKit
import Foundation
import DictionaryAPI
import AVFoundation
import Alamofire 


protocol DetailViewProtocol: AnyObject {
    func showHeader(title: String, phonetic: String?, chips: [String], audio: String?)
    func showRows(_ rows: [(Int, String, Definition)])
    func showSynonyms(_ words: [String])
    func setLoading(_ loading: Bool)
    func showError(_ message: String)
    func setSelectedChip(_ title: String)
    func setLearned(isSaved: Bool)
}



final class DetailViewController: UIViewController, LoadingShowable {

    // MARK: - Configurable texts
    private let notFoundUserMessage = "This word is not in my dictionary."
    private let genericErrorMessage = "Error , please try again."

    private var presenter: DetailPresenterInput!

    private var player: AVPlayer?
    private var audioURL: String?

    private let titleLabel = UILabel()
    private let phoneticLabel = UILabel()
    private let playButton = UIButton(type: .system)

    private let chipsScroll = UIScrollView()
    private let chipsStack = UIStackView()
    private var chipButtons: [UIButton] = []

    private let synTitleLabel = UILabel()
    private let synScroll = UIScrollView()
    private let synStack = UIStackView()
    private var synButtons: [UIButton] = []

    private let learnedToggleButton = UIButton(type: .system)
    private let learnedListButton = UIButton(type: .system)     

    private let tableView = UITableView(frame: .zero, style: .plain)
    private var rows: [(Int, String, Definition)] = []

    // MARK: - Init
    init(word: String) {
        super.init(nibName: nil, bundle: nil)
        selfWire(word: word)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        selfWire(word: "")
    }

    private func selfWire(word: String) {
        let interactor = DetailInteractor()
        let router = DetailRouter()
        let store: LearnedStore = UserDefaultsLearnedStore()
        let presenter = DetailPresenter(view: self,
                                        interactor: interactor,
                                        router: router,
                                        store: store,
                                        word: word)
        interactor.output = presenter
        self.presenter = presenter
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter.viewDidLoad()
    }

    // MARK: - UI
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        learnedToggleButton.setTitle("Add the Learned List", for: .normal)
                learnedToggleButton.addTarget(self, action: #selector(tapToggleLearned), for: .touchUpInside)
                learnedToggleButton.accessibilityIdentifier = "learnedToggle"

                learnedListButton.setTitle("Learned List", for: .normal)
                learnedListButton.addTarget(self, action: #selector(tapOpenLearned), for: .touchUpInside)
                learnedListButton.accessibilityIdentifier = "learnedListButton"

        titleLabel.font = .systemFont(ofSize: 34, weight: .bold)
        titleLabel.numberOfLines = 0

        phoneticLabel.font = .systemFont(ofSize: 16)
        phoneticLabel.textColor = .secondaryLabel
        phoneticLabel.numberOfLines = 0

        playButton.setImage(UIImage(systemName: "speaker.wave.2.fill"), for: .normal)
        playButton.tintColor = .systemBlue
        playButton.addTarget(self, action: #selector(playAudio), for: .touchUpInside)
        playButton.isHidden = true

        chipsScroll.showsHorizontalScrollIndicator = false
        chipsScroll.alwaysBounceHorizontal = true

        chipsStack.axis = .horizontal
        chipsStack.spacing = 8
        chipsStack.alignment = .center
        chipsStack.distribution = .fillProportionally
        chipsScroll.addSubview(chipsStack)

        synTitleLabel.text = "Synonyms"
        synTitleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        synTitleLabel.textColor = .secondaryLabel
        synTitleLabel.isHidden = true

        synScroll.showsHorizontalScrollIndicator = false
        synScroll.alwaysBounceHorizontal = true
        synStack.axis = .horizontal
        synStack.spacing = 8
        synStack.alignment = .center
        synScroll.addSubview(synStack)

        learnedToggleButton.setTitle("Add for Learned List", for: .normal)
        learnedToggleButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        learnedToggleButton.addTarget(self, action: #selector(tapToggleLearned), for: .touchUpInside)

        learnedListButton.setTitle("Learned List", for: .normal)
        learnedListButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        learnedListButton.addTarget(self, action: #selector(tapOpenLearned), for: .touchUpInside)

        let buttonsRow = UIStackView(arrangedSubviews: [learnedToggleButton, learnedListButton])
        buttonsRow.axis = .horizontal
        buttonsRow.spacing = 12
        buttonsRow.distribution = .fillEqually

        let topLine = UIStackView(arrangedSubviews: [titleLabel, UIView(), playButton])
        topLine.axis = .horizontal
        topLine.alignment = .center

        let headerStack = UIStackView(arrangedSubviews: [topLine, phoneticLabel, chipsScroll, synTitleLabel, synScroll, buttonsRow])
        headerStack.axis = .vertical
        headerStack.spacing = 8

        tableView.register(DefinitionCell.self, forCellReuseIdentifier: DefinitionCell.reuseID)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.tableHeaderView = UIView()

        [headerStack, tableView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        chipsScroll.translatesAutoresizingMaskIntoConstraints = false
        chipsStack.translatesAutoresizingMaskIntoConstraints = false
        synScroll.translatesAutoresizingMaskIntoConstraints = false
        synStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            headerStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            headerStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            chipsScroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 36),
            chipsStack.leadingAnchor.constraint(equalTo: chipsScroll.contentLayoutGuide.leadingAnchor),
            chipsStack.trailingAnchor.constraint(equalTo: chipsScroll.contentLayoutGuide.trailingAnchor),
            chipsStack.topAnchor.constraint(equalTo: chipsScroll.contentLayoutGuide.topAnchor),
            chipsStack.bottomAnchor.constraint(equalTo: chipsScroll.contentLayoutGuide.bottomAnchor),
            chipsStack.heightAnchor.constraint(equalTo: chipsScroll.frameLayoutGuide.heightAnchor),

            synScroll.heightAnchor.constraint(equalToConstant: 36),
            synStack.leadingAnchor.constraint(equalTo: synScroll.contentLayoutGuide.leadingAnchor),
            synStack.trailingAnchor.constraint(equalTo: synScroll.contentLayoutGuide.trailingAnchor),
            synStack.topAnchor.constraint(equalTo: synScroll.contentLayoutGuide.topAnchor),
            synStack.bottomAnchor.constraint(equalTo: synScroll.contentLayoutGuide.bottomAnchor),
            synStack.heightAnchor.constraint(equalTo: synScroll.frameLayoutGuide.heightAnchor),

            tableView.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func makeTypeButton(_ title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        button.contentEdgeInsets = UIEdgeInsets(top: 6, left: 10, bottom: 6, right: 10)
        button.layer.cornerRadius = 8
        styleChipButton(button, selected: false)
        button.addTarget(self, action: #selector(tapChip(_:)), for: .touchUpInside)
        return button
    }

    private func styleChipButton(_ button: UIButton, selected: Bool) {
        if selected {
            button.backgroundColor = .systemBlue
            button.setTitleColor(.white, for: .normal)
        } else {
            button.backgroundColor = .secondarySystemBackground
            button.setTitleColor(.label, for: .normal)
        }
    }

    private func makeSynButton(_ title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        button.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        button.layer.cornerRadius = 8
        styleChipButton(button, selected: false)
        button.addTarget(self, action: #selector(tapSynonym(_:)), for: .touchUpInside)

        button.addAction(UIAction { _ in
            UIView.animate(withDuration: 0.15, animations: {
                button.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            }) { _ in
                UIView.animate(withDuration: 0.15) {
                    button.transform = .identity
                }
            }
        }, for: .touchDown)

        return button
    }

    // MARK: - Actions

    @objc private func tapChip(_ sender: UIButton) {
        guard let title = sender.currentTitle else { return }
        presenter.didTapChip(title: title)
    }

    @objc private func tapSynonym(_ sender: UIButton) {
        guard let word = sender.currentTitle else { return }
        presenter.didTapSynonym(word: word)
    }

    @objc private func tapToggleLearned() {
        presenter.didTapToggleLearned()
    }

    @objc private func tapOpenLearned() {
        presenter.didTapOpenLearned()
    }

    // MARK: - Audio

    @objc private func playAudio() {
        guard let urlStr = audioURL,
              let url = URL(string: urlStr),
              !urlStr.isEmpty else { return }

        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
        try? AVAudioSession.sharedInstance().setActive(true)

        player = AVPlayer(url: url)
        player?.play()

        UIView.animate(withDuration: 0.15, animations: {
            self.playButton.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                self.playButton.transform = .identity
            }
        }
    }
}

// MARK: - DetailViewProtocol

extension DetailViewController: DetailViewProtocol {
    func showHeader(title: String, phonetic: String?, chips: [String], audio: String?) {
        self.title = title
        titleLabel.text = title
        phoneticLabel.text = phonetic

        let cleanAudio = audio?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        audioURL = cleanAudio.isEmpty ? nil : cleanAudio
        playButton.isHidden = (audioURL == nil)

        chipsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        chipButtons.removeAll()
        for chip in chips {
            let button = makeTypeButton(chip)
            chipsStack.addArrangedSubview(button)
            chipButtons.append(button)
        }
    }

    func setSelectedChip(_ title: String) {
        for button in chipButtons {
            let isSel = (button.currentTitle == title)
            styleChipButton(button, selected: isSel)
        }
    }

    func showSynonyms(_ words: [String]) {
        synStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        synButtons.removeAll()

        synTitleLabel.isHidden = words.isEmpty
        synScroll.isHidden = words.isEmpty
        guard !words.isEmpty else { return }

        for w in words {
            let button = makeSynButton(w)
            synStack.addArrangedSubview(button)
            synButtons.append(button)
        }
    }

    func showRows(_ rows: [(Int, String, Definition)]) {
        self.rows = rows
        tableView.reloadData()
    }

    func setLearned(isSaved: Bool) {
            let title = isSaved ? "Delete From Learned List" : "Add From Learned List"
            learnedToggleButton.setTitle(title, for: .normal)
        learnedToggleButton.accessibilityLabel = title

        }

        func setLoading(_ loading: Bool) {
            loading ? showLoading() : hideLoading()
        }

        func showError(_ message: String) {
            let friendly = resolvedUserMessage(from: message)
            let alert = UIAlertController(title: "Error", message: friendly, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }

    private func resolvedUserMessage(from raw: String) -> String {
        let lower = raw.lowercased()
        if lower.contains("404") || lower.contains("not found") {
            return notFoundUserMessage
        }
        if raw.count > 140 { return genericErrorMessage }
        return raw.isEmpty ? genericErrorMessage : raw
    }
}

// MARK: - Table

extension DetailViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { rows.count }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: DefinitionCell.reuseID,
                                                 for: indexPath) as! DefinitionCell
        let (idx, pos, def) = rows[indexPath.row]
        cell.configure(index: idx,
                       partOfSpeech: pos,
                       definition: def.definition,
                       example: def.example)
        return cell
    }

    func tableView(_ tableView: UITableView,
                   heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView,
                   estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        88
    }
}
