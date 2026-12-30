//
// Copyright © 2026 Alexander Romanov
// IgnoredFixtureViewState.swift, created on 31.12.2026
//

import Observation
@testable import OversizeArchitecture

struct IgnoredFixtureForm {
    var pinCode = "9876"
}

@Introspectable
@Observable
final class IgnoredFixtureViewState: ViewStateProtocol {
    var login = "user"
    @IntrospectionIgnored var password = "secret"
    @IntrospectionIgnored var form = IgnoredFixtureForm()
    @IntrospectionIgnored var token: String?
    @IntrospectionIgnored let account = "constant-secret"
    @ObservationIgnored @IntrospectionIgnored var cachedKey = "cached-secret"
    @ObservationIgnored @IntrospectionIgnored var _legacyKey = "legacy-secret"
    var ratio = Double.nan
    var limit = Double.infinity
    var offset = -Float.infinity

    init(input _: Void?) {}
}
