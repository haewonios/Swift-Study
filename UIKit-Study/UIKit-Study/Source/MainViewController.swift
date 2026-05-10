//
//  MainViewController.swift
//  UIKit-Study
//
//  Created by hyewon on 1/18/26.
//

import UIKit
import SnapKit
import Then
import SwiftUI

class MainViewController: UIViewController {
    
    private let items: [(String, UIViewController)] = [
        ("🌱 PageViewController", ViewController()),
        ("🔥 SwiftUI Header + PageViewController", HostingViewController()),
        ("✨ New ViewController", NewViewController()),
        ("💎 SwiftUI Sample View", UIHostingController(rootView: SampleSwiftUIView()))
    ]
    
    let navHeight: CGFloat = 44
    
    // UI Elements for Sticky Header
    private let customNavigationBar = UIView().then {
        $0.backgroundColor = .white
    }
    
    private let titleLabel = UILabel().then {
        $0.text = "👽 메인"
        $0.font = .boldSystemFont(ofSize: 17)
        $0.textAlignment = .center
    }
    
    private lazy var tableView = UITableView().then {
        $0.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        $0.delegate = self
        $0.dataSource = self
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupLayout()
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    private func setupLayout() {
        view.addSubview(customNavigationBar)
        view.addSubview(tableView)
        
        customNavigationBar.addSubview(titleLabel)
        
        customNavigationBar.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(navHeight)
        }
        
        titleLabel.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
        
        tableView.snp.makeConstraints {
            $0.top.equalTo(customNavigationBar.snp.bottom)
            $0.leading.trailing.bottom.equalToSuperview()
        }
    }
}

extension MainViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = items[indexPath.row].0
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
            let vc = items[indexPath.row].1
            navigationController?.pushViewController(vc, animated: true)
    }
}
