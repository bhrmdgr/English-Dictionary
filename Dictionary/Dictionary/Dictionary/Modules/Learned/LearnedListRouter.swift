//
//  LearnedListRouter.swift
//  Dictionary
//

import UIKit


protocol LearnedListRouterProtocol: AnyObject {
    func showDetail(from: UIViewController, word: String)
}

final class LearnedListRouter: LearnedListRouterProtocol {
    func showDetail(from: UIViewController, word: String) {
        let vc = DetailViewController(word: word)
        if let nav = from.navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            from.present(UINavigationController(rootViewController: vc), animated: true)
        }
    }
}
