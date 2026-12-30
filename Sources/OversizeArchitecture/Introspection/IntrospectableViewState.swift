//
// Copyright © 2026 Alexander Romanov
// IntrospectableViewState.swift, created on 22.11.2026
//

import Foundation

@MainActor
public protocol IntrospectableViewState: ViewStateProtocol {
    nonisolated static var ignoredSnapshotFields: Set<String> { get }

    func snapshot() -> JSONValue
}

public extension IntrospectableViewState {
    nonisolated static var ignoredSnapshotFields: Set<String> {
        []
    }

    func snapshot() -> JSONValue {
        StateReflector(ignoredFields: Self.ignoredSnapshotFields).reflect(self)
    }

    func snapshotJSON() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(snapshot())
    }
}
