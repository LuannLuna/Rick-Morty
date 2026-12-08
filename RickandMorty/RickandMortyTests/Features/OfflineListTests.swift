import Testing
@testable import RickandMorty

struct OfflineListTests {
    @Test func loadedPagesAreSaved() async {
        let cache = FakeListCache()
        let repository = FakeRepository([.page([1], next: 2), .page([2], next: nil)])
        let sut = CharacterListViewModel(repository: repository, cache: cache)

        await sut.loadIfNeeded()
        await sut.loadNextPage()

        #expect(await cache.ids == [1, 2])
    }

    @Test func offlineShowsTheSavedListWithoutPagination() async {
        let repository = FakeRepository([.failure(.offline)])
        let sut = CharacterListViewModel(repository: repository, cache: FakeListCache(ids: [1, 2]))

        await sut.loadIfNeeded()
        await sut.loadNextPage()

        #expect(sut.ids == [1, 2])
        #expect(sut.isShowingSavedList)
        #expect(await repository.requestedPages == [1])
    }

    @Test func offlineWithoutSavedListShowsTheError() async {
        let sut = CharacterListViewModel(repository: FakeRepository([.failure(.offline)]), cache: FakeListCache())

        await sut.loadIfNeeded()

        #expect(sut.state == .failed(.offline))
    }

    @Test func otherErrorsDoNotUseTheSavedList() async {
        let repository = FakeRepository([.failure(.server(statusCode: 500))])
        let sut = CharacterListViewModel(repository: repository, cache: FakeListCache(ids: [1]))

        await sut.loadIfNeeded()

        #expect(sut.state == .failed(.server(statusCode: 500)))
    }

    @Test func searchResultsAreNotSavedNorReplacedByTheSavedList() async {
        let cache = FakeListCache(ids: [1])
        let repository = FakeRepository([.page([7], next: nil), .failure(.offline)])
        let sut = CharacterListViewModel(repository: repository, cache: cache, debounce: .zero)

        sut.searchText = "Rick"
        await sut.loadIfNeeded()
        #expect(await cache.ids == [1])

        sut.searchText = "Morty"
        await sut.loadIfNeeded()
        #expect(sut.state == .failed(.offline))
    }

    @Test func reconnectingReplacesTheSavedList() async {
        let repository = FakeRepository([.failure(.offline), .page([3], next: nil)])
        let sut = CharacterListViewModel(repository: repository, cache: FakeListCache(ids: [1]))
        await sut.loadIfNeeded()

        await sut.reload()

        #expect(sut.ids == [3])
        #expect(!sut.isShowingSavedList)
    }
}
