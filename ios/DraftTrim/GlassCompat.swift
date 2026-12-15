import SwiftUI

/// Wraps grouped Liquid Glass controls in `GlassEffectContainer` on iOS 26+ (Xcode 26 / Swift 6.2+)
/// so optical lensing, interactive press response, and morphing transitions work natively,
/// while compiling and rendering cleanly on iOS 16–18.
struct AdaptiveGlassContainer<Content: View>: View {
    let spacing: CGFloat
    private let content: () -> Content

    init(spacing: CGFloat = 10, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.content = content
    }

    var body: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content()
            }
        } else {
            content()
        }
        #else
        content()
        #endif
    }
}

extension View {
    @ViewBuilder
    func adaptiveGlass<S: InsettableShape>(
        in shape: S,
        interactive: Bool = false,
        tint: Color? = nil
    ) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            let base: Glass = .regular
            let tinted: Glass = tint.map { base.tint($0) } ?? base
            let resolved: Glass = interactive ? tinted.interactive() : tinted
            self.glassEffect(resolved, in: shape)
        } else {
            self.legacyGlassFallback(in: shape, tint: tint)
        }
        #else
        self.legacyGlassFallback(in: shape, tint: tint)
        #endif
    }

    @ViewBuilder
    func adaptiveGlassCapsule(interactive: Bool = false, tint: Color? = nil) -> some View {
        self.adaptiveGlass(in: Capsule(), interactive: interactive, tint: tint)
    }

    @ViewBuilder
    func adaptiveGlassCircle(interactive: Bool = false, tint: Color? = nil) -> some View {
        self.adaptiveGlass(in: Circle(), interactive: interactive, tint: tint)
    }

    @ViewBuilder
    func adaptiveGlassID<ID: Hashable & Sendable>(_ id: ID, in namespace: Namespace.ID) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffectID(id, in: namespace)
        } else {
            self
        }
        #else
        self
        #endif
    }

    @ViewBuilder
    func adaptiveSheetCornerRadius(_ radius: CGFloat) -> some View {
        if #available(iOS 16.4, *) {
            self.presentationCornerRadius(radius)
        } else {
            self
        }
    }

    @ViewBuilder
    private func legacyGlassFallback<S: InsettableShape>(in shape: S, tint: Color?) -> some View {
        self
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    if let tint {
                        shape.fill(tint.opacity(0.22))
                    }
                }
            }
            .overlay {
                shape.strokeBorder(Color.primary.opacity(0.14), lineWidth: 0.75)
            }
            .shadow(color: Color.black.opacity(0.16), radius: 14, x: 0, y: 6)
    }
}
