//
//  SearchViewController.swift
//  Dictionary
//

import UIKit

protocol SearchViewProtocol: AnyObject {
    func showRecents(_ items: [String])
    func showEmptyAlert()
    func setLoading(_ loading: Bool)
}

final class SearchViewController: UIViewController, LoadingShowable {

    var presenter: SearchPresenterInput?

    private let searchField = UITextField()
    private let recentsTitle = UILabel()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let searchButton = UIButton(type: .system)

    private var recents: [String] = []

    // MARK: - Init
    init() { super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { super.init(coder: coder) }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        selfWireIfNeeded()
        setupUI()
        setupLayout()
        presenter?.viewDidLoad()
    }

    private func selfWireIfNeeded() {
        guard presenter == nil else { return }
        let interactor = SearchInteractor()
        let router = SearchRouter()
        let p = SearchPresenter(view: self, interactor: interactor, router: router)
        router.viewController = self
        self.presenter = p
    }

    // MARK: - UI
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Dictionary"
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Learned →",
            style: .plain,
            target: self,
            action: #selector(openLearned)
        )
        


        searchField.placeholder = "Search"
        searchField.borderStyle = .roundedRect
        searchField.clearButtonMode = .whileEditing
        searchField.returnKeyType = .search
        searchField.delegate = self
        let icon = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        icon.tintColor = .secondaryLabel
        icon.contentMode = .scaleAspectFit
        icon.frame = CGRect(x: 0, y: 0, width: 28, height: 20)
        searchField.leftView = icon
        searchField.leftViewMode = .always

        recentsTitle.text = "Recent search"
        recentsTitle.font = .preferredFont(forTextStyle: .subheadline)
        recentsTitle.textColor = .secondaryLabel

        tableView.register(RecentSearchCell.self, forCellReuseIdentifier: RecentSearchCell.reuseID)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        tableView.tableFooterView = UIView()
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 52, bottom: 0, right: 16)

        searchButton.setTitle("Search", for: .normal)
        searchButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        searchButton.backgroundColor = .systemBlue
        searchButton.setTitleColor(.white, for: .normal)
        searchButton.layer.cornerRadius = 10
        searchButton.addTarget(self, action: #selector(tapSearch), for: .touchUpInside)


        searchButton.accessibilityIdentifier = "searchButton"  

        [searchField, recentsTitle, tableView, searchButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
    }

    private func setupLayout() {
        let keyboardLG = view.keyboardLayoutGuide // iOS 15+: klavye üstü hizalama

        NSLayoutConstraint.activate([
            searchField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            searchField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchField.heightAnchor.constraint(equalToConstant: 44),

            recentsTitle.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: 12),
            recentsTitle.leadingAnchor.constraint(equalTo: searchField.leadingAnchor),
            recentsTitle.trailingAnchor.constraint(equalTo: searchField.trailingAnchor),

            searchButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchButton.bottomAnchor.constraint(equalTo: keyboardLG.topAnchor, constant: -12),
            searchButton.heightAnchor.constraint(equalToConstant: 52),

            tableView.topAnchor.constraint(equalTo: recentsTitle.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: searchButton.topAnchor, constant: -12)
        ])
    }

    // MARK: - Actions
    @objc private func tapSearch() {
        presenter?.didTapSearch(text: searchField.text)
        view.endEditing(true)
    }
    
    @objc private func openLearned() {
        presenter?.didTapOpenLearned()
    }

}

// MARK: - SearchViewProtocol
extension SearchViewController: SearchViewProtocol {
    func showRecents(_ items: [String]) {
        recents = items
        tableView.reloadData()
    }

    func showEmptyAlert() {
        let a = UIAlertController(title: "Warning", message: "Please enter a word.", preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default))
        present(a, animated: true)
    }

    func setLoading(_ loading: Bool) {
        self.showLoading()
    }
}

// MARK: - Delegates
extension SearchViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        tapSearch()
        return true
    }
}

extension SearchViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { recents.count }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: RecentSearchCell.reuseID,
            for: indexPath
        ) as! RecentSearchCell
        cell.configure(text: recents[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        presenter?.didSelectRecent(at: indexPath.row)
        tableView.deselectRow(at: indexPath, animated: true)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 48 }
}
