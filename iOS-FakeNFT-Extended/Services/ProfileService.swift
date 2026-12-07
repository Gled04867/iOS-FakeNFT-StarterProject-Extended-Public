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
}
