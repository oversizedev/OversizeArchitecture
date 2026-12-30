//
// Copyright © 2026 Alexander Romanov
// IntrospectionIgnoredMacroTests.swift, created on 31.12.2026
//

import OversizeArchitectureMacros
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing

struct IntrospectionIgnoredMacroTests {
    private let testMacroSpecs: [String: MacroSpec] = [
        "Introspectable": MacroSpec(type: IntrospectableMacro.self, conformances: ["IntrospectableViewState"]),
        "IntrospectionIgnored": MacroSpec(type: IntrospectionIgnoredMacro.self)
    ]
    private let unsupportedDeclaration = DiagnosticSpec(
        message: "@IntrospectionIgnored can only be applied to ViewModel actions and to single instance properties of an @Introspectable class",
        line: 2,
        column: 5,
        severity: .error
    )

    @Test("Introspectable lists ignored properties")
    func introspectableListsIgnoredProperties() {
        assertMacroExpansion(
            """
            @Introspectable
            final class TestViewState {
                var login: String = ""
                @IntrospectionIgnored var password: String = ""
                @IntrospectionIgnored let token: String
            }
            """,
            expandedSource: """
            final class TestViewState {
                var login: String = ""
                var password: String = ""
                let token: String
            }

            extension TestViewState: IntrospectableViewState {
                public nonisolated static var ignoredSnapshotFields: Set<String> {
                    ["password", "token"]
                }
            }
            """,
            macroSpecs: testMacroSpecs
        )
    }

    @Test("Ignored property needs an introspectable class")
    func ignoredPropertyNeedsIntrospectableClass() {
        assertMacroExpansion(
            """
            final class TestViewState {
                @IntrospectionIgnored var password: String = ""
            }
            """,
            expandedSource: """
            final class TestViewState {
                var password: String = ""
            }
            """,
            diagnostics: [unsupportedDeclaration],
            macroSpecs: testMacroSpecs
        )
    }

    @Test("Function expands to nothing")
    func functionExpandsToNothing() {
        assertMacroExpansion(
            """
            actor TestViewModel {
                @IntrospectionIgnored
                func onImport() async {}
            }
            """,
            expandedSource: """
            actor TestViewModel {
                func onImport() async {}
            }
            """,
            macroSpecs: testMacroSpecs
        )
    }

    @Test("Struct property is rejected")
    func structPropertyIsRejected() {
        assertMacroExpansion(
            """
            struct Form {
                @IntrospectionIgnored var password: String = ""
            }
            """,
            expandedSource: """
            struct Form {
                var password: String = ""
            }
            """,
            diagnostics: [unsupportedDeclaration],
            macroSpecs: testMacroSpecs
        )
    }
}
