//
//  NewViewController.swift
//  UIKit-Study
//
//  Created by hyewon on 1/21/26.
//

import UIKit
import SwiftUI
import SnapKit
import Then
import Combine
internal import WebKit

class NewViewController: UIViewController {

    // MARK: - Properties
    private let viewModel = NewHeaderViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    private let navHeight: CGFloat = 44
    private let menuHeight: CGFloat = 50
    
    private var headerFullHeight: CGFloat {
        let safeArea = view.safeAreaInsets.top
        return safeArea + navHeight + menuHeight
    }
    
    private var lastHeaderFullHeight: CGFloat = 0
    private var isHorizontalScrolling = false

    // 웹뷰를 미리 생성하여 유지함 (상태 보존 및 성능 향상)
    private lazy var webViews: [WKWebView] = {
        return viewModel.items.map { item in
            let config = WKWebViewConfiguration()
            let webView = WKWebView(frame: .zero, configuration: config)
            webView.scrollView.contentInsetAdjustmentBehavior = .never
            webView.backgroundColor = .white
            webView.isOpaque = false
            
            if let url = item.link {
                webView.load(URLRequest(url: url))
            }
            return webView
        }
    }()

    // MARK: - UI Components
    private var headerHostingController: UIHostingController<NewHeaderView>?
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.isPagingEnabled = true
        cv.showsHorizontalScrollIndicator = false
        cv.register(WebCollectionViewCell.self, forCellWithReuseIdentifier: WebCollectionViewCell.identifier)
        cv.delegate = self
        cv.dataSource = self
        cv.backgroundColor = .white
        cv.contentInsetAdjustmentBehavior = .never
        return cv
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        setupCollectionView()
        setupHeaderView()
        bindViewModel()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        let currentHeight = headerFullHeight
        if lastHeaderFullHeight != currentHeight {
            lastHeaderFullHeight = currentHeight
            updateAllWebViewsInset(top: currentHeight)
        }
    }
    
    private func updateAllWebViewsInset(top: CGFloat) {
        webViews.forEach { webView in
            webView.scrollView.contentInset = .init(top: top, left: 0, bottom: 0, right: 0)
            webView.scrollView.scrollIndicatorInsets = .init(top: top, left: 0, bottom: 0, right: 0)
        }
    }

    // MARK: - Setup
    private func setupCollectionView() {
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupHeaderView() {
        var headerView = NewHeaderView(viewModel: viewModel)
        headerView.backAction = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        
        let hostingVC = UIHostingController(rootView: headerView)
        hostingVC.view.backgroundColor = .clear 
        
        addChild(hostingVC)
        view.addSubview(hostingVC.view)
        
        hostingVC.view.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        hostingVC.didMove(toParent: self)
        self.headerHostingController = hostingVC
    }

    private func bindViewModel() {
        viewModel.$selection
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] index in
                self?.scrollToIndex(index)
            }
            .store(in: &cancellables)
    }

    private func scrollToIndex(_ index: Int) {
        let pageWidth = collectionView.frame.width
        guard pageWidth > 0 else { return }
        
        // 가로 스크롤 시작됨을 알림 (헤더 변화 차단)
        isHorizontalScrolling = true
        
        let targetOffset = CGFloat(index) * pageWidth
        if abs(collectionView.contentOffset.x - targetOffset) > 1 {
            collectionView.setContentOffset(CGPoint(x: targetOffset, y: 0), animated: true)
        } else {
            isHorizontalScrolling = false
        }
    }

    /// 웹뷰의 스크롤 위치에 따라 헤더(네비바 + 탭바)의 Y축 오프셋을 계산하고 업데이트합니다.
    private func updateHeaderOffset(with scrollView: UIScrollView) {
        // 1. 헤더가 차지하는 전체 높이 (상태바 + 네비바 + 탭바)
        let height = headerFullHeight
        
        // 2. 웹뷰의 초기 스크롤 위치 (ContentInset 때문에 -height에서 시작함)
        let defaultOffset = -height
        
        // 3. 현재 스크롤된 실제 좌표값 (위로 올릴수록 점점 커짐)
        let currentOffset = scrollView.contentOffset.y
        
        // 4. 초기 위치로부터 사용자가 실제로 '위로 밀어 올린' 거리
        let scrollDiff = currentOffset - defaultOffset
        
        // 5. 헤더 오프셋 결정:
        // - min(0, ...): 아래로 당길 때는 헤더가 내려오지 않고 0에 고정되게 함 (Bounce 시 고정)
        // - max(-navHeight, ...): 네비게이션 바 높이만큼만 위로 숨김. 탭바는 그대로 남아있도록 제한.
        let newOffset = max(-navHeight, min(0, -scrollDiff))
        
        // 6. 가로 페이징 중에는 헤더가 튀지 않도록 가로 스크롤 플래그가 꺼져 있을 때만 SwiftUI 뷰모델에 반영
        if !isHorizontalScrolling {
            viewModel.scrollOffset = newOffset
        }
    }

    private func updateSelection() {
        let pageWidth = collectionView.frame.width
        guard pageWidth > 0 else { return }
        let index = Int((collectionView.contentOffset.x + pageWidth / 2) / pageWidth)
        
        if viewModel.selection != index {
            viewModel.selection = index
        }
        // 페이지가 확정되어도 헤더를 강제로 맞추지 않고 그대로 둡니다.
    }
}

// MARK: - CollectionView DataSource & Delegate
extension NewViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return webViews.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: WebCollectionViewCell.identifier, for: indexPath) as? WebCollectionViewCell else {
            return UICollectionViewCell()
        }
        let webView = webViews[indexPath.item]
        cell.configure(with: webView, delegate: self, topInset: headerFullHeight)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return collectionView.bounds.size
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        if scrollView == self.collectionView {
            isHorizontalScrolling = true
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView == self.collectionView {
            isHorizontalScrolling = true
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if scrollView == self.collectionView {
            isHorizontalScrolling = false
            updateSelection()
        }
    }
    
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        if scrollView == self.collectionView {
            isHorizontalScrolling = false
            updateSelection()
        }
    }
}

// MARK: - ScrollDelegate (Web View Scroll)
extension NewViewController: ScrollDelegate {
    func didScroll(_ scrollView: UIScrollView) {
        guard scrollView != self.collectionView else { return }
        
        // 가로 스크롤 중에는 절대 헤더를 건드리지 않습니다.
        guard !isHorizontalScrolling else { return }
        
        let currentIndex = viewModel.selection
        guard currentIndex < webViews.count,
              scrollView == webViews[currentIndex].scrollView else { return }
        
        // 고의적인 수직 스크롤(사용자 드래그/관성)일 때만 헤더를 움직입니다.
        if scrollView.isDragging || scrollView.isDecelerating {
            updateHeaderOffset(with: scrollView)
        }
    }
}
