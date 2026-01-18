import UIKit
import SwiftUI
import SnapKit
import Then
import Combine

class HeaderViewModel: ObservableObject {
    @Published var selection: Int = 0
    @Published var scrollOffset: CGFloat = 0
}

class HostingViewController: UIViewController {
    
    // MARK: - Properties
    private let viewModel = HeaderViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // 헤더 높이 상수
    private let navHeight: CGFloat = 44
    private let menuHeight: CGFloat = 50
    // SafeAreaTop은 viewDidLoad 시점에 정확하지 않을 수 있어 viewDidLayoutSubviews에서 갱신하거나 계산
    private var headerFullHeight: CGFloat {
        let safeArea = view.safeAreaInsets.top
        return safeArea + navHeight + menuHeight
    }
    
    // MARK: - UI Components
    
    private var headerHostingController: UIHostingController<StickyHeaderView>?
    
    private let pageViewController = UIPageViewController(transitionStyle: .scroll, navigationOrientation: .horizontal)
    
    private lazy var viewControllers: [UIViewController] = {
        let aVC = AViewController()
        aVC.delegate = self // ScrollDelegate 연결
        return [aVC, BViewController(), CViewController()]
    }()
    
    private var currentIndex: Int = 0
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        setupPageViewController()
        setupHeaderView()
        bindViewModel()
    }
    
    // SafeArea 변경 대응 (초기 진입 시 등)
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 헤더 뷰의 safeAreaTop 값이 바뀌어야 한다면, 여기서 업데이트 로직 필요
        // 하지만 UIHostingController가 알아서 처리해주기도 함.
        // 다만 AViewController의 topInset을 정확히 맞추려면 여기서 계산하는게 좋음
        updateContentInsets()
    }
    
    private func updateContentInsets() {
        // 모든 자식 뷰컨트롤러의 스크롤뷰 Inset 업데이트
        let height = headerFullHeight
        
        // 특히 AViewController
        if let aVC = viewControllers.first as? AViewController,
           let scrollView = aVC.view.subviews.first(where: { $0 is UIScrollView }) as? UIScrollView {
            
            // 이미 설정되어 있으면 pass (무한 루프 방지)
            if scrollView.contentInset.top != height {
                scrollView.contentInset = .init(top: height, left: 0, bottom: 0, right: 0)
                scrollView.scrollIndicatorInsets = .init(top: height, left: 0, bottom: 0, right: 0)
                // 초기 오프셋 설정 (제일 처음 한 번만)
                if scrollView.contentOffset.y == 0 {
                     scrollView.contentOffset = .init(x: 0, y: -height)
                }
            }
        }
    }
    
    // MARK: - Setup
    
    private func setupPageViewController() {
        addChild(pageViewController)
        view.addSubview(pageViewController.view)
        
        pageViewController.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        pageViewController.didMove(toParent: self)
        pageViewController.dataSource = self
        pageViewController.delegate = self
        
        if let firstVC = viewControllers.first {
            pageViewController.setViewControllers([firstVC], direction: .forward, animated: false)
        }
    }
    
    private func setupHeaderView() {
        var headerView = StickyHeaderView(viewModel: viewModel)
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
    
    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        // Safe Area가 확정되거나 변경되었을 때 SwiftUI 뷰 업데이트
        updateHeaderViewRoot()
    }
    
    private func updateHeaderViewRoot() {
        var headerView = StickyHeaderView(viewModel: viewModel)
        headerView.backAction = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        
        headerHostingController?.rootView = headerView
    }
    
    private func bindViewModel() {
        // ViewModel(SwiftUI) -> UIKit(PageVC) 연동
        // 탭 선택이 변경되면 페이지 이동
        viewModel.$selection
            .removeDuplicates()
            .sink { [weak self] index in
                self?.movePage(to: index)
            }
            .store(in: &cancellables)
    }
    
    // SwiftUI 탭 터치 시 호출됨
    private func movePage(to index: Int) {
        // 범위 체크 및 현재 페이지 체크
        guard index >= 0, index < viewControllers.count else { return }
        if index == currentIndex { return }
        
        let direction: UIPageViewController.NavigationDirection = index > currentIndex ? .forward : .reverse
        pageViewController.setViewControllers([viewControllers[index]], direction: direction, animated: true) { [weak self] _ in
            self?.currentIndex = index
        }
    }
}

// MARK: - Delegate Extensions

extension HostingViewController: UIPageViewControllerDataSource, UIPageViewControllerDelegate {
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let index = viewControllers.firstIndex(of: viewController), index > 0 else { return nil }
        return viewControllers[index - 1]
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let index = viewControllers.firstIndex(of: viewController), index < viewControllers.count - 1 else { return nil }
        return viewControllers[index + 1]
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        if completed,
           let visibleVC = pageViewController.viewControllers?.first,
           let index = viewControllers.firstIndex(of: visibleVC) {
            
            currentIndex = index
            // UIKit 페이지 스와이프 -> SwiftUI 탭 선택 상태 업데이트
            viewModel.selection = index
        }
    }
}

// 스크롤 연동 핵심
extension HostingViewController: ScrollDelegate {
    func didScroll(_ scrollView: UIScrollView) {
        let height = headerFullHeight
        let defaultOffset = -height
        let currentOffset = scrollView.contentOffset.y
        let scrollDiff = currentOffset - defaultOffset // 스크롤 내린 거리
        
        // 네비바 숨김 계산
        // 범위: -navHeight(숨김) ~ 0(보임)
        let newOffset = max(-navHeight, min(0, -scrollDiff))
        
        // SwiftUI 상태 업데이트 -> 헤더 Offset 변경
        viewModel.scrollOffset = newOffset
    }
}
