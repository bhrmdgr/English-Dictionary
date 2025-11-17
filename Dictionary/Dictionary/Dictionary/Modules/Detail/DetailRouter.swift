//
//  DetailRouter.swift
//  Dictionary
//

import UIKit

protocol DetailRouterProtocol: AnyObject {
    func showLearnedList(from: UIViewController)
}

final class DetailRouter: DetailRouterProtocol {
    func showLearnedList(from: UIViewController) {
        let vc = LearnedListViewController()
        if let nav = from.navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            from.present(UINavigationController(rootViewController: vc), animated: true)
        }
    }
}
