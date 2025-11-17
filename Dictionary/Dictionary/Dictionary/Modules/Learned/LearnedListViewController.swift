//
//  LearnedListViewController.swift
//  Dictionary
//

import UIKit

protocol LearnedListViewProtocol: AnyObject {
    func showWords(_ rows: [LearnedListItem])
}

final class LearnedListViewController: UIViewController, LearnedListViewProtocol {
    private var presenter: LearnedListPresenterInput!

    private let tableView = UITableView()
    private var rows: [LearnedListItem] = []

    // MARK: - Wiring
    init() {
        super.init(nibName: nil, bundle: nil)
        selfWire()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        selfWire()
    }
    private func selfWire() {
        let store: LearnedStore = UserDefaultsLearnedStore()
        let interactor = LearnedListInteractor(store: store)
        let router = LearnedListRouter()
        let presenter = LearnedListPresenter(view: self, interactor: interactor, router: router)
        interactor.output = presenter
        self.presenter = presenter
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Learned List"
        view.backgroundColor = .systemBackground
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        presenter.viewWillAppear()
    }

    // MARK: - ViewProtocol
    func showWords(_ rows: [LearnedListItem]) {
        self.rows = rows
        tableView.reloadData()
    }
}

extension LearnedListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { rows.count }
    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var cfg = UIListContentConfiguration.valueCell()
        cfg.text = rows[indexPath.row].word
        cell.contentConfiguration = cfg
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        presenter.didSelect(row: indexPath.row)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _,_,done in
            self?.presenter.didDelete(row: indexPath.row)
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
