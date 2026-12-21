//
//  ContextMenuDelegate.swift
//

#if os(iOS) || os(visionOS)
import UIKit

/// Presents a `TerminalView`'s context menu and knows whether it is up,
/// which `UIEditMenuInteraction` does not report.
@available(iOS 16.0, visionOS 1.0, *)
@MainActor
final class ContextMenuDelegate: NSObject, UIEditMenuInteractionDelegate {
    private weak var view: TerminalView?
    /// The menu on screen. "Select" opens the next menu while the last one
    /// still closes, so a late close must not count for the new menu.
    private var shown: NSObject?
    var isVisible: Bool { shown != nil }

    func forget() {
        shown = nil
    }

    init(view: TerminalView) {
        self.view = view
    }

    func editMenuInteraction(
        _ interaction: UIEditMenuInteraction,
        menuFor configuration: UIEditMenuConfiguration,
        suggestedActions: [UIMenuElement]
    ) -> UIMenu? {
        view?.contextMenu(suggestedActions: suggestedActions)
    }

    func editMenuInteraction(
        _ interaction: UIEditMenuInteraction,
        targetRectFor configuration: UIEditMenuConfiguration
    ) -> CGRect {
        view?.lastLongSelectRegion ?? CGRect(origin: configuration.sourcePoint, size: .zero)
    }

    func editMenuInteraction(
        _ interaction: UIEditMenuInteraction,
        willPresentMenuFor configuration: UIEditMenuConfiguration,
        animator: any UIEditMenuInteractionAnimating
    ) {
        shown = configuration.identifier as? NSObject
    }

    func editMenuInteraction(
        _ interaction: UIEditMenuInteraction,
        willDismissMenuFor configuration: UIEditMenuConfiguration,
        animator: any UIEditMenuInteractionAnimating
    ) {
        if shown == configuration.identifier as? NSObject { shown = nil }
    }
}
#endif
