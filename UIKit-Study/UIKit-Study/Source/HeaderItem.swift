//
//  HeaderItem.swift
//  UIKit-Study
//
//  Created by hyewon on 1/19/26.
//

import Foundation

public struct HeaderItem {
    public let name: String
    public let link: URL?
    
    public init(name: String, link: URL? = nil) {
        self.name = name
        self.link = link
    }
}
