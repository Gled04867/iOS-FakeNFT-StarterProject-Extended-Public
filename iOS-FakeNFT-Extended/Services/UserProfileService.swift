import Foundation

protocol ProfileServiceProtocol: Sendable {
    func fetchProfile() async throws -> UserProfile
    func updateProfile(
        name: String,
        description: String,
        website: String,
        avatarUrl: String?
    ) async throws -> UserProfile
    func updateLikes(_ likes: [String]) async throws -> UserProfile
}

final class UserProfileService: ProfileServiceProtocol {
    
    private let networkClient: NetworkClient
    private let profileId = "1"
    
    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }
    
    func fetchProfile() async throws -> UserProfile {
        let request = GetProfileRequest(id: profileId)
        return try await networkClient.send(request: request)
    }
    
    func updateProfile(
        name: String,
        description: String,
        website: String,
        avatarUrl: String?
    ) async throws -> UserProfile {
        let current = try await fetchProfile()
        let request = UpdateProfileRequest(
            id: profileId,
            name: name,
            description: description,
            website: website,
            avatar: avatarUrl,
            likes: current.likes
        )
        return try await networkClient.send(request: request)
    }
    
    func updateLikes(_ likes: [String]) async throws -> UserProfile {
        let current = try await fetchProfile()
        let request = UpdateProfileRequest(
                    id: profileId,
                    name: current.name,
                    description: current.description,
                    website: current.website,
                    avatar: current.avatar,
                    likes: likes
                )
                return try await networkClient.send(request: request)
            }
        }
