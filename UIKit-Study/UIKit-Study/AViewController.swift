//
//  AViewController.swift
//  FacebookMe
//
//  Created by hyewon on 1/18/26.
//

import UIKit
import SnapKit
import Then

protocol ScrollDelegate: AnyObject {
    func didScroll(_ scrollView: UIScrollView)
}

class AViewController: UIViewController {
    
    weak var delegate: ScrollDelegate?
    private let scrollView = UIScrollView()
    
    private let stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 20
        $0.alignment = .fill
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        view.addSubview(scrollView)
        scrollView.addSubview(stackView)
        
        scrollView.delegate = self
        
        // 헤더 영역 확보 (상태바 + 네비바 44 + 탭바 50 = 약 140)
        let headerHeight: CGFloat = 140
        scrollView.contentInset = .init(top: headerHeight, left: 0, bottom: 0, right: 0)
        scrollView.scrollIndicatorInsets = .init(top: headerHeight, left: 0, bottom: 0, right: 0)
        scrollView.contentOffset = .init(x: 0, y: -headerHeight)
        
        scrollView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        stackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalToSuperview() // 세로 스크롤을 위해 가로 길이는 고정
        }
        
        // 스크롤 확인을 위한 더미 데이터 생성
        for i in 1...20 {
            let label = UILabel().then {
                $0.text = "스크롤 테스트 Row \(i)"
                $0.textAlignment = .center
                $0.font = .systemFont(ofSize: 18, weight: .medium)
                $0.backgroundColor = .systemGray6
                $0.heightAnchor.constraint(equalToConstant: 80).isActive = true
            }
            stackView.addArrangedSubview(label)
        }
    }
}

extension AViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        delegate?.didScroll(scrollView)
    }
}
