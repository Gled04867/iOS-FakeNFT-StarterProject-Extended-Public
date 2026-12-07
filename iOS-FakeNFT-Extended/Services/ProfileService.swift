<<<<<<< HEAD
//
//  Untitled.swift
//  iOS-FakeNFT-Extended
//
//  Created by Наринэ  Овсепян on 26.11.2026.
//
import Foundation

protocol ProfileServiceProtocol {
    func fetchProfile() async throws -> UserProfile
    
    func updateProfile(name: String, description: String, website: String, avatarUrl: String?) async throws -> UserProfile
    func updateLikes(_ likes: [String]) async throws -> UserProfile
}


class ProfileService: ProfileServiceProtocol {
    
    private let networkClient: NetworkClient
    
    private let profileId = ""
    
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
=======
protocol ProfileService: Sendable {
    func loadProfile() async throws -> Profile
    func setFavorite(id: String, isFavorite: Bool) async throws -> Profile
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

    func setFavorite(id: String, isFavorite: Bool) async throws -> Profile {
        guard !isUpdatingLikes else { throw UpdateError.inProgress }
        isUpdatingLikes = true
        defer { isUpdatingLikes = false }

        let profile = try await loadProfile()
        guard profile.likes.contains(id) != isFavorite else { return profile }
        let likes = isFavorite ? profile.likes + [id] : profile.likes.filter { $0 != id }

        try Task.checkCancellation()
        return try await networkClient.send(request: ProfileRequest.updateLikes(likes))
    }
>>>>>>> e51f9c1fcb5e7b6290fb927a5a367a3667febe61
}
