//
// Copyright © 2026 Alexander Romanov
// ModuleTestHost.swift, created on 13.11.2026
//

import Foundation
import OversizeArchitecture

@MainActor
public final class ModuleTestHost<Module: ModuleProtocol> {
    public let id = UUID()
    public let state: Module.ViewState
    public let viewModel: Module.ViewModel
    public let reducer: Reducer<Module.ViewModel>

    public init(input: Module.Input? = nil, output: Module.Output? = nil) {
        state = Module.ViewState(input: input)
        viewModel = Module.ViewModel(state: state, input: input, output: output)
        reducer = Reducer(viewModel: viewModel)
    }

    public func send(_ actions: Module.ViewModel.Action...) async {
        for action in actions {
            await reducer.send(action)
        }
    }
}

// MARK: - Waiting

public extension ModuleTestHost {
    func wait(
        for expectation: String,
        timeout: Duration = .seconds(2),
        until condition: (Module.ViewState) -> Bool
    ) async throws {
        let deadline = ContinuousClock.now.advanced(by: timeout)
        while !condition(state) {
            guard ContinuousClock.now < deadline else {
                throw ModuleTestHostTimeout(
                    module: String(describing: Module.self),
                    expectation: expectation,
                    timeout: timeout
                )
            }
            try await Task.sleep(for: .milliseconds(5))
        }
    }
}

// MARK: - Registry

public extension ModuleTestHost {
    func register(in registry: ModuleRegistry) {
        registry.register(Module.self, id: id, viewState: state, reducer: reducer)
    }

    func unregister(from registry: ModuleRegistry) {
        registry.unregister(id: id)
    }
}

// MARK: - Introspection

public extension ModuleTestHost where Module.ViewModel.Action: Decodable {
    func send(json actions: String...) async throws {
        for action in actions {
            try await reducer.send(json: action)
        }
    }
}

public extension ModuleTestHost where Module.ViewState: IntrospectableViewState {
    func snapshot() -> JSONValue {
        state.snapshot()
    }
}
