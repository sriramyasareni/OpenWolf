import SwiftUI

public enum Theme: String, CaseIterable, Identifiable {
  case system, light, dark
  public var id: Self { self }
  public var scheme: ColorScheme? { self == .system ? nil : (self == .dark ? .dark : .light) }
}

public enum Wolf {
  public static let amber = Color(red: 0.91, green: 0.62, blue: 0.18)
  public static let slate = Color(red: 0.20, green: 0.27, blue: 0.38)
}

public struct GlassCard: ViewModifier {
  public func body(content: Content) -> some View {
    content.padding(16)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
  }
}
public extension View { func glassCard() -> some View { modifier(GlassCard()) } }
