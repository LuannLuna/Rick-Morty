import Foundation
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
    /// `true` while the list on screen is the one saved earlier.
    private(set) var isShowingSavedList = false
    /// Set when a refresh fails and the current list is kept.
    var refreshError: CharacterError?
    /// Text typed in the search field.
    var searchText = ""
    /// Name filter of the results on screen.
    private(set) var query = ""
    /// Status chosen in the filter menu. `nil` shows every status.
    var statusFilter: CharacterStatus?
    /// Status filter of the results on screen.
    private var appliedStatus: CharacterStatus?

    /// Everything that, when changed, requires a new search.
    struct Criteria: Equatable {
        let text: String
        let status: CharacterStatus?
    }

    var criteria: Criteria {
        Criteria(text: searchText, status: statusFilter)
    }

    private let repository: any CharacterRepository
    private let cache: (any CharacterListCache)?
    private let debounce: Duration
    private var nextPage: Int?
    /// Bumped on every reload so that older responses are discarded.
    private var generation = 0
    private static let prefetchDistance = 5

    /// Number of characters on screen.
    var itemCount: Int {
        if case .loaded(let characters) = state { characters.count } else { 0 }
    }

    init(
        repository: any CharacterRepository,
        cache: (any CharacterListCache)? = nil,
        debounce: Duration = .milliseconds(400)
    ) {
        self.repository = repository
        self.cache = cache
        self.debounce = debounce
    }

    /// Loads the results for `criteria`, unless they are already on screen.
    /// Cancelling the task while the user is still typing drops the search.
    func loadIfNeeded() async {
        let term = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let status = statusFilter
        if term != query || status != appliedStatus {
            // Clearing the field or picking a status is immediate; typing waits for a pause.
            if term != query, !term.isEmpty {
                do {
                    try await Task.sleep(for: debounce)
                } catch {
                    return
                }
            }
            query = term
            appliedStatus = status
            nextPage = nil
            pageState = .idle
            isShowingSavedList = false
            state = .loading
        }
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
            let page = try await repository.characters(page: 1, name: query, status: appliedStatus)
            guard current == generation else { return }
            nextPage = page.nextPage
            pageState = .idle
            isShowingSavedList = false
            state = page.characters.isEmpty ? .empty : .loaded(page.characters)
            await save(page.characters)
        } catch {
            guard current == generation, error != .cancelled else { return }
            if case .loaded = state {
                refreshError = error
                return
            }
            let saved = error == .offline && isUnfiltered ? await cache?.load() ?? [] : []
            guard current == generation else { return }
            if saved.isEmpty {
                state = .failed(error)
            } else {
                nextPage = nil
                isShowingSavedList = true
                state = .loaded(saved)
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
            let result = try await repository.characters(page: page, name: query, status: appliedStatus)
            guard current == generation, case .loaded(let characters) = state else { return }
            let knownIDs = Set(characters.map(\.id))
            let all = characters + result.characters.filter { !knownIDs.contains($0.id) }
            state = .loaded(all)
            nextPage = result.nextPage
            pageState = .idle
            await save(all)
        } catch {
            guard current == generation else { return }
            pageState = error == .cancelled ? .idle : .failed
        }
    }

    /// Only the full list is cached, not search or filter results.
    private var isUnfiltered: Bool {
        query.isEmpty && appliedStatus == nil
    }

    private func save(_ characters: [RMCharacter]) async {
        guard isUnfiltered, !characters.isEmpty else { return }
        await cache?.save(characters)
    }
}
