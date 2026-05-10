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
        PureMenuCategory(categoryName: "월", sections: [PureMenuSection(sectionTitle: "📅 월요 웹툰", menuItems: [PureMenuItem(title: "참교육", subtitle: "액션"), PureMenuItem(title: "신의 탑", subtitle: "판타지")])]),
        PureMenuCategory(categoryName: "화", sections: [PureMenuSection(sectionTitle: "📅 화요 웹툰", menuItems: [PureMenuItem(title: "김부장", subtitle: "액션"), PureMenuItem(title: "여신강림", subtitle: "로맨스")])]),
        PureMenuCategory(
            categoryName: "수",
            sections: [PureMenuSection(
                sectionTitle: "📅 수요 웹툰",
                menuItems: [
                    PureMenuItem(title: "고수", subtitle: "무협"),
                    PureMenuItem(title: "유미의 세포들", subtitle: "로맨스"),
                    PureMenuItem(title: "풋사과", subtitle: "로맨스")
                ]
            )]
        ),
        PureMenuCategory(categoryName: "목", sections: [PureMenuSection(sectionTitle: "📅 목요 웹툰", menuItems: [PureMenuItem(title: "더 복서", subtitle: "스포츠"), PureMenuItem(title: "기기괴괴", subtitle: "공포")])]),
        PureMenuCategory(categoryName: "금", sections: [PureMenuSection(sectionTitle: "📅 금요 웹툰", menuItems: [PureMenuItem(title: "외모지상주의", subtitle: "학원"), PureMenuItem(title: "갓 오브 하이스쿨", subtitle: "액션")])]),
        PureMenuCategory(categoryName: "토", sections: [PureMenuSection(sectionTitle: "📅 토요 웹툰", menuItems: [PureMenuItem(title: "호랑이형님", subtitle: "판타지"), PureMenuItem(title: "프리드로우", subtitle: "학원")])]),
        PureMenuCategory(categoryName: "일", sections: [PureMenuSection(sectionTitle: "📅 일요 웹툰", menuItems: [PureMenuItem(title: "싸움독학", subtitle: "액션"), PureMenuItem(title: "열렙전사", subtitle: "판타지")])])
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
                                        .id(category.id)
                                    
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
                                        ForEach(weeklyCategories) { category in
                                            Button {
                                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                                    selectedDayId = category.id
                                                    listProxy.scrollTo(category.id, anchor: .top)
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

#Preview {
    SampleSwiftUIView()
}
