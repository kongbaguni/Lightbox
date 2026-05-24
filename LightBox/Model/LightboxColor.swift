//
//  LightboxColor.swift
//  LightBox
//
//  Created by Changyeol Seo on 5/24/26.
//

import SwiftUI

struct LightboxColor {
    let name: String
    let color: Color
}

// Item 처리를 위한 Identifiable 채택
extension LightboxColor: Identifiable {
    var id: String { name }
}
