import SwiftUI

// MARK: - Pure Models
struct PureMenuItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
}

struct PureMenuSection: Identifiable {
    let id = UUID()
    let sectionTitle: String
    let menuItems: [PureMenuItem]
}

struct PureMenuCategory: Identifiable {
    let id = UUID()
    let categoryName: String
    let sections: [PureMenuSection]
}

// MARK: - Main View
struct SampleSwiftUIView: View {
    @Environment(\.dismiss) private var dismiss
    @Namespace private var tabNamespace
    @State private var selectedDayId: UUID?
    
    // 탭바 노출 여부
    @State private var showStickyTab: Bool = false
    
    // 프로그램 방식 스크롤 중인지 여부 (탭 클릭 시 스크롤 감지 로직 차단용)
    @State private var isProgrammaticScroll: Bool = false
    
    // iOS 15 대응 관성 스크롤 강제 중단용 플래그
    @State private var shouldStopScrolling: Bool = false
    
    // 데이터 정의
    let topSections = [
        PureMenuSection(sectionTitle: "🔥 실시간 급상승", menuItems: [
            PureMenuItem(title: "데뷔 못 하면 죽는 병 걸림", subtitle: "아이돌 판타지"),
            PureMenuItem(title: "나 혼자만 레벨업", subtitle: "액션 판타지"),
            PureMenuItem(title: "화산귀환", subtitle: "무협 판타지")
        ]),
        PureMenuSection(sectionTitle: "✨ 오늘의 추천", menuItems: [
            PureMenuItem(title: "전지적 독자 시점", subtitle: "현대 판타지"),
            PureMenuItem(title: "재혼 황후", subtitle: "로맨스 판타지")
        ])
    ]
    
    let weeklyCategories = [
        PureMenuCategory(categoryName: "월", sections: [PureMenuSection(sectionTitle: "📅 월요 웹툰", menuItems: [
            PureMenuItem(title: "참교육", subtitle: "액션"),
            PureMenuItem(title: "신의 탑", subtitle: "판타지"),
            PureMenuItem(title: "뷰티풀 군바리", subtitle: "드라마"),
            PureMenuItem(title: "윈드브레이커", subtitle: "스포츠"),
            PureMenuItem(title: "소녀의 세계", subtitle: "드라마"),
            PureMenuItem(title: "백수세끼", subtitle: "드라마"),
            PureMenuItem(title: "퀘스트지상주의", subtitle: "액션"),
            PureMenuItem(title: "장씨세가 호위무사", subtitle: "무협"),
            PureMenuItem(title: "똑닮은 딸", subtitle: "스릴러"),
            PureMenuItem(title: "유미의 세포들", subtitle: "로맨스")
        ])]),
        PureMenuCategory(categoryName: "화", sections: [PureMenuSection(sectionTitle: "📅 화요 웹툰", menuItems: [
            PureMenuItem(title: "김부장", subtitle: "액션"),
            PureMenuItem(title: "여신강림", subtitle: "로맨스"),
            PureMenuItem(title: "한림체육관", subtitle: "액션"),
            PureMenuItem(title: "사신소년", subtitle: "액션"),
            PureMenuItem(title: "랜덤채팅의 그녀!", subtitle: "드라마"),
            PureMenuItem(title: "멸망 이후의 세계", subtitle: "판타지"),
            PureMenuItem(title: "놓지마 정신줄", subtitle: "개그"),
            PureMenuItem(title: "원주민 공포만화", subtitle: "공포"),
            PureMenuItem(title: "윌유메리미", subtitle: "로맨스"),
            PureMenuItem(title: "집이 없어", subtitle: "드라마"),
            PureMenuItem(title: "몬스터", subtitle: "스릴러")
        ])]),
        PureMenuCategory(categoryName: "수", sections: [PureMenuSection(sectionTitle: "📅 수요 웹툰", menuItems: [
            PureMenuItem(title: "전지적 독자 시점", subtitle: "판타지"),
            PureMenuItem(title: "고수", subtitle: "무협"),
            PureMenuItem(title: "헬퍼 2 : 킬베로스", subtitle: "액션"),
            PureMenuItem(title: "격기 3반", subtitle: "스포츠"),
            PureMenuItem(title: "일렉시드", subtitle: "액션"),
            PureMenuItem(title: "튜토리얼 탑의 고인물", subtitle: "판타지"),
            PureMenuItem(title: "빌드업", subtitle: "스포츠"),
            PureMenuItem(title: "세상에 없는 이웃", subtitle: "스릴러"),
            PureMenuItem(title: "세상은 돈과 권력", subtitle: "드라마"),
            PureMenuItem(title: "가비지타임", subtitle: "스포츠"),
            PureMenuItem(title: "남주의 첫날밤을 가져버렸다", subtitle: "로맨스"),
            PureMenuItem(title: "여주실격!", subtitle: "드라마")
        ])]),
        PureMenuCategory(categoryName: "목", sections: [PureMenuSection(sectionTitle: "📅 목요 웹툰", menuItems: [
            PureMenuItem(title: "더 복서", subtitle: "스포츠"),
            PureMenuItem(title: "기기괴괴", subtitle: "공포"),
            PureMenuItem(title: "연애혁명", subtitle: "로맨스"),
            PureMenuItem(title: "나노마신", subtitle: "무협"),
            PureMenuItem(title: "정글쥬스", subtitle: "판타지"),
            PureMenuItem(title: "무사만리행", subtitle: "무협"),
            PureMenuItem(title: "킬러 배드로", subtitle: "액션"),
            PureMenuItem(title: "만능잡캐", subtitle: "판타지"),
            PureMenuItem(title: "가짜 교육", subtitle: "액션"),
            PureMenuItem(title: "나 혼자만 레벨업", subtitle: "판타지")
        ])]),
        PureMenuCategory(categoryName: "금", sections: [PureMenuSection(sectionTitle: "📅 금요 웹툰", menuItems: [
            PureMenuItem(title: "외모지상주의", subtitle: "드라마"),
            PureMenuItem(title: "갓 오브 하이스쿨", subtitle: "액션"),
            PureMenuItem(title: "나 혼자 만렙 뉴비", subtitle: "판타지"),
            PureMenuItem(title: "광마회생", subtitle: "무협"),
            PureMenuItem(title: "1초", subtitle: "드라마"),
            PureMenuItem(title: "상남자", subtitle: "드라마"),
            PureMenuItem(title: "역대급 영지 설계사", subtitle: "판타지"),
            PureMenuItem(title: "데드퀸", subtitle: "판타지"),
            PureMenuItem(title: "멸망급 먼치킨들의 선생님", subtitle: "판타지"),
            PureMenuItem(title: "대학원생 참교육", subtitle: "액션"),
            PureMenuItem(title: "약한영웅", subtitle: "액션"),
            PureMenuItem(title: "취사병 전설이 되다", subtitle: "드라마"),
            PureMenuItem(title: "서울역 드루이드", subtitle: "판타지")
        ])]),
        PureMenuCategory(categoryName: "토", sections: [PureMenuSection(sectionTitle: "📅 토요 웹툰", menuItems: [
            PureMenuItem(title: "호랑이형님", subtitle: "판타지"),
            PureMenuItem(title: "프리드로우", subtitle: "드라마"),
            PureMenuItem(title: "취향저격 그녀", subtitle: "로맨스"),
            PureMenuItem(title: "취사병 전설이 되다", subtitle: "드라마"),
            PureMenuItem(title: "나이트런", subtitle: "SF"),
            PureMenuItem(title: "망나니 소교주로 환생했다", subtitle: "무협"),
            PureMenuItem(title: "초인의 시대", subtitle: "액션"),
            PureMenuItem(title: "99강둥이", subtitle: "판타지"),
            PureMenuItem(title: "장씨세가 호위무사", subtitle: "무협"),
            PureMenuItem(title: "일상이 로맨스", subtitle: "로맨스"),
            PureMenuItem(title: "무림서부", subtitle: "무협")
        ])]),
        PureMenuCategory(categoryName: "일", sections: [PureMenuSection(sectionTitle: "📅 일요 웹툰", menuItems: [
            PureMenuItem(title: "싸움독학", subtitle: "액션"),
            PureMenuItem(title: "열렙전사", subtitle: "판타지"),
            PureMenuItem(title: "소녀재판", subtitle: "드라마"),
            PureMenuItem(title: "약한영웅", subtitle: "액션"),
            PureMenuItem(title: "입학용병", subtitle: "액션"),
            PureMenuItem(title: "사형소년", subtitle: "액션"),
            PureMenuItem(title: "판사 이한상", subtitle: "드라마"),
            PureMenuItem(title: "일렉시드", subtitle: "액션"),
            PureMenuItem(title: "블랙베베", subtitle: "로맨스"),
            PureMenuItem(title: "닥터 스트레인지", subtitle: "판타지"),
            PureMenuItem(title: "가비지타임", subtitle: "스포츠"),
            PureMenuItem(title: "여신강림", subtitle: "로맨스")
        ])])
    ]
    
    // 상수값 정의
    private let fixedTopHeight: CGFloat = 112 // 헤더(54) + 검색바(58)
    private let tabHeight: CGFloat = 50
    private let visualGap: CGFloat = 20
    
    var body: some View {
        ScrollViewReader { listProxy in
            ZStack(alignment: .top) {
                // --- 1. 스크롤 리스트 (하위 레이어) ---
                ScrollView {
                    VStack(spacing: 0) {
                        // 고정 헤더 영역 확보
                        Color.clear.frame(height: fixedTopHeight)
                        
                        // 상단 섹션
                        VStack(spacing: 30) {
                            ForEach(topSections) { section in
                                VStack(alignment: .leading, spacing: 16) {
                                    Text(section.sectionTitle)
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(Color.primary)
                                        .padding(.horizontal, 20)
                                    
                                    ForEach(section.menuItems) { item in
                                        PureMenuRow(item: item)
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 24)
                        
                        // 요일별 섹션
                        VStack(spacing: 0) {
                            ForEach(weeklyCategories.indices, id: \.self) { index in
                                let category = weeklyCategories[index]
                                VStack(alignment: .leading, spacing: 0) {
                                    
                                    // [스크롤 앵커] 162px = 54(헤더) + 58(검색바) + 50(탭바) 
                                    Color.clear.frame(height: fixedTopHeight + tabHeight)
                                        .id("SECTION_\(index)")
                                    
                                    // 타이틀 및 리스트
                                    VStack(alignment: .leading, spacing: 16) {
                                        Text(category.sections.first?.sectionTitle ?? "")
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundColor(Color.primary)
                                            .padding(.horizontal, 20)
                                            .background(
                                                GeometryReader { geo in
                                                    // [정밀 트리거] 탭바 노출 감지 (상단 112px 기준)
                                                    let outerY = geo.frame(in: .named("outerZStack")).minY
                                                    if index == 0 {
                                                        Color.clear.onChange(of: outerY) { newValue in
                                                            withAnimation(.easeInOut(duration: 0.15)) {
                                                                showStickyTab = newValue <= fixedTopHeight + 5
                                                            }
                                                        }
                                                    }
                                                    
                                                    // [활성 탭 변경 감지] 타이틀이 메뉴 하단(162px)에 도달했을 때 변경
                                                    Color.clear.onChange(of: outerY) { newValue in
                                                        // 탭 클릭으로 인한 자동 스크롤 중에는 무시
                                                        guard !isProgrammaticScroll else { return }
                                                        
                                                        if newValue <= (fixedTopHeight + tabHeight + 5) && newValue > (fixedTopHeight + tabHeight - 50) {
                                                            if selectedDayId != category.id {
                                                                selectedDayId = category.id
                                                            }
                                                        }
                                                    }
                                                }
                                            )
                                        
                                        ForEach(category.sections.first?.menuItems ?? []) { item in
                                            PureMenuRow(item: item)
                                        }
                                    }
                                    .padding(.bottom, visualGap)
                                }
                                // [정밀 보정] 섹션 전체를 위로 끌어올려 간격을 좁히고 스크롤 위치를 162px 지점에 맞춤
                                .padding(.top, -(fixedTopHeight + tabHeight - visualGap))
                            }
                        }
                        
                        Color.clear.frame(height: 200)
                    }
                    // 관성 중단 브릿지 배치
                    .background(ScrollMomentumStopper(shouldStop: $shouldStopScrolling))
                }
                .coordinateSpace(name: "scrollContainer")

                // --- 2. 고정 상단 영역 (오버레이 레이어) ---
                VStack(spacing: 0) {
                    // 고정 헤더 & 검색바
                    VStack(spacing: 0) {
                        HStack {
                            Button(action: { dismiss() }) {
                                Image(systemName: "chevron.left").font(.system(size: 20, weight: .bold)).foregroundColor(Color.primary)
                            }
                            Spacer()
                            Text("Webtoon Today").font(.system(size: 18, weight: .bold))
                            Spacer()
                            Color.clear.frame(width: 24)
                        }
                        .padding(.horizontal, 20).frame(height: 54)
                        
                        HStack {
                            Image(systemName: "magnifyingglass").foregroundColor(Color.secondary)
                            Text("어떤 작품을 찾으시나요?").font(.system(size: 14)).foregroundColor(Color.secondary)
                            Spacer()
                        }
                        .padding(.horizontal, 16).frame(height: 46)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.gray.opacity(0.1)))
                        .padding(.horizontal, 20).padding(.bottom, 12)
                    }
                    .background(Color.white)
                    
                    if showStickyTab {
                        ScrollViewReader { tabProxy in
                            VStack(spacing: 0) {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 30) {
                                        ForEach(0..<weeklyCategories.count, id: \.self) { index in
                                            let category = weeklyCategories[index]
                                            Button {
                                                // 1. 관성을 즉시 멈춤 (iOS 15 호환 방식)
                                                shouldStopScrolling = true
                                                isProgrammaticScroll = true
                                                selectedDayId = category.id
                                                
                                                let targetId = "SECTION_\(index)"
                                                
                                                // 2. 확실하게 관성이 멈춘 후(0.1초 뒤) 이동 명령
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                                        listProxy.scrollTo(targetId, anchor: .top)
                                                    }
                                                    
                                                    // 3. 이동 완료 후 감지 로직 재활성화
                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                                        isProgrammaticScroll = false
                                                    }
                                                }
                                            } label: {
                                                VStack(spacing: 8) {
                                                    Text(category.categoryName).font(.system(size: 16, weight: selectedDayId == category.id ? .bold : .medium)).foregroundColor(selectedDayId == category.id ? Color.blue : Color.primary)
                                                    if selectedDayId == category.id {
                                                        Capsule().fill(Color.blue).frame(width: 20, height: 3).matchedGeometryEffect(id: "activeDayTab", in: tabNamespace)
                                                    } else {
                                                        Capsule().fill(Color.clear).frame(width: 20, height: 3)
                                                    }
                                                }
                                            }
                                            .id("TAB_\(category.id)")
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                                .frame(height: tabHeight).background(Color.white)
                                Divider()
                            }
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .onChange(of: selectedDayId) { newId in
                                if let newId = newId {
                                    withAnimation { tabProxy.scrollTo("TAB_\(newId)", anchor: .center) }
                                }
                            }
                        }
                    }
                }
                .zIndex(10)
            }
            .coordinateSpace(name: "outerZStack")
        }
        .background(Color.white.ignoresSafeArea())
        .navigationBarHidden(true)
        .onAppear {
            if selectedDayId == nil {
                selectedDayId = weeklyCategories.first?.id
            }
        }
    }
}

// MARK: - Internal Subviews
struct PureMenuRow: View {
    let item: PureMenuItem
    var body: some View {
        HStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 12).fill(LinearGradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 64, height: 84).overlay(Image(systemName: "book.closed").foregroundColor(Color.blue.opacity(0.3)))
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title).font(.system(size: 16, weight: .bold)).foregroundColor(Color.primary)
                Text(item.subtitle).font(.system(size: 13)).foregroundColor(Color.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)).foregroundColor(Color.gray.opacity(0.2))
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Helper Components
struct ScrollMomentumStopper: UIViewRepresentable {
    @Binding var shouldStop: Bool
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        if shouldStop {
            DispatchQueue.main.async {
                var current: UIView? = uiView
                while current != nil {
                    if let scrollView = current as? UIScrollView {
                        // 현재 위치에서 contentOffset을 다시 설정하여 관성(momentum)을 제거
                        scrollView.setContentOffset(scrollView.contentOffset, animated: false)
                        break
                    }
                    current = current?.superview
                }
                shouldStop = false
            }
        }
    }
}

#Preview {
    SampleSwiftUIView()
}
