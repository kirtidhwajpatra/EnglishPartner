import SwiftUI

// DEPRECATED: Use EJButton(variant: .glass) or EJButton(variant: .back) instead.
// Keeping strictly for backward compatibility during refactor if any views were missed.
// Will be removed in future cleanup.

typealias GlassBackButton = EJButton
typealias GlassActionButton = EJButton

extension EJButton {
    // Adapter for backward compatibility if needed, or simply force migration.
    // For now, we assume migration is complete for targeted views.
}
