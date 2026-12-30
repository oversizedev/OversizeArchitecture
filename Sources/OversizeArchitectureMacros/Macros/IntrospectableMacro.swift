//
// Copyright © 2026 Alexander Romanov
// IntrospectableMacro.swift, created on 31.12.2026
//

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct IntrospectableMacro: ExtensionMacro {
    static let attributeName = "Introspectable"

    public static func expansion(
        of _: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in _: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        guard declaration.is(ClassDeclSyntax.self) else {
            throw IntrospectableMacroError.onlyApplicableToClass
        }

        var ignoredFields: [String] = []
        for field in ignoredFieldNames(in: declaration.memberBlock.members) where !ignoredFields.contains(field) {
            ignoredFields.append(field)
        }
        let literal = ignoredFields.map { StringLiteralExprSyntax(content: $0).description }.joined(separator: ", ")
        let conformance = protocols.isEmpty ? "" : ": \(protocols.map(\.trimmedDescription).joined(separator: ", "))"

        return try [
            ExtensionDeclSyntax(
                """
                extension \(type.trimmed)\(raw: conformance) {
                    public nonisolated static var ignoredSnapshotFields: Set<String> {
                        [\(raw: literal)]
                    }
                }
                """
            )
        ]
    }

    private static func ignoredFieldNames(in members: MemberBlockItemListSyntax) -> [String] {
        members.flatMap { member -> [String] in
            if let conditional = member.decl.as(IfConfigDeclSyntax.self) {
                return conditional.clauses.flatMap { clause in
                    clause.elements?.as(MemberBlockItemListSyntax.self).map(ignoredFieldNames) ?? []
                }
            }
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                  variable.attributes.containsAttribute(named: IntrospectionIgnoredMacro.attributeName),
                  let name = propertyName(of: variable)
            else {
                return []
            }
            return [name]
        }
    }

    static func propertyName(of variable: VariableDeclSyntax) -> String? {
        let isTypeProperty = variable.modifiers.contains { [.keyword(.static), .keyword(.class)].contains($0.name.tokenKind) }
        guard !isTypeProperty,
              variable.bindings.count == 1,
              let pattern = variable.bindings.first?.pattern.as(IdentifierPatternSyntax.self)
        else {
            return nil
        }
        return pattern.identifier.text.trimmingBackticks()
    }
}

enum IntrospectableMacroError: Error, CustomStringConvertible {
    case onlyApplicableToClass

    var description: String {
        switch self {
        case .onlyApplicableToClass:
            "@Introspectable can only be applied to classes"
        }
    }
}
