import SwiftUI
import UIKit

enum AppModule: String, CaseIterable, Identifiable {
    case survey
    case trim
    case loadable

    var id: String { rawValue }

    var title: String {
        switch self {
        case .survey: return "Survey"
        case .trim: return "Trimming"
        case .loadable: return "Loadable"
        }
    }

    var subtitle: String {
        switch self {
        case .survey: return "Draft Survey, Deductibles & PDF"
        case .trim: return "Cargo Trimming & Even-Keel Table"
        case .loadable: return "Voyage Loadable & Multi-Port ROB"
        }
    }

    var systemImage: String {
        switch self {
        case .survey: return "scalemass.fill"
        case .trim: return "ferry.fill"
        case .loadable: return "shippingbox.fill"
        }
    }

    var tabs: [AppTab] {
        switch self {
        case .survey: return [.survey, .deductibles, .report]
        case .trim: return [.trim, .table]
        case .loadable: return [.loadable, .loadableRob]
        }
    }

    var defaultTab: AppTab {
        tabs[0]
    }
}

enum AppTab: String, CaseIterable, Identifiable {
    case survey = "survey"
    case deductibles = "deductibles"
    case report = "report"
    case trim = "trim"
    case table = "table"
    case loadable = "loadable"
    case loadableRob = "loadable_rob"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .survey: return "Survey"
        case .deductibles: return "Deduct"
        case .report: return "Report"
        case .trim: return "Trim"
        case .table: return "Table"
        case .loadable: return "Loadable"
        case .loadableRob: return "ROB"
        }
    }

    var menuTitle: String {
        switch self {
        case .survey: return "Draft Survey"
        case .deductibles: return "Deductibles"
        case .report: return "Report & PDF"
        case .trim: return "Cargo Trimming"
        case .table: return "Trimming Table"
        case .loadable: return "Voyage Loadable"
        case .loadableRob: return "ROB Summary"
        }
    }

    var systemImage: String {
        switch self {
        case .survey: return "scalemass.fill"
        case .deductibles: return "list.bullet.rectangle.portrait.fill"
        case .report: return "doc.text.fill"
        case .trim: return "ferry.fill"
        case .table: return "tablecells.fill"
        case .loadable: return "shippingbox.fill"
        case .loadableRob: return "fuelpump.fill"
        }
    }

    var module: AppModule {
        switch self {
        case .survey, .deductibles, .report:
            return .survey
        case .trim, .table:
            return .trim
        case .loadable, .loadableRob:
            return .loadable
        }
    }
}

enum ShellScreenMode: String, Equatable {
    case main
    case editVessel
    case vesselManager
}

@MainActor
final class AppBridgeState: ObservableObject {
    @Published var isDarkMode: Bool = false
    @Published var activeTab: AppTab = .survey
    @Published var screenMode: ShellScreenMode = .main
    @Published var vesselName: String = "MV SAKURA QUEEN"
    @Published var vesselMeta: String = "Capesize 9-Hold"
    @Published var fleetCountText: String = "1 vessel"
    @Published var savedSurveysText: String = "0 saved"
    @Published var appVersion: String = "v4.0"
    @Published var toastMessage: String? = nil
    @Published var isMenuPresented: Bool = false

    var activeModule: AppModule {
        activeTab.module
    }

    var sendJS: ((String) -> Void)?

    private var toastTask: Task<Void, Never>?
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)

    init() {
        lightImpact.prepare()
    }

    func triggerHaptic() {
        lightImpact.impactOccurred()
        lightImpact.prepare()
    }

    func showToast(_ message: String) {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        toastTask?.cancel()
        withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
            toastMessage = trimmed
        }
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.22)) {
                    self?.toastMessage = nil
                }
            }
        }
    }

    func applySyncPayload(_ body: [String: Any]) {
        if let dark = body["isDark"] as? Bool, dark != isDarkMode {
            isDarkMode = dark
        }
        if let rawTab = body["activeTab"] as? String,
           let parsedTab = AppTab(rawValue: rawTab),
           parsedTab != activeTab {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                activeTab = parsedTab
            }
        }
        if let rawMode = body["screenMode"] as? String,
           let parsedMode = ShellScreenMode(rawValue: rawMode),
           parsedMode != screenMode {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                screenMode = parsedMode
            }
        }
        if let name = body["vesselName"] as? String, !name.isEmpty {
            vesselName = name
        }
        if let meta = body["vesselMeta"] as? String {
            vesselMeta = meta
        }
        if let fleet = body["fleetCount"] as? String, !fleet.isEmpty {
            fleetCountText = fleet
        }
        if let saved = body["savedSurveys"] as? String, !saved.isEmpty {
            savedSurveysText = saved
        }
        if let version = body["appVersion"] as? String, !version.isEmpty {
            appVersion = version
        }
    }

    // MARK: - Native -> Web Commands

    func selectTab(_ tab: AppTab) {
        triggerHaptic()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            activeTab = tab
            screenMode = .main
        }
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.goToTab('\(tab.rawValue)');")
    }

    func selectModule(_ module: AppModule) {
        selectTab(module.defaultTab)
    }

    func openEditVessel() {
        triggerHaptic()
        isMenuPresented = false
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            screenMode = .editVessel
        }
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.openEditVessel();")
    }

    func closeEditVessel() {
        triggerHaptic()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            screenMode = .main
        }
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.closeEditVessel();")
    }

    func saveEditVessel() {
        triggerHaptic()
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.saveEditVessel();")
    }

    func openVesselManager() {
        triggerHaptic()
        isMenuPresented = false
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            screenMode = .vesselManager
        }
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.openVesselManager();")
    }

    func closeVesselManager() {
        triggerHaptic()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            screenMode = .main
        }
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.closeVesselManager();")
    }

    func openNewVessel() {
        triggerHaptic()
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.newVessel();")
    }

    func openSavedSurveys() {
        triggerHaptic()
        isMenuPresented = false
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.openSavedSurveys();")
    }

    func loadDemoSurvey() {
        triggerHaptic()
        isMenuPresented = false
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.loadDemoSurvey();")
    }

    func openOnboarding() {
        triggerHaptic()
        isMenuPresented = false
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.openOnboarding();")
    }

    func setDarkMode(_ dark: Bool) {
        guard dark != isDarkMode else { return }
        triggerHaptic()
        isDarkMode = dark
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.setTheme(\(dark ? "true" : "false"));")
    }

    func openResetInputs() {
        triggerHaptic()
        isMenuPresented = false
        sendJS?("window.__IOS_NATIVE__ && window.__IOS_NATIVE__.openResetModal();")
    }
}
