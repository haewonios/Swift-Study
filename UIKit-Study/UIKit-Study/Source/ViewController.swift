//
//  ViewController.swift
//  UIKit-Study
//
//  Created by hyewon on 1/18/26.
//

import UIKit
import SnapKit
import Then

class ViewController: UIViewController {
    
    private let menuContainerView = UIView().then {
        $0.backgroundColor = .white
    }
    
    private let stackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillEqually
    }
    
    private let indicatorView = UIView().then {
        $0.backgroundColor = .systemBlue
    }
    
    private let pageViewController = UIPageViewController(transitionStyle: .scroll, navigationOrientation: .horizontal)
    private lazy var viewControllers: [UIViewController] = {
        let aViewController = AViewController()
        aViewController.delegate = self
        return [aViewController, BViewController(), CViewController()]
    }()
    
    // UI Elements for Sticky Header
    private let customNavigationBar = UIView().then {
        $0.backgroundColor = .white
    }
    
    private let titleLabel = UILabel().then {
        $0.text = "페이지뷰컨트롤러"
        $0.font = .boldSystemFont(ofSize: 17)
        $0.textAlignment = .center
    }
    
    private lazy var backButton = UIButton(type: .system).then {
        $0.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        $0.tintColor = .black
        $0.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
    }
    
    private let statusBarBackgroundView = UIView().then {
        $0.backgroundColor = .white
    }
    
    private var customNavBarTopConstraint: SnapKit.Constraint?
    private let navHeight: CGFloat = 44
    private let menuHeight: CGFloat = 50
    
    private var currentIndex: Int = 0
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupLayout()
        configureViewControllers()
    }
    
    private func setupLayout() {
        addChild(pageViewController)
        view.addSubview(pageViewController.view)
        
        view.addSubview(statusBarBackgroundView)
        view.addSubview(customNavigationBar)
        view.addSubview(menuContainerView)
        
        customNavigationBar.addSubview(titleLabel)
        customNavigationBar.addSubview(backButton)
        
        menuContainerView.addSubview(stackView)
        menuContainerView.addSubview(indicatorView)
        
        pageViewController.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        statusBarBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.top)
        }
        
        customNavigationBar.snp.makeConstraints { make in
            self.customNavBarTopConstraint = make.top.equalTo(view.safeAreaLayoutGuide.snp.top).constraint
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(navHeight)
        }
        
        titleLabel.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
        
        backButton.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(44)
        }
        
        menuContainerView.snp.makeConstraints { make in
            make.top.equalTo(customNavigationBar.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(menuHeight)
        }
        
        // 메뉴 버튼 생성 및 추가
        for i in 0 ..< viewControllers.count {
            let button = UIButton(type: .system).then {
                $0.setTitle("메뉴 \(i+1)", for: .normal)
                $0.setTitleColor(.black, for: .normal)
                $0.tag = i
                $0.addTarget(self, action: #selector(menuTapped(_:)), for: .touchUpInside)
            }
            stackView.addArrangedSubview(button)
        }
        
        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        indicatorView.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.height.equalTo(3)
            make.width.equalToSuperview().dividedBy(viewControllers.count)
            make.leading.equalToSuperview()
        }
    }
    
    private func configureViewControllers() {
        pageViewController.didMove(toParent: self)
        pageViewController.dataSource = self
        pageViewController.delegate = self
        
        if let firstVC = viewControllers.first {
            pageViewController.setViewControllers([firstVC], direction: .forward, animated: true)
        }
        
        // 내부 스크롤뷰 대리자 연결 (실시간 바 이동용)
        if let scrollView = pageViewController.view.subviews.first(where: { $0 is UIScrollView }) as? UIScrollView {
            scrollView.delegate = self
        }
    }
    
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func menuTapped(_ sender: UIButton) {
        let index = sender.tag
        
        // 버튼 탭 시에는 스크롤 델리게이트가 호출되지 않을 수 있으므로 수동으로 인디케이터 이동
        let width = view.frame.width / CGFloat(viewControllers.count)
        
        // 현재 인덱스와 비교하여 애니메이션 방향 결정
        let direction: UIPageViewController.NavigationDirection = index > currentIndex ? .forward : .reverse
        
        pageViewController.setViewControllers([viewControllers[index]], direction: direction, animated: true) { [weak self] _ in
            self?.currentIndex = index
        }
        
        // 인디케이터 애니메이션
        UIView.animate(withDuration: 0.3) {
            self.indicatorView.snp.updateConstraints {
                $0.leading.equalToSuperview().offset(width * CGFloat(index))
            }
            self.view.layoutIfNeeded()
        }
    }
}

extension ViewController: UIPageViewControllerDataSource, UIPageViewControllerDelegate {
    // UIPageViewControllerDataSource
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let index = viewControllers.firstIndex(of: viewController), index > 0 else {
            return nil
        }
        return viewControllers[index - 1]
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let index = viewControllers.firstIndex(of: viewController), index < viewControllers.count - 1 else {
            return nil
        }
        return viewControllers[index + 1]
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        if completed,
           let currentVC = pageViewController.viewControllers?.first,
           let index = viewControllers.firstIndex(of: currentVC) {
            currentIndex = index
        }
    }
}

extension ViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // 탭 버튼 클릭으로 인한 애니메이션 중에는 스크롤 처리를 하지 않음 (선택 사항)
        // 여기서는 간단하게 상시 처리
        
        let width = view.frame.width
        let currentOffset = scrollView.contentOffset.x
        
        // UIPageViewController(.scroll)의 내부 ScrollView는
        // [이전 뷰, 현재 뷰, 다음 뷰] 구조로 되어 있어 현재 뷰의 offset은 width(화면 너비)와 같습니다.
        // 따라서 (currentOffset - width) / width 로 이동 비율(-1.0 ~ 1.0)을 구합니다.
        
        let scrollRatio = (currentOffset - width) / width
        
        // 인디케이터가 이동해야 할 위치 계산
        // (현재 인덱스 + 이동 비율) * 탭 하나의 너비
        let tabWidth = width / CGFloat(viewControllers.count)
        let indicatorPosition = (CGFloat(currentIndex) + scrollRatio) * tabWidth
        
        indicatorView.snp.updateConstraints {
            $0.leading.equalToSuperview().offset(indicatorPosition)
        }
    }
}

extension ViewController: ScrollDelegate {
    func didScroll(_ scrollView: UIScrollView) {
        let safeAreaTop = view.safeAreaInsets.top
        let headerFullHeight = safeAreaTop + navHeight + menuHeight
        
        // contentInset으로 인해 스크롤 초기값은 -headerFullHeight 임
        let defaultOffset = -headerFullHeight
        let currentOffset = scrollView.contentOffset.y
        let scrollDiff = currentOffset - defaultOffset
        
        // 스크롤 내릴 때(diff > 0) 네비바를 위로 올려서(-navHeight) 숨김
        // 범위: -navHeight(완전 숨김) ~ 0(완전 보임)
        let newConstant = max(-navHeight, min(0, -scrollDiff))
        
        customNavBarTopConstraint?.update(offset: newConstant)
    }
}
