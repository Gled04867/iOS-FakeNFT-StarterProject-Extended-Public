//
//  ArrayExtension.swift
//  iOS-FakeNFT-Extended
//
//  Created by Олег Сергеевич on 03.12.2026.
//

import Foundation

extension Array {
    func uniqued<T: Hashable>(by keyPath: KeyPath<Element, T>) -> [Element] {
        var seen = Set<T>()

        return filter { element in
            seen.insert(element[keyPath: keyPath]).inserted
        }
    }
}
