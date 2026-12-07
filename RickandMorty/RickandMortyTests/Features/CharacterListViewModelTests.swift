import Testing
@testable import RickandMorty

struct CharacterListViewModelTests {
    @Test func firstLoadShowsCharacters() async {
        let repository = FakeRepository([.page([1, 2], next: 2)])
        let sut = CharacterListViewModel(repository: repository)

        await sut.loadIfNeeded()

        #expect(sut.ids == [1, 2])
    }

    @Test func emptyResultShowsEmptyState() async {
        let sut = CharacterListViewModel(repository: FakeRepository([.page([], next: nil)]))

        await sut.loadIfNeeded()

        #expect(sut.state == .empty)
    }

    @Test func failureThenRetryRecovers() async {
        let repository = FakeRepository([.failure(.offline), .page([1], next: nil)])
        let sut = CharacterListViewModel(repository: repository)

        await sut.loadIfNeeded()
        #expect(sut.state == .failed(.offline))

        await sut.retry()
        #expect(sut.ids == [1])
    }

    @Test func nextPageIsAppendedWithoutDuplicates() async {
        let repository = FakeRepository([.page([1, 2], next: 2), .page([2, 3], next: nil)])
        let sut = CharacterListViewModel(repository: repository)
        await sut.loadIfNeeded()

        await sut.loadNextPage()

        #expect(sut.ids == [1, 2, 3])
        #expect(await repository.requestedPages == [1, 2])
    }

    @Test func lastPageStopsPagination() async {
        let repository = FakeRepository([.page([1], next: nil)])
        let sut = CharacterListViewModel(repository: repository)
        await sut.loadIfNeeded()

        await sut.loadNextPage()

        #expect(await repository.requestedPages == [1])
    }

    @Test func onlyItemsNearTheEndLoadMore() async {
        let repository = FakeRepository([.page(Array(1...10), next: 2), .page([11], next: nil)])
        let sut = CharacterListViewModel(repository: repository)
        await sut.loadIfNeeded()

        await sut.loadNextPageIfNeeded(after: .stub(id: 1))
        #expect(await repository.requestedPages == [1])

        await sut.loadNextPageIfNeeded(after: .stub(id: 6))
        #expect(await repository.requestedPages == [1, 2])
    }

    @Test func nextPageFailureKeepsListAndCanBeRetried() async {
        let repository = FakeRepository([
            .page([1], next: 2), .failure(.server(statusCode: 500)), .page([2], next: nil),
        ])
        let sut = CharacterListViewModel(repository: repository)
        await sut.loadIfNeeded()

        await sut.loadNextPage()
        #expect(sut.pageState == .failed)
        #expect(sut.ids == [1])

        // Scrolling does not retry on its own.
        await sut.loadNextPageIfNeeded(after: .stub(id: 1))
        #expect(await repository.requestedPages == [1, 2])

        await sut.loadNextPage()
        #expect(sut.ids == [1, 2])
        #expect(sut.pageState == .idle)
    }

    @Test func refreshFailureKeepsCurrentList() async {
        let repository = FakeRepository([.page([1], next: nil), .failure(.offline)])
        let sut = CharacterListViewModel(repository: repository)
        await sut.loadIfNeeded()

        await sut.reload()

        #expect(sut.ids == [1])
        #expect(sut.refreshError == .offline)
    }

    @Test func staleNextPageIsDiscardedAfterRefresh() async {
        let gate = Gate()
        let repository = FakeRepository([
            .page([1], next: 2), .held(gate, ids: [2]), .page([9], next: nil),
        ])
        let sut = CharacterListViewModel(repository: repository)
        await sut.loadIfNeeded()

        let slowPage = Task { await sut.loadNextPage() }
        await gate.waitUntilReached()
        await sut.reload()
        gate.open()
        await slowPage.value

        #expect(sut.ids == [9])
        #expect(sut.pageState == .idle)
    }
}

private extension CharacterListViewModel {
    var ids: [Int] {
        if case .loaded(let characters) = state { characters.map(\.id) } else { [] }
    }
}
