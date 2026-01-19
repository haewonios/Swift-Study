import SwiftUI

struct StickyHeaderView: View {
    @ObservedObject var viewModel: HeaderViewModel
    
    let navHeight: CGFloat = 44
    let menuHeight: CGFloat = 50
    var backAction: (() -> Void)?
    
    var body: some View {
        // ZStack 대신 VStack을 사용하여 높이가 내용물만큼만 잡히도록 함
        VStack(spacing: 0) {
            // 헤더 컨텐츠 그룹
            VStack(spacing: 0) {
                // 네비게이션 바 + 상태바 여백 (상태바 영역은 safeArea 내부에 포함됨)
                VStack(spacing: 0) {
                    // 상태바 영역을 채워주기 위한 상단 Padding 겸 배경
                    // 이 영역이 있어야 위로 당길 때(Bounce) 배경이 끊기지 않음
                    Color.white
                        .frame(height: 100) // 매우 높게 잡아서 상단으로 뚫고 나가게 함
                        .offset(y: -100) // 제자리 배치
                        .padding(.bottom, -100)
                    
                    // 네비게이션 바
                    HStack {
                        Button(action: {
                            backAction?()
                        }) {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.black)
                                .padding(.leading, 16)
                        }
                        
                        Spacer()
                        Text("나는야 헤더")
                            .font(.headline)
                        Spacer()
                        
                        Color.clear.frame(width: 44)
                    }
                    .frame(height: navHeight)
                }
                .background(Color.white)
                
                // 탭 메뉴
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(0..<viewModel.headerItems.count, id: \.self) { index in
                            Button {
                                withAnimation {
                                    viewModel.selection = index
                                }
                            } label: {
                                Text(viewModel.headerItems[index].name)
                                    .foregroundColor(viewModel.selection == index ? .black : .gray)
                                    .font(.system(size: 16, weight: viewModel.selection == index ? .bold : .regular))
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                    }
                    .frame(height: menuHeight)
                    
                    // 인디케이터
                    GeometryReader { proxy in
                        let width = proxy.size.width / CGFloat(viewModel.headerItems.count)
                        Rectangle()
                            .fill(Color.blue)
                            .frame(width: width, height: 3)
                            .offset(x: width * CGFloat(viewModel.selection))
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: viewModel.selection)
                    }
                    .frame(height: 3)
                }
                .background(Color.white)
            }
            .background(Color.white)
            .offset(y: viewModel.scrollOffset) // 네비바만 사라지게 하는 핵심 오프셋
            
            // 아래는 투명하게 비워두어 하단 PageVC 컨텐츠가 보이게 함
            Spacer(minLength: 0)
        }
        .background(Color.clear) // 가장 바깥은 투명해야 함
    }
}
