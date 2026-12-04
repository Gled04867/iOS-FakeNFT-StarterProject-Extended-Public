protocol ProfileService: Sendable {
    func loadProfile() async throws -> Profile
    func toggleFavorite(id: String) async throws -> Profile
}

actor ProfileServiceImpl: ProfileService {
    private enum UpdateError: Error {
        case inProgress
    }

    private let networkClient: NetworkClient
    private var isUpdatingLikes = false

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func loadProfile() async throws -> Profile {
        try await networkClient.send(request: ProfileRequest.load)
    }

    func toggleFavorite(id: String) async throws -> Profile {
        guard !isUpdatingLikes else { throw UpdateError.inProgress }
        isUpdatingLikes = true
        defer { isUpdatingLikes = false }

        let profile = try await loadProfile()
        let likes = profile.likes.contains(id) ? profile.likes.filter { $0 != id } : profile.likes + [id]

        try Task.checkCancellation()
        return try await networkClient.send(request: ProfileRequest.updateLikes(likes))
    }
}
