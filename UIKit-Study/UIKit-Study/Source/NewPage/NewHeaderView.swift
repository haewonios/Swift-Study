//
//  NewHeaderView.swift
//  UIKit-Study
//
//  Created by hyewon on 1/21/26.
//

import SwiftUI
import Combine

class NewHeaderViewModel: ObservableObject {
    @Published var selection: Int = 0
    @Published var scrollOffset: CGFloat = 0
    
    let items: [HeaderItem] = [
        HeaderItem(name: "네이버 웹툰", link: URL(string: "https://m.comic.naver.com")),
        HeaderItem(name: "카카오 웹툰", link: URL(string: "https://webtoon.kakao.com")),
        HeaderItem(name: "리디", link: URL(string: "https://ridibooks.com/webtoon")),
        HeaderItem(name: "네이버 시리즈", link: URL(string: "https://m.series.naver.com")),
    ]
}

struct NewHeaderView: View {
    @ObservedObject var viewModel: NewHeaderViewModel
    var backAction: (() -> Void)?
    
    let navHeight: CGFloat = 44
    let menuHeight: CGFloat = 50
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                // Top Padding for Bounce
                Color.white
                    .frame(height: 100)
                    .offset(y: -100)
                    .padding(.bottom, -100)
                
                // Navigation Bar
                HStack {
                    Button(action: { backAction?() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.black)
                            .padding(.leading, 16)
                    }
                    Spacer()
                    Text("컬렉션뷰 헤더")
                        .font(.headline)
                    Spacer()
                    Color.clear.frame(width: 44)
                }
                .frame(height: navHeight)
                .background(Color.white)
                .blur(radius: abs(viewModel.scrollOffset) / 20)
                .opacity(1.0 + Double(viewModel.scrollOffset) / Double(navHeight))
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .black, location: 0.25)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                
                // Tab Menu
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(0..<viewModel.items.count, id: \.self) { index in
                            Button {
                                withAnimation {
                                    viewModel.selection = index
                                }
                            } label: {
                                Text(viewModel.items[index].name)
                                    .foregroundColor(viewModel.selection == index ? .blue : .gray)
                                    .font(.system(size: 16, weight: viewModel.selection == index ? .bold : .regular))
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                    }
                    .frame(height: menuHeight)
                    
                    // Indicator
                    GeometryReader { proxy in
                        let width = proxy.size.width / CGFloat(viewModel.items.count)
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
            .offset(y: viewModel.scrollOffset) // Sticky behavior
            
            Spacer(minLength: 0)
        }
        .background(Color.clear)
    }
}
