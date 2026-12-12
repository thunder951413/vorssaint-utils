// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import Foundation

/// Reads the newest URL from the general pasteboard, tracking `changeCount` so
/// reopening the panel never re-fills an already-consumed link.
@MainActor
final class ClipboardURLPrefill {
    private var lastConsumedChangeCount = -1

    func read(newOnly: Bool = false, allowText: Bool = false) async -> String? {
        let previous = newOnly ? lastConsumedChangeCount : -1
        let result: (Int, String)? = await GeneralPasteboardAccess.shared.perform { expired in
            let board = NSPasteboard.general
            let count = board.changeCount
            guard count != previous, !expired(), let raw = board.string(forType: .string),
                  !expired(), board.changeCount == count else { return nil }
            return (count, raw.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        guard !Task.isCancelled, let (count, raw) = result, !raw.isEmpty,
              !newOnly || count != lastConsumedChangeCount else { return nil }
        guard let url = DispatchRouter.parseURL(raw) else { return allowText ? raw : nil }
        lastConsumedChangeCount = count
        return url.absoluteString
    }
}
