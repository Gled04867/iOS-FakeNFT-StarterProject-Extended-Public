//
//  NftActionStore.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation
import Observation

@Observable
@MainActor
final class NftActionStore {
    private let orderService: OrderServiceProtocol
    private let profileService: ProfileService

    private(set) var cartIDs: Set<String> = []
    private(set) var favoriteIDs: Set<String> = []

    private var profile: Profile?
    private(set) var isLoading = false
    private(set) var isUpdating = false
    private(set) var hasLoaded = false
    private(set) var error: CatalogError?

    enum ActiveAction: Equatable {
        case cart(String)
        case favorite(String)
    }
    private(set) var activeAction: ActiveAction?

    private enum FailedAction {
        case load
        case cart(String)
        case favorite(String)
    }

    private var failedAction: FailedAction?

    init(
        orderService: OrderServiceProtocol,
        profileService: ProfileService
    ) {
        self.orderService = orderService
        self.profileService = profileService
    }

    func load() async {
        guard !isLoading, !hasLoaded else { return }

        error = nil
        isLoading = true
        defer { isLoading = false }

        do {
            async let order = orderService.loadOrder()
            async let loadedProfile = profileService.loadProfile()

            let (orderResult, profileResult) = try await (order, loadedProfile)

            cartIDs = Set(orderResult.nfts)
            favoriteIDs = Set(profileResult.likes)
            profile = profileResult
            hasLoaded = true
            failedAction = nil
        } catch {
            failedAction = .load
            self.error = mapError(error)
        }
    }

    func toggleCart(for id: String) async {
        guard hasLoaded, !isUpdating else { return }

        error = nil
        isUpdating = true
        activeAction = .cart(id)
        defer {
            isUpdating = false
            activeAction = nil
        }

        var updatedIDs = cartIDs

        do {
            let order = try await orderService.setInCart(
                nftID: id,
                isInCart: !cartIDs.contains(id)
            )
            cartIDs = Set(order.nfts)
            failedAction = nil
        } catch {
            failedAction = .cart(id)
            self.error = mapError(error)
        }
    }
    
    func syncCartIDs(_ ids: [String]) {
        cartIDs = Set(ids)
    }

    func toggleFavorite(for id: String) async {
        guard hasLoaded, !isUpdating, let profile else { return }

        error = nil
        isUpdating = true
        activeAction = .favorite(id)
        defer {
            isUpdating = false
            activeAction = nil
        }

        var updatedIDs = favoriteIDs

        if updatedIDs.contains(id) {
            updatedIDs.remove(id)
        } else {
            updatedIDs.insert(id)
        }

        let updatedProfile = profile.updatingLikes(Array(updatedIDs))

        do {
            let result = try await profileService.updateProfile(updatedProfile)
            self.profile = result
            favoriteIDs = Set(result.likes)
            failedAction = nil
        } catch {
            failedAction = .favorite(id)
            self.error = mapError(error)
        }
    }

    func retryLastAction() async {
        guard let failedAction else { return }

        error = nil

        switch failedAction {
        case .load:
            await load()
        case .cart(let id):
            await toggleCart(for: id)
        case .favorite(let id):
            await toggleFavorite(for: id)
        }
    }

    func clearError() {
        error = nil
        failedAction = nil
    }

    private func mapError(_ error: Error) -> CatalogError {
        if let networkError = error as? NetworkClientError {
            switch networkError {
            case .httpStatusCode(let statusCode):
                switch statusCode {
                case 400..<500:
                    return .clientError(statusCode)
                case 500..<600:
                    return .serverError(statusCode)
                default:
                    return .unknownError
                }
            case .urlRequestError(let underlyingError):
                guard let urlError = underlyingError as? URLError else {
                    return .unknownError
                }
                return mapURLError(urlError)
            case .urlSessionError:
                return .unknownError
            case .parsingError:
                return .parsingError
            case .incorrectRequest:
                return .requestError
            }
        }

        if let urlError = error as? URLError {
            return mapURLError(urlError)
        }

        return .unknownError
    }

    private func mapURLError(_ error: URLError) -> CatalogError {
        switch error.code {
        case .notConnectedToInternet,
             .cannotFindHost,
             .cannotConnectToHost,
             .dnsLookupFailed,
             .networkConnectionLost:
            return .networkError
        case .timedOut:
            return .timeoutError
        default:
            return .networkError
        }
    }
}
