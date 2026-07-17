import SwiftUI

/// Clinic-calm design language: porcelain white and pale sage surfaces,
/// glass panels, cool mint accent, coral alert accent. Dark mode is a
/// deep sage-charcoal.
enum Theme {

    // MARK: Accents

    /// Cool mint, the primary accent (#5FB59A family).
    static let mint = Color(red: 0.373, green: 0.710, blue: 0.604)
    static let mintDeep = Color(red: 0.239, green: 0.545, blue: 0.451)
    /// Coral, for allergies and overdue items.
    static let coral = Color(red: 0.929, green: 0.463, blue: 0.404)
    static let coralDeep = Color(red: 0.796, green: 0.322, blue: 0.267)
    /// Soft amber for due-soon.
    static let amber = Color(red: 0.914, green: 0.671, blue: 0.351)

    // MARK: Surfaces

    static func canvas(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.086, green: 0.110, blue: 0.102)   // deep sage-charcoal
            : Color(red: 0.965, green: 0.973, blue: 0.965)   // porcelain
    }

    static func canvasWash(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.118, green: 0.153, blue: 0.141)
            : Color(red: 0.898, green: 0.933, blue: 0.914)   // pale sage
    }

    static func ink(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.925, green: 0.945, blue: 0.933)
            : Color(red: 0.129, green: 0.180, blue: 0.165)
    }

    static func inkSoft(_ scheme: ColorScheme) -> Color {
        ink(scheme).opacity(0.55)
    }

    // MARK: Metrics

    static let cornerRadius: CGFloat = 28
    static let cornerRadiusSmall: CGFloat = 18

    // MARK: Springs

    static let springFast = Animation.spring(response: 0.22, dampingFraction: 0.82)
    static let spring = Animation.spring(response: 0.32, dampingFraction: 0.80)
}

// MARK: - Glass panel

struct GlassPanel: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    var radius: CGFloat = Theme.cornerRadius

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(scheme == .dark ? 0.14 : 0.65),
                                        Color.white.opacity(0.02)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: Color.black.opacity(scheme == .dark ? 0.35 : 0.07),
                            radius: 18, x: 0, y: 10)
            )
    }
}

extension View {
    func glassPanel(radius: CGFloat = Theme.cornerRadius) -> some View {
        modifier(GlassPanel(radius: radius))
    }
}

// MARK: - Ambient background

/// Soft blurred mint and sage blobs behind every screen.
struct AmbientBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            Theme.canvas(scheme).ignoresSafeArea()
            GeometryReader { geo in
                ZStack {
                    Circle()
                        .fill(Theme.mint.opacity(scheme == .dark ? 0.16 : 0.22))
                        .frame(width: geo.size.width * 0.9)
                        .blur(radius: 90)
                        .offset(x: -geo.size.width * 0.35, y: -geo.size.height * 0.28)
                    Circle()
                        .fill(Theme.canvasWash(scheme))
                        .frame(width: geo.size.width * 1.1)
                        .blur(radius: 100)
                        .offset(x: geo.size.width * 0.45, y: geo.size.height * 0.15)
                    Circle()
                        .fill(Theme.mint.opacity(scheme == .dark ? 0.10 : 0.14))
                        .frame(width: geo.size.width * 0.7)
                        .blur(radius: 80)
                        .offset(x: geo.size.width * 0.3, y: geo.size.height * 0.55)
                }
            }
            .ignoresSafeArea()
        }
    }
}

// MARK: - Gentle pulse (due badges pulse once on appear)

struct PulseOnce: ViewModifier {
    @State private var pulsed = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(pulsed ? 1.0 : 0.92)
            .opacity(pulsed ? 1.0 : 0.55)
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.45)) {
                    pulsed = true
                }
            }
    }
}

extension View {
    func pulseOnce() -> some View { modifier(PulseOnce()) }
}

// MARK: - Cascade-in (timeline rows)

struct CascadeIn: ViewModifier {
    let index: Int
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 14)
            .onAppear {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)
                    .delay(Double(min(index, 8)) * 0.05)) {
                    shown = true
                }
            }
    }
}

extension View {
    func cascadeIn(index: Int) -> some View { modifier(CascadeIn(index: index)) }
}

// MARK: - Keyboard dismissal

extension View {
    /// Tap anywhere outside a text field to resign the keyboard.
    func dismissKeyboardOnTap() -> some View {
        simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                to: nil, from: nil, for: nil)
            }
        )
    }
}

// MARK: - Count-up number

/// Animates an integer counting up when it first appears.
struct CountUpText: View {
    let value: Int
    let font: Font
    @State private var shown = 0

    var body: some View {
        Text("\(shown)")
            .font(font)
            .monospacedDigit()
            .contentTransition(.numericText())
            .onAppear {
                guard shown != value else { return }
                withAnimation(.spring(response: 0.6, dampingFraction: 0.9)) {
                    shown = value
                }
            }
            .onChange(of: value) { _, newValue in
                withAnimation(Theme.spring) { shown = newValue }
            }
    }
}
