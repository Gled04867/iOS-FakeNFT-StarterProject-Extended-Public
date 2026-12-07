//
//  ProfileService.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation

protocol ProfileService: Sendable {
    func loadProfile() async throws -> Profile
    func updateProfile(_ profile: Profile) async throws -> Profile
}

actor ProfileServiceImpl: ProfileService {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func loadProfile() async throws -> Profile {
        try await networkClient.send(request: ProfileRequest(profile: nil))
    }

    func updateProfile(_ profile: Profile) async throws -> Profile {
        try await networkClient.send(request: ProfileRequest(profile: profile))
    }
}
