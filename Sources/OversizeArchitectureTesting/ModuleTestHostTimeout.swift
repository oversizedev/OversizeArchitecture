//
// Copyright © 2027 Alexander Romanov
// ModuleTestHostTimeout.swift, created on 01.01.2027
//

public struct ModuleTestHostTimeout: Error, Equatable, CustomStringConvertible {
    public let module: String
    public let expectation: String
    public let timeout: Duration

    public init(module: String, expectation: String, timeout: Duration) {
        self.module = module
        self.expectation = expectation
        self.timeout = timeout
    }

    public var description: String {
        "\(module): \"\(expectation)\" did not happen within \(timeout)"
    }
}
