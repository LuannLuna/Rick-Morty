import SwiftUI

struct CharacterListView: View {
    @State private var viewModel: CharacterListViewModel
    private let onSelect: (RMCharacter) -> Void

    init(viewModel: CharacterListViewModel, onSelect: @escaping (RMCharacter) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onSelect = onSelect
    }

    var body: some View {
        // A stable container keeps the search task alive while the content changes.
        ZStack {
            content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .searchable(text: $viewModel.searchText, prompt: .characterListSearchPrompt)
        .autocorrectionDisabled()
        .toolbar { statusMenu }
        .task(id: viewModel.criteria) { await viewModel.loadIfNeeded() }
        .alert(
            .characterListRefreshFailed,
            isPresented: isShowingRefreshError,
            presenting: viewModel.refreshError
        ) { _ in
            Button(.commonOk, role: .cancel) {}
        } message: { error in
            Text(error.message)
        }
    }

    private var statusMenu: some View {
        Menu(
            .characterListFilterTitle,
            systemImage: viewModel.statusFilter == nil
                ? "line.3.horizontal.decrease.circle"
                : "line.3.horizontal.decrease.circle.fill"
        ) {
            Picker(.characterListFilterTitle, selection: $viewModel.statusFilter) {
                Text(.characterListFilterAll).tag(CharacterStatus?.none)
                ForEach(CharacterStatus.allCases, id: \.self) { status in
                    Text(status.title).tag(Optional(status))
                }
            }
        }
        .accessibilityValue(Text(viewModel.statusFilter?.title ?? .characterListFilterAll))
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView(.characterListLoading)
        case .empty:
            if viewModel.query.isEmpty {
                ContentUnavailableView(.characterListEmpty, systemImage: "person.slash")
            } else {
                ContentUnavailableView.search(text: viewModel.query)
            }
        case .failed(let error):
            ContentUnavailableView {
                Label {
                    Text(error.title)
                } icon: {
                    Image(systemName: error.systemImage)
                }
            } description: {
                Text(error.message)
            } actions: {
                Button(.commonRetry) {
                    Task { await viewModel.retry() }
                }
                .buttonStyle(.borderedProminent)
            }
        case .loaded(let characters):
            list(characters)
        }
    }

    private func list(_ characters: [RMCharacter]) -> some View {
        List {
            if viewModel.isShowingSavedList {
                Label(.characterListOffline, systemImage: "wifi.slash")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            ForEach(characters) { character in
                CharacterButton(character: character, action: onSelect)
                    .onAppear {
                        Task { await viewModel.loadNextPageIfNeeded(after: character) }
                    }
            }
            footer
        }
        .listStyle(.plain)
        .refreshable { await viewModel.reload() }
    }

    @ViewBuilder
    private var footer: some View {
        switch viewModel.pageState {
        case .idle:
            EmptyView()
        case .loading:
            ProgressView()
                .accessibilityLabel(Text(.characterListNextPageLoading))
                .frame(maxWidth: .infinity)
                .id(viewModel.itemCount)
        case .failed:
            VStack {
                Text(.characterListNextPageFailed)
                    .multilineTextAlignment(.center)
                Button(.commonRetry) {
                    Task { await viewModel.loadNextPage() }
                }
                .buttonStyle(.bordered)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var isShowingRefreshError: Binding<Bool> {
        Binding(
            get: { viewModel.refreshError != nil },
            set: { if !$0 { viewModel.refreshError = nil } }
        )
    }
}
