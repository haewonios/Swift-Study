import UIKit
internal import WebKit
import SnapKit

class BaseWebViewController: UIViewController {
    
    var webView: WKWebView!
    weak var delegate: ScrollDelegate?
    private var url: URL?
    
    init(url: URL?) {
        self.url = url
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupWebView()
        loadRequest()
    }
    
    private func setupWebView() {
        let configuration = WKWebViewConfiguration()
        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
        webView.scrollView.delegate = self
        
        view.addSubview(webView)
        webView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func loadRequest() {
        guard let url = url else { return }
        guard webView != nil else { return } // Added check for webView
        let request = URLRequest(url: url)
        webView.load(request)
    }
    
    func updateContentInset(top: CGFloat) {
        guard isViewLoaded else { return }
        webView.scrollView.contentInset = .init(top: top, left: 0, bottom: 0, right: 0)
        webView.scrollView.scrollIndicatorInsets = .init(top: top, left: 0, bottom: 0, right: 0)
    }
}

extension BaseWebViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        delegate?.didScroll(scrollView)
    }
}
