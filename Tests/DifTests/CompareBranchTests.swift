import XCTest
@testable import DifKit

/// "Compare with Branch…": which side is compared how, and that the plain picker stays plain afterwards.
final class CompareBranchTests: XCTestCase {
    private func ref(_ name: String, kind: GitRef.Kind) -> GitRef {
        GitRef(name: name, shortName: name, kind: kind, target: name, upstream: nil, date: Date(timeIntervalSince1970: 0))
    }

    /// Two branches are compared from where they forked: what the right one changed, not what it did since.
    func testTwoBranchesAreComparedFromTheirForkPoint() {
        let base = QuickOpenModel.CompareBase(name: "refs/heads/dev", shortName: "dev", isBranch: true)
        XCTAssertTrue(base.forkPoint(with: ref("main", kind: .local)))
        XCTAssertTrue(base.forkPoint(with: ref("origin/main", kind: .remote)))
    }

    /// A tag, or a commit picked in another project's menu, is compared as it stands: there is no fork point to speak of.
    func testATagOrACommitIsComparedAsItStands() {
        let branch = QuickOpenModel.CompareBase(name: "refs/heads/dev", shortName: "dev", isBranch: true)
        XCTAssertFalse(branch.forkPoint(with: ref("v1.0", kind: .tag)))
        let commit = QuickOpenModel.CompareBase(name: "1a2b3c4", shortName: "1a2b3c4", isBranch: false)
        XCTAssertFalse(commit.forkPoint(with: ref("main", kind: .local)))
    }

    /// The picker is the plain one unless "Compare with Branch…" set a base — and closing it clears that base again.
    @MainActor
    func testThePickerIsPlainAgainOnceItCloses() {
        let model = QuickOpenModel()
        model.prepare(scope: .branches)
        XCTAssertNil(model.compareBase, "a picker opened for the working tree has no base")
        model.compareBase = .init(name: "refs/heads/dev", shortName: "dev", isBranch: true)
        let base = model.compareBase
        XCTAssertNotNil(base)
        XCTAssertTrue(base?.forkPoint(with: ref("main", kind: .local)) == true)
        model.compareBase = nil
        XCTAssertNil(model.compareBase, "the next opening is the plain picker")
    }
}
