import Foundation
import Testing

@testable import GermConvenience

@Suite struct TryUnwrapTests {
	/// Nil `.unwrapped` throws a `LocalizedError` whose `errorDescription` and
	/// `localizedDescription` name only the missing type, not the bridged NSError fallback.
	@Test func unwrappedNilReportsMissingTypeInLocalizedDescription() {
		Issue.record("Not implemented")
	}

	/// `String(describing:)` and string interpolation match `LocalizedError.errorDescription`.
	@Test func unwrappedNilStringDescriptionMatchesErrorDescription() {
		Issue.record("Not implemented")
	}

	/// `UnwrapError` retains value equality on its missing type name.
	@Test func unwrapErrorEqualityPreserved() {
		Issue.record("Not implemented")
	}
}
