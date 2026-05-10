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
        PureMenuCategory(categoryName: "수", sections: [PureMenuSection(sectionTitle: "📅 수요 웹툰", menuItems: [PureMenuItem(title: "고수", subtitle: "무협"), PureMenuItem(title: "유미의 세포들", subtitle: "로맨스")])]),
        PureMenuCategory(categoryName: "목", sections: [PureMenuSection(sectionTitle: "📅 목요 웹툰", menuItems: [PureMenuItem(title: "더 복서", subtitle: "스포츠"), PureMenuItem(title: "기기괴괴", subtitle: "공포")])]),
        PureMenuCategory(categoryName: "금", sections: [PureMenuSection(sectionTitle: "📅 금요 웹툰", menuItems: [PureMenuItem(title: "외모지상주의", subtitle: "학원"), PureMenuItem(title: "갓 오브 하이스쿨", subtitle: "액션")])]),
        PureMenuCategory(categoryName: "토", sections: [PureMenuSection(sectionTitle: "📅 토요 웹툰", menuItems: [PureMenuItem(title: "호랑이형님", subtitle: "판타지"), PureMenuItem(title: "프리드로우", subtitle: "학원")])]),
        PureMenuCategory(categoryName: "일", sections: [PureMenuSection(sectionTitle: "📅 일요 웹툰", menuItems: [PureMenuItem(title: "싸움독학", subtitle: "액션"), PureMenuItem(title: "열렙전사", subtitle: "판타지")])])
    ]
    
    private let stickyTabHeight: CGFloat = 50
    
    var body: some View {
        ScrollViewReader { listProxy in
            ScrollView {
                // 리스트 내부에는 이제 어떠한 수동 Spacer도 없습니다.
                VStack(spacing: 0) {
                    // 1. 상단 섹션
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
                    
                    // [탭바 노출 트리거]
                    GeometryReader { geo in
                        let minY = geo.frame(in: .named("scrollContainer")).minY
                        Color.clear.onChange(of: minY) { newValue in
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showStickyTab = newValue <= 10
                            }
                        }
                    }
                    .frame(height: 0)
                    
                    // 2. 요일별 섹션
                    VStack(spacing: 40) { // 요일 간 간격만 쾌적하게 40px로 유지
                        ForEach(weeklyCategories) { category in
                            VStack(alignment: .leading, spacing: 16) {
                                // 요일 타이틀
                                Text(category.sections.first?.sectionTitle ?? "")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(Color.primary)
                                    .padding(.horizontal, 20)
                                    .id(category.id) // 타이틀 자체를 ID로 지정
                                
                                ForEach(category.sections.first?.menuItems ?? []) { item in
                                    PureMenuRow(item: item)
                                }
                            }
                            .background(
                                // [스크롤 위치 감지]
                                GeometryReader { geo in
                                    let minY = geo.frame(in: .named("scrollContainer")).minY
                                    Color.clear.onChange(of: minY) { newValue in
                                        if newValue <= 10 && newValue > -100 {
                                            if selectedDayId != category.id {
                                                selectedDayId = category.id
                                            }
                                        }
                                    }
                                }
                            )
                        }
                    }
                    .padding(.vertical, 20)
                    
                    Color.clear.frame(height: 100)
                }
            }
            .coordinateSpace(name: "scrollContainer")
            .background(Color.white)
            // --- 3. [핵심] 상단 고정 영역을 Safe Area Inset으로 관리 ---
            // 이렇게 하면 리스트 내부에 Spacer를 넣지 않아도 시스템이 자동으로 타이틀 위치를 잡아줍니다.
            .safeAreaInset(edge: .top, spacing: 0) {
                VStack(spacing: 0) {
                    // 고정 헤더 & 검색바
                    VStack(spacing: 0) {
                        HStack {
                            Button(action: { dismiss() }) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(Color.primary)
                            }
                            Spacer()
                            Text("Webtoon Today")
                                .font(.system(size: 18, weight: .bold))
                            Spacer()
                            Color.clear.frame(width: 24)
                        }
                        .padding(.horizontal, 20)
                        .frame(height: 54)
                        
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(Color.secondary)
                            Text("어떤 작품을 찾으시나요?")
                                .font(.system(size: 14))
                                .foregroundColor(Color.secondary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 46)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.gray.opacity(0.1)))
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)
                    }
                    .background(Color.white)
                    
                    // 조건부 플로팅 탭바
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
                                                    Text(category.categoryName)
                                                        .font(.system(size: 16, weight: selectedDayId == category.id ? .bold : .medium))
                                                        .foregroundColor(selectedDayId == category.id ? Color.blue : Color.primary)
                                                    
                                                    if selectedDayId == category.id {
                                                        Capsule()
                                                            .fill(Color.blue)
                                                            .frame(width: 20, height: 3)
                                                            .matchedGeometryEffect(id: "activeDayTab", in: tabNamespace)
                                                    } else {
                                                        Capsule()
                                                            .fill(Color.clear)
                                                            .frame(width: 20, height: 3)
                                                    }
                                                }
                                            }
                                            .id("TAB_\(category.id)")
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                                .frame(height: stickyTabHeight)
                                .background(Color.white)
                                
                                Divider()
                            }
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .onChange(of: selectedDayId) { newId in
                                if let newId = newId {
                                    withAnimation {
                                        tabProxy.scrollTo("TAB_\(newId)", anchor: .center)
                                    }
                                }
                            }
                        }
                    }
                }
            }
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
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 64, height: 84)
                .overlay(Image(systemName: "book.closed").foregroundColor(Color.blue.opacity(0.3)))
            
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.primary)
                Text(item.subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(Color.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color.gray.opacity(0.2))
        }
        .padding(.horizontal, 20)
    }
}

#Preview {
    SampleSwiftUIView()
}
