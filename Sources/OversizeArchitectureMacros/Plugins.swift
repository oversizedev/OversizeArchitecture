import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct OversizeMacroPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        ViewModelMacro.self,
        ViewMacro.self,
        ModuleMacro.self,
        IntrospectableMacro.self,
        IntrospectionIgnoredMacro.self
    ]
}
