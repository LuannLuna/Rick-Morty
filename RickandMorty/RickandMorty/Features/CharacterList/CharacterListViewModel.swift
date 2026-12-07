import Observation

/// State of the paginated character list.
@Observable
final class CharacterListViewModel {
    enum State: Equatable {
        case loading
        case loaded([RMCharacter])
        case empty
        case failed(CharacterError)
    }

    enum PageState: Equatable {
        case idle
        case loading
        case failed
    }

    private(set) var state: State = .loading
    private(set) var pageState: PageState = .idle
    /// Set when a refresh fails and the current list is kept.
    var refreshError: CharacterError?

    private let repository: any CharacterRepository
    private var nextPage: Int?
    /// Bumped on every reload so that older responses are discarded.
    private var generation = 0
    private static let prefetchDistance = 5

    /// Number of characters on screen.
    var itemCount: Int {
        if case .loaded(let characters) = state { characters.count } else { 0 }
    }

    init(repository: any CharacterRepository) {
        self.repository = repository
    }

    func loadIfNeeded() async {
        guard state == .loading else { return }
        await reload()
    }

    func retry() async {
        state = .loading
        await reload()
    }

    /// Reloads from the first page, keeping the current list visible meanwhile.
    func reload() async {
        generation += 1
        let current = generation
        do {
            let page = try await repository.characters(page: 1, name: nil)
            guard current == generation else { return }
            nextPage = page.nextPage
            pageState = .idle
            state = page.characters.isEmpty ? .empty : .loaded(page.characters)
        } catch {
            guard current == generation, error != .cancelled else { return }
            if case .loaded = state {
                refreshError = error
            } else {
                state = .failed(error)
            }
        }
    }

    /// Loads the next page when `character` is close to the end of the list.
    /// After a failure only `loadNextPage()` tries again.
    func loadNextPageIfNeeded(after character: RMCharacter) async {
        guard
            pageState == .idle,
            case .loaded(let characters) = state,
            characters.suffix(Self.prefetchDistance).contains(where: { $0.id == character.id })
        else { return }
        await loadNextPage()
    }

    func loadNextPage() async {
        guard pageState != .loading, let page = nextPage, case .loaded = state else { return }
        pageState = .loading
        let current = generation
        do {
            let result = try await repository.characters(page: page, name: nil)
            guard current == generation, case .loaded(let characters) = state else { return }
            let knownIDs = Set(characters.map(\.id))
            state = .loaded(characters + result.characters.filter { !knownIDs.contains($0.id) })
            nextPage = result.nextPage
            pageState = .idle
        } catch {
            guard current == generation else { return }
            pageState = error == .cancelled ? .idle : .failed
        }
    }
}
