// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation

enum CloudSyncProgressTests {
    static func run(_ suite: TestSuite) {
        var queue: [Int64] = [1, 2, 3]
        let published = queue[1]
        queue.append(4)
        CloudSyncProgress.acknowledge(&queue, through: published, by: \.self)
        suite.expect(queue == [3, 4], "a copy arriving during PUT stays pending with the unpublished tail")
        var committed = ["peer": Int64(2)]
        var staged = committed
        do {
            try CloudSyncProgress.stage(3, from: "peer", in: &staged)
            try CloudSyncProgress.stage(5, from: "peer", in: &staged)
            committed = staged
            suite.expect(false, "out-of-order encrypted events must not advance a cursor")
        } catch {
            suite.expect(committed["peer"] == 2 && staged["peer"] == 3,
                         "a failed batch leaves the durable cursor ready to retry every event")
        }
        let data = Data("同步测试".utf8)
        let password = "local-test-only"
        let sealed = try? YTCE2Cryptography.seal(data, passphrase: password)
        let opened = sealed.flatMap { try? YTCE2Cryptography.open($0, passphrase: password) }
        suite.expect(opened == data, "YTCE2 round trips a local clipboard payload")
    }
}
