//
//  SearchRouter.swift
//  Dictionary
//

import UIKit


protocol SearchRouterInput: AnyObject {
    func routeToDetail(with word: String)
    func routeToLearnedList()
}

final class SearchRouter: SearchRouterInput {
    weak var viewController: UIViewController?

    func routeToDetail(with word: String) {
        let vc = DetailViewController(word: word)
        if let nav = viewController?.navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            viewController?.present(UINavigationController(rootViewController: vc), animated: true)
        }
    }

    func routeToLearnedList() {
        let vc = LearnedListViewController()
        if let nav = viewController?.navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            viewController?.present(UINavigationController(rootViewController: vc), animated: true)
        }
    }
}
