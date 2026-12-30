//
// Copyright © 2026 Alexander Romanov
// IntrospectionIgnoredMacro.swift, created on 31.12.2026
//

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct IntrospectionIgnoredMacro: PeerMacro {
    static let attributeName = "IntrospectionIgnored"

    public static func expansion(
        of _: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let isObservationStorageCopy = context.lexicalContext.isEmpty
        if isObservationStorageCopy || declaration.is(FunctionDeclSyntax.self) {
            return []
        }

        guard let variable = declaration.as(VariableDeclSyntax.self),
              IntrospectableMacro.propertyName(of: variable) != nil,
              let enclosingClass = context.lexicalContext.first?.as(ClassDeclSyntax.self),
              enclosingClass.attributes.containsAttribute(named: IntrospectableMacro.attributeName)
        else {
            throw IntrospectionIgnoredMacroError.unsupportedDeclaration
        }

        return []
    }
}

enum IntrospectionIgnoredMacroError: Error, CustomStringConvertible {
    case unsupportedDeclaration

    var description: String {
        switch self {
        case .unsupportedDeclaration:
            "@IntrospectionIgnored can only be applied to ViewModel actions and to single instance properties of an @Introspectable class"
        }
    }
}

extension AttributeListSyntax {
    func containsAttribute(named name: String) -> Bool {
        contains { element in
            guard case let .attribute(attribute) = element else { return false }
            if let identifier = attribute.attributeName.as(IdentifierTypeSyntax.self) {
                return identifier.name.text == name
            }
            return attribute.attributeName.as(MemberTypeSyntax.self)?.name.text == name
        }
    }
}
