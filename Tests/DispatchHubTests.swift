// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation

enum DispatchHubTests {
    static func run(_ suite: TestSuite) {
        for (text, target) in [("https://teams.microsoft.com/l/message/1", DispatchTargetID.teams),
                               ("msteams://teams.live.com/chat", .teams),
                               ("https://teams.microsoft.com.example.org/page", .shizhi),
                               ("分享 https://example.org/article。", .shizhi)] {
            let url = DispatchRouter.parseURL(text)
            suite.expect(url.map { DispatchRouter.route(for: $0).target } == target,
                         "Dispatch Hub routes \(text) by scheme and exact domain")
        }
        suite.expect(DispatchRouter.parseURL("https://example.org/a extra words")?.absoluteString == "https://example.org/a",
                     "clipboard commentary stays out of the URL")
        suite.expect(DispatchRouter.parseURL("file:///tmp/private") == nil, "local files cannot be submitted as links")
    }
}
