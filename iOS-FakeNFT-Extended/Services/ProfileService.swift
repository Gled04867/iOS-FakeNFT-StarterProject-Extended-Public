import Foundation

protocol ProfileService: Sendable {
    func loadProfile() async throws -> Profile
    func updateProfile(_ profile: Profile) async throws -> Profile
    func setFavorite(id: String, isFavorite: Bool) async throws -> Profile
}

actor ProfileServiceImpl: ProfileService {
    private enum UpdateError: Error {
        case inProgress
    }

    private let networkClient: NetworkClient
    private var isUpdating = false

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func loadProfile() async throws -> Profile {
        try await networkClient.send(request: ProfileRequest.load)
    }

    func updateProfile(_ profile: Profile) async throws -> Profile {
        guard !isUpdating else { throw UpdateError.inProgress }
        isUpdating = true
        defer { isUpdating = false }

        return try await networkClient.send(
            request: ProfileRequest.updateProfile(profile)
        )
    }

    func setFavorite(id: String, isFavorite: Bool) async throws -> Profile {
        guard !isUpdating else { throw UpdateError.inProgress }
        isUpdating = true
        defer { isUpdating = false }

        let profile = try await loadProfile()

        guard profile.likes.contains(id) != isFavorite else {
            return profile
        }

        let likes = isFavorite
            ? profile.likes + [id]
            : profile.likes.filter { $0 != id }

        try Task.checkCancellation()

        return try await networkClient.send(
            request: ProfileRequest.updateLikes(likes)
        )
    }
}
