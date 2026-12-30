//
// Copyright © 2026 Alexander Romanov
// IgnoredFixtureViewModel.swift, created on 31.12.2026
//

import Foundation
@testable import OversizeArchitecture

@ViewModel(introspectable: true)
actor IgnoredFixtureViewModel {
    private(set) var received: [String] = []

    func onAppear() async {
        received.append("appear")
    }

    func onRename(id: Int, _ title: String) async {
        received.append("rename-\(id)-\(title)")
    }

    @IntrospectionIgnored
    func onImport(_ result: Result<[URL], any Error>) async {
        received.append("import")
    }
}

@ViewModel(introspectable: true)
actor FullyIgnoredFixtureViewModel {
    private(set) var importCount = 0

    @IntrospectionIgnored
    func onImport(_ result: Result<[URL], any Error>) async {
        importCount += 1
    }
}
