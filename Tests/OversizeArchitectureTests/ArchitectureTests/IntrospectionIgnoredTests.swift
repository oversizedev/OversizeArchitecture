//
// Copyright © 2026 Alexander Romanov
// IntrospectionIgnoredTests.swift, created on 31.12.2026
//

import Foundation
@testable import OversizeArchitecture
import Testing

@MainActor
struct IntrospectionIgnoredTests {
    @Test("Ignored fields never expose their values in the snapshot")
    func ignoredFieldsAreHidden() throws {
        let state = IgnoredFixtureViewState(input: nil)

        #expect(state.snapshot() == [
            "login": "user",
            "password": "<ignored>",
            "form": "<ignored>",
            "token": "<ignored>",
            "account": "<ignored>",
            "cachedKey": "<ignored>",
            "legacyKey": "<ignored>",
            "ratio": "nan",
            "limit": "inf",
            "offset": "-inf"
        ])

        let json = try String(decoding: state.snapshotJSON(), as: UTF8.self)
        #expect(!json.contains("secret"))
        #expect(!json.contains("9876"))
    }

    @Test("Ignored fields stay hidden after a change")
    func ignoredFieldsStayHiddenAfterChange() {
        let state = IgnoredFixtureViewState(input: nil)

        state.password = "changed"
        state.token = "new-token"

        #expect(state.password == "changed")
        guard case let .object(fields) = state.snapshot() else {
            Issue.record("Snapshot is not an object")
            return
        }
        #expect(fields["password"] == "<ignored>")
        #expect(fields["token"] == "<ignored>")
    }

    @Test("Nested states and conditional fields hide their values")
    func nestedAndConditionalFieldsAreHidden() throws {
        let state = NestedIgnoredFixtureViewState(input: nil)

        let json = try String(decoding: state.snapshotJSON(), as: UTF8.self)

        #expect(!json.contains("secret"))
        #expect(!json.contains("9876"))
        #expect(json.contains(#""login":"user""#))
        #expect(json.contains(#""debugKey":"<ignored>""#))
    }

    @Test("Lazy properties keep their names and hide ignored values")
    func lazyFieldsAreHidden() {
        let state = LazyIgnoredFixtureViewState(input: nil)
        #expect(state.snapshot() == ["login": nil, "password": "<ignored>"])

        _ = state.login
        _ = state.password

        #expect(state.snapshot() == ["login": "user", "password": "<ignored>"])
    }

    @Test("Ignored actions have no descriptors")
    func ignoredActionsHaveNoDescriptors() {
        #expect(IgnoredFixtureViewModel.Action.descriptors.map(\.name) == ["onAppear", "onRename"])
        #expect(FullyIgnoredFixtureViewModel.Action.descriptors.isEmpty)
    }

    @Test("Other actions keep the JSON format", arguments: [
        #"{"onAppear":{}}"#,
        #"{"onRename":{"_1":"New","id":4}}"#
    ])
    func otherActionsKeepFormat(json: String) throws {
        let action = try JSONDecoder().decode(IgnoredFixtureViewModel.Action.self, from: Data(json.utf8))
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        #expect(try String(decoding: encoder.encode(action), as: UTF8.self) == json)
    }

    @Test("Decoded action reaches the ViewModel")
    func decodedActionReachesViewModel() async throws {
        let viewModel = IgnoredFixtureViewModel()
        let json = #"{"onRename":{"id":4,"_1":"New"}}"#

        try await viewModel.handleAction(JSONDecoder().decode(IgnoredFixtureViewModel.Action.self, from: Data(json.utf8)))
        await viewModel.handleAction(.onImport(.success([])))

        #expect(await viewModel.received == ["rename-4-New", "import"])
    }

    @Test("Ignored actions are neither decoded nor encoded")
    func ignoredActionsAreRejected() {
        let json = Data(#"{"onImport":{"_0":{}}}"#.utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(IgnoredFixtureViewModel.Action.self, from: json)
        }
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(FullyIgnoredFixtureViewModel.Action.self, from: json)
        }
        #expect(throws: EncodingError.self) {
            try JSONEncoder().encode(IgnoredFixtureViewModel.Action.onImport(.success([])))
        }
        #expect(throws: EncodingError.self) {
            try JSONEncoder().encode(FullyIgnoredFixtureViewModel.Action.onImport(.success([])))
        }
    }
}
