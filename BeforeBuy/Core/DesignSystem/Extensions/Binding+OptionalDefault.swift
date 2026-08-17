import SwiftUI

extension Binding {
    /// Bridges an optional-valued binding to a non-optional control (e.g. a
    /// `DatePicker` or `Picker`) by substituting a default when nil.
    init(_ source: Binding<Value?>, replacingNilWith defaultValue: Value) {
        self.init(
            get: { source.wrappedValue ?? defaultValue },
            set: { source.wrappedValue = $0 }
        )
    }
}
