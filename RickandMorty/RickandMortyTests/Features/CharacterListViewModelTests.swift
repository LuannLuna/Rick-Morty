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

struct CharacterSearchTests {
    @Test func statusFilterReloadsAndIsKeptWhenPaginating() async {
        let repository = FakeRepository([
            .page([1], next: nil), .page([2], next: 2), .page([3], next: nil),
        ])
        let sut = CharacterListViewModel(repository: repository, debounce: .zero)
        await sut.loadIfNeeded()

        sut.statusFilter = .dead
        await sut.loadIfNeeded()
        await sut.loadNextPage()

        #expect(await repository.requestedStatuses == [nil, .dead, .dead])
        #expect(await repository.requestedPages == [1, 1, 2])
    }

    private func makeSUT(
        _ answers: [FakeRepository.Answer],
        debounce: Duration = .zero
    ) -> (CharacterListViewModel, FakeRepository) {
        let repository = FakeRepository(answers)
        return (CharacterListViewModel(repository: repository, debounce: debounce), repository)
    }

    @Test func searchSendsTrimmedTextAndKeepsItOnNextPage() async {
        let (sut, repository) = makeSUT([.page([1], next: 2), .page([2], next: nil)])
        sut.searchText = "  rick "

        await sut.loadIfNeeded()
        await sut.loadNextPage()

        #expect(sut.ids == [1, 2])
        #expect(await repository.requestedNames == ["rick", "rick"])
    }

    @Test func searchWithoutMatchesShowsEmptyState() async {
        let (sut, _) = makeSUT([.page([], next: nil)])
        sut.searchText = "zzz"

        await sut.loadIfNeeded()

        #expect(sut.state == .empty)
        #expect(sut.query == "zzz")
    }

    @Test func cancelledTypingSendsNoRequest() async {
        let (sut, repository) = makeSUT([], debounce: .seconds(60))
        sut.searchText = "ri"

        let typing = Task { await sut.loadIfNeeded() }
        typing.cancel()
        await typing.value

        #expect(await repository.requestedNames.isEmpty)
    }

    @Test func olderSearchDoesNotOverrideNewerOne() async {
        let gate = Gate()
        let (sut, _) = makeSUT([.held(gate, ids: [1]), .page([2], next: nil)])
        sut.searchText = "ri"
        let slow = Task { await sut.loadIfNeeded() }
        await gate.waitUntilReached()

        sut.searchText = "rick"
        await sut.loadIfNeeded()
        gate.open()
        await slow.value

        #expect(sut.ids == [2])
    }

    @Test func clearingSearchRestoresFullListWithoutWaiting() async {
        let (sut, repository) = makeSUT([.page([1], next: nil), .page([2], next: nil)], debounce: .zero)
        sut.searchText = "rick"
        await sut.loadIfNeeded()

        sut.searchText = ""
        await sut.loadIfNeeded()

        #expect(sut.ids == [2])
        #expect(await repository.requestedNames == ["rick", ""])
    }

    @Test func sameTextDoesNotFetchAgain() async {
        let (sut, repository) = makeSUT([.page([1], next: nil)])
        await sut.loadIfNeeded()

        sut.searchText = "   "
        await sut.loadIfNeeded()

        #expect(await repository.requestedPages == [1])
    }
}

private extension CharacterListViewModel {
    var ids: [Int] {
        if case .loaded(let characters) = state { characters.map(\.id) } else { [] }
    }
}
