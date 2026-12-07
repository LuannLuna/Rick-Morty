import SwiftUI

/// Root screen with one navigation stack per tab.
struct RootView: View {
    var body: some View {
        TabView {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Tab {
                    NavigationStack {
                        ContentUnavailableView("Em construção", systemImage: tab.systemImage)
                            .navigationTitle(Text(tab.title))
                    }
                } label: {
                    Label {
                        Text(tab.title)
                    } icon: {
                        Image(systemName: tab.systemImage)
                    }
                }
            }
        }
    }
}

#Preview {
    RootView()
}
