import Foundation

protocol ProfileServiceProtocol: Sendable {
    func fetchProfile() async throws -> UserProfile
    func updateProfile(name: String, description: String, website: String, avatarUrl: String?) async throws -> UserProfile
    func updateLikes(_ likes: [String]) async throws -> UserProfile
    
    func loadProfile() async throws -> Profile
    func updateProfile(_ profile: Profile) async throws -> Profile
    func setFavorite(id: String, isFavorite: Bool) async throws -> Profile
}

class ProfileService: ProfileServiceProtocol {
    
    private let networkClient: NetworkClient
    private let profileId = "431a48d1-40cf-4242-9b09-492dc61af689" // Убедитесь, что здесь ваш ID
    private var isUpdating = false
    
    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }
    
    func fetchProfile() async throws -> UserProfile {
        let request = GetProfileRequest(id: profileId)
        return try await networkClient.send(request: request)
    }
    
    func updateProfile(name: String, description: String, website: String, avatarUrl: String?) async throws -> UserProfile {
        let current = try await fetchProfile()
        let dto = UpdateProfileDto(name: name, description: description, website: website, avatar: avatarUrl, likes: current.likes)
        let request = UpdateProfileRequest(id: profileId, dto: dto)
        return try await networkClient.send(request: request)
    }
    
    func updateLikes(_ likes: [String]) async throws -> UserProfile {
        let current = try await fetchProfile()
        let dto = UpdateProfileDto(
            name: current.name,
            description: current.description,
            website: current.website,
            avatar: current.avatar,
            likes: likes
        )
        let request = UpdateProfileRequest(id: profileId, dto: dto)
        return try await networkClient.send(request: request)
    }
    
    func loadProfile() async throws -> Profile {
        return try await networkClient.send(request: ProfileRequest.load)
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
        guard profile.likes.contains(id) != isFavorite else { return profile }
        
        let likes = isFavorite ? profile.likes + [id] : profile.likes.filter { $0 != id }
        try Task.checkCancellation()
        return try await networkClient.send(request: ProfileRequest.updateLikes(likes))
    }
}

enum UpdateError: Error {
    case inProgress
}
