import SwiftUI
import SwiftData

@main
struct FolderApp: App {
    @StateObject private var lock = AppLockManager()
    @StateObject private var pro = ProStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ZStack {
                HomeView()
                    .environmentObject(lock)
                    .environmentObject(pro)

                if !lock.isUnlocked {
                    LockScreenView()
                        .environmentObject(lock)
                        .transition(.opacity)
                        .zIndex(10)
                }
            }
            .animation(Theme.spring, value: lock.isUnlocked)
            .onAppear { lock.lockIfNeeded(); lock.unlock() }
            .onChange(of: scenePhase) { _, phase in
                switch phase {
                case .background:
                    lock.lockIfNeeded()
                case .active:
                    if !lock.isUnlocked { lock.unlock() }
                default:
                    break
                }
            }
        }
        .modelContainer(for: [
            FamilyMember.self,
            Vaccination.self,
            Medication.self,
            DoctorVisit.self,
            MedicalDocument.self
        ])
    }
}
