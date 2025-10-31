// Features/ScreenLight/ScreenLightModels.swift

import Foundation
import SwiftUI

// Перечисление для переключения между режимами на экране
enum ScreenMode: String, CaseIterable {
    case singleColor = "Single Color"
    case atmospheres = "Atmospheres"
}

// Модель для описания каждой "Атмосферы"
struct Atmosphere: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let iconName: String
    let startColor: Color
}
