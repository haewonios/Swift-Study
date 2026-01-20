//
//  WebCollectionViewCell.swift
//  UIKit-Study
//
//  Created by hyewon on 1/21/26.
//

import UIKit
internal import WebKit
import SnapKit

class WebCollectionViewCell: UICollectionViewCell {
    static let identifier = "WebCollectionViewCell"
    
    weak var delegate: ScrollDelegate?
    private(set) var webView: WKWebView?
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // 셀이 재사용될 때 웹뷰를 제거하여 다른 셀에서 사용할 수 있게 함
        webView?.removeFromSuperview()
        webView = nil
    }
    
    func configure(with webView: WKWebView, delegate: ScrollDelegate?, topInset: CGFloat) {
        self.webView = webView
        self.delegate = delegate
        
        contentView.addSubview(webView)
        webView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 웹뷰의 스크롤 델리게이트를 셀로 연결 (헤더 연동용)
        webView.scrollView.delegate = self
        updateContentInset(top: topInset)
    }
    
    func updateContentInset(top: CGFloat) {
        webView?.scrollView.contentInset = .init(top: top, left: 0, bottom: 0, right: 0)
        webView?.scrollView.scrollIndicatorInsets = .init(top: top, left: 0, bottom: 0, right: 0)
    }
}

extension WebCollectionViewCell: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        delegate?.didScroll(scrollView)
    }
}
