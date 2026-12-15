import SwiftUI

struct NativeShellView: View {
    @ObservedObject var bridgeState: AppBridgeState
    @Namespace private var headerNamespace
    @Namespace private var dockNamespace

    private var maritimeNavy: Color {
        bridgeState.isDarkMode
            ? Color(red: 0.353, green: 0.722, blue: 0.910)
            : Color(red: 0.078, green: 0.357, blue: 0.510)
    }

    private var maritimeAmber: Color {
        Color(red: 0.886, green: 0.643, blue: 0.086)
    }

    private var canvasBackground: Color {
        bridgeState.isDarkMode
            ? Color(red: 0.043, green: 0.071, blue: 0.106)
            : Color(red: 0.933, green: 0.953, blue: 0.973)
    }

    var body: some View {
        ZStack {
            canvasBackground
                .ignoresSafeArea()

            DraftWebView(bridgeState: bridgeState)
                .ignoresSafeArea(.container, edges: .all)

            // Floating Liquid Glass Navigation Layer (Apple HIG: glass floats over content)
            VStack(spacing: 0) {
                topGlassHeader
                    .padding(.horizontal, 14)
                    .padding(.top, 6)

                if let toast = bridgeState.toastMessage {
                    toastBanner(toast)
                        .padding(.top, 10)
                        .padding(.horizontal, 20)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .allowsHitTesting(false)
                }

                Spacer(minLength: 0)

                if bridgeState.screenMode == .main {
                    bottomGlassDock
                        .padding(.horizontal, 14)
                        .padding(.bottom, 8)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .preferredColorScheme(bridgeState.isDarkMode ? .dark : .light)
        .sheet(isPresented: $bridgeState.isMenuPresented) {
            NativeMenuSheet(bridgeState: bridgeState, maritimeNavy: maritimeNavy, maritimeAmber: maritimeAmber)
                .preferredColorScheme(bridgeState.isDarkMode ? .dark : .light)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .adaptiveSheetCornerRadius(30)
        }
    }

    // MARK: - Top Floating Liquid Glass Bar

    @ViewBuilder
    private var topGlassHeader: some View {
        AdaptiveGlassContainer(spacing: 10) {
            HStack(spacing: 10) {
                switch bridgeState.screenMode {
                case .main:
                    Button {
                        bridgeState.triggerHaptic()
                        bridgeState.isMenuPresented = true
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.primary)
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .adaptiveGlassCircle(interactive: true)
                    .adaptiveGlassID("headerLeading", in: headerNamespace)
                    .accessibilityLabel("Navigation Menu")

                    Button {
                        bridgeState.openVesselManager()
                    } label: {
                        VStack(spacing: 1) {
                            Text("Draft & Trim")
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            HStack(spacing: 4) {
                                Text(bridgeState.vesselName)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(maritimeNavy)
                                    .lineLimit(1)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 8.5, weight: .bold))
                                    .foregroundStyle(maritimeNavy.opacity(0.85))
                            }
                        }
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .adaptiveGlassCapsule(interactive: true)
                    .adaptiveGlassID("headerCenter", in: headerNamespace)
                    .accessibilityLabel("Open Vessel Management")

                    Button {
                        bridgeState.openEditVessel()
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.primary)
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .adaptiveGlassCircle(interactive: true)
                    .adaptiveGlassID("headerTrailing", in: headerNamespace)
                    .accessibilityLabel("Edit Vessel Profile")

                case .editVessel:
                    Button {
                        bridgeState.closeEditVessel()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.primary)
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .adaptiveGlassCircle(interactive: true)
                    .adaptiveGlassID("headerLeading", in: headerNamespace)
                    .accessibilityLabel("Back")

                    Text("Edit Vessel")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .padding(.horizontal, 18)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .adaptiveGlassCapsule()
                        .adaptiveGlassID("headerCenter", in: headerNamespace)

                    Button {
                        bridgeState.saveEditVessel()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Color(red: 0.10, green: 0.13, blue: 0.15))
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .adaptiveGlassCircle(interactive: true, tint: maritimeAmber)
                    .adaptiveGlassID("headerTrailing", in: headerNamespace)
                    .accessibilityLabel("Save Vessel Profile")

                case .vesselManager:
                    Button {
                        bridgeState.closeVesselManager()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.primary)
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .adaptiveGlassCircle(interactive: true)
                    .adaptiveGlassID("headerLeading", in: headerNamespace)
                    .accessibilityLabel("Back")

                    Text("Vessel Management")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .adaptiveGlassCapsule()
                        .adaptiveGlassID("headerCenter", in: headerNamespace)

                    Button {
                        bridgeState.openNewVessel()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                                .font(.system(size: 13, weight: .bold))
                            Text("New")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundStyle(Color(red: 0.10, green: 0.13, blue: 0.15))
                        .padding(.horizontal, 14)
                        .frame(height: 44)
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .adaptiveGlassCapsule(interactive: true, tint: maritimeAmber)
                    .adaptiveGlassID("headerTrailing", in: headerNamespace)
                    .accessibilityLabel("Create New Vessel")
                }
            }
            .frame(maxWidth: 720)
        }
    }

    // MARK: - Bottom Floating Liquid Glass Dock

    @ViewBuilder
    private var bottomGlassDock: some View {
        AdaptiveGlassContainer(spacing: 10) {
            HStack(spacing: 10) {
                HStack(spacing: 4) {
                    ForEach(bridgeState.activeModule.tabs) { tab in
                        let isSelected = bridgeState.activeTab == tab
                        Button {
                            bridgeState.selectTab(tab)
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: tab.systemImage)
                                    .font(.system(size: 17, weight: isSelected ? .semibold : .regular))
                                Text(tab.title)
                                    .font(.system(size: 10.5, weight: isSelected ? .bold : .medium))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(isSelected ? maritimeNavy : Color.primary.opacity(0.68))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background {
                                if isSelected {
                                    Capsule()
                                        .fill(
                                            bridgeState.isDarkMode
                                                ? Color.white.opacity(0.14)
                                                : Color.white.opacity(0.76)
                                        )
                                        .overlay {
                                            Capsule()
                                                .strokeBorder(
                                                    bridgeState.isDarkMode
                                                        ? Color.white.opacity(0.18)
                                                        : Color.black.opacity(0.06),
                                                    lineWidth: 0.6
                                                )
                                        }
                                        .matchedGeometryEffect(id: "activeDockLens", in: dockNamespace)
                                }
                            }
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
                .padding(5)
                .frame(maxWidth: 380)
                .adaptiveGlassCapsule(interactive: true)

                Menu {
                    Section("Switch Module") {
                        ForEach(AppModule.allCases) { module in
                            Button {
                                bridgeState.selectModule(module)
                            } label: {
                                Label {
                                    Text(module.title)
                                } icon: {
                                    Image(systemName: bridgeState.activeModule == module ? "checkmark" : module.systemImage)
                                }
                            }
                        }
                    }

                    Section("Quick Actions") {
                        Button {
                            bridgeState.openSavedSurveys()
                        } label: {
                            Label("Saved Surveys (\(bridgeState.savedSurveysText))", systemImage: "archivebox")
                        }

                        Button {
                            bridgeState.setDarkMode(!bridgeState.isDarkMode)
                        } label: {
                            Label(
                                bridgeState.isDarkMode ? "Day Maritime Mode" : "Night Bridge Mode",
                                systemImage: bridgeState.isDarkMode ? "sun.max.fill" : "moon.stars.fill"
                            )
                        }
                    }
                } label: {
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(maritimeNavy)
                        .frame(width: 56, height: 56)
                        .contentShape(Circle())
                }
                .adaptiveGlassCircle(interactive: true)
                .accessibilityLabel("Switch Module")
            }
        }
    }

    // MARK: - Native Liquid Glass Toast

    @ViewBuilder
    private func toastBanner(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(maritimeNavy)
            Text(text)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .adaptiveGlassCapsule()
    }
}

// MARK: - Native Liquid Glass Navigation Sheet

private struct NativeMenuSheet: View {
    @ObservedObject var bridgeState: AppBridgeState
    let maritimeNavy: Color
    let maritimeAmber: Color
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(maritimeNavy.opacity(0.16))
                                .frame(width: 44, height: 44)
                            Image(systemName: "ferry.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(maritimeNavy)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text("Mariner's Draft & Trim")
                                    .font(.headline)
                                Text(bridgeState.appVersion)
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(maritimeNavy.opacity(0.16), in: Capsule())
                                    .foregroundStyle(maritimeNavy)
                            }
                            Text(bridgeState.vesselName)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(maritimeNavy)
                            if !bridgeState.vesselMeta.isEmpty {
                                Text(bridgeState.vesselMeta)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Survey Module") {
                    tabRow(.survey)
                    tabRow(.deductibles)
                    tabRow(.report)
                    Button {
                        bridgeState.openSavedSurveys()
                    } label: {
                        HStack {
                            Label("Saved Draft Surveys", systemImage: "archivebox.fill")
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(bridgeState.savedSurveysText)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(maritimeNavy)
                        }
                    }
                }

                Section("Trimming Module") {
                    tabRow(.trim)
                    tabRow(.table)
                }

                Section("Loadable Module") {
                    tabRow(.loadable)
                    tabRow(.loadableRob)
                }

                Section("Vessel & Tools") {
                    Button {
                        bridgeState.openVesselManager()
                    } label: {
                        HStack {
                            Label("Vessel Management", systemImage: "ferry")
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(bridgeState.fleetCountText)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(maritimeNavy)
                        }
                    }

                    Button {
                        bridgeState.openEditVessel()
                    } label: {
                        Label("Edit Vessel Profile", systemImage: "square.and.pencil")
                            .foregroundStyle(.primary)
                    }

                    Button {
                        bridgeState.loadDemoSurvey()
                    } label: {
                        HStack {
                            Label("Load Demo Survey", systemImage: "doc.badge.plus")
                                .foregroundStyle(.primary)
                            Spacer()
                            Text("MV Meridian")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(maritimeAmber)
                        }
                    }

                    Button {
                        bridgeState.openOnboarding()
                    } label: {
                        Label("Welcome Guide & Setup", systemImage: "safari")
                            .foregroundStyle(.primary)
                    }
                }

                Section("Bridge Display") {
                    Toggle(isOn: Binding(
                        get: { bridgeState.isDarkMode },
                        set: { bridgeState.setDarkMode($0) }
                    )) {
                        Label("Night Bridge Mode", systemImage: "moon.stars.fill")
                    }
                    .tint(maritimeNavy)
                }

                Section {
                    Button(role: .destructive) {
                        bridgeState.openResetInputs()
                    } label: {
                        Label("Reset Inputs (Keep Vessel)", systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Navigation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    @ViewBuilder
    private func tabRow(_ tab: AppTab) -> some View {
        let isActive = bridgeState.screenMode == .main && bridgeState.activeTab == tab
        Button {
            bridgeState.selectTab(tab)
            dismiss()
        } label: {
            HStack {
                Label(tab.menuTitle, systemImage: tab.systemImage)
                    .foregroundStyle(isActive ? maritimeNavy : .primary)
                    .fontWeight(isActive ? .semibold : .regular)
                Spacer()
                if isActive {
                    Image(systemName: "checkmark")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(maritimeNavy)
                }
            }
        }
    }
}
