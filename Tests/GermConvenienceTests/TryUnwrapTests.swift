import Foundation
import Testing

@testable import GermConvenience

@Suite struct TryUnwrapTests {
	private struct SampleType {}

	/// Nil `.unwrapped` throws a `LocalizedError` whose `errorDescription` and
	/// `localizedDescription` name only the missing type, not the bridged NSError fallback.
	@Test func unwrappedNilReportsMissingTypeInLocalizedDescription() throws {
		let intError = try #require(
			#expect(throws: (any Error).self) {
				_ = try (nil as Int?).unwrapped
			})
		let intLocalized = try #require(intError as? LocalizedError)
		#expect(intLocalized.errorDescription == "Missing value of type Int")
		#expect(intError.localizedDescription == "Missing value of type Int")

		let customError = try #require(
			#expect(throws: (any Error).self) {
				_ = try (nil as SampleType?).unwrapped
			})
		let customLocalized = try #require(customError as? LocalizedError)
		#expect(customLocalized.errorDescription == "Missing value of type SampleType")
		#expect(customError.localizedDescription == "Missing value of type SampleType")
	}

	/// `String(describing:)` and string interpolation match `LocalizedError.errorDescription`.
	@Test func unwrappedNilStringDescriptionMatchesErrorDescription() throws {
		let error = try #require(
			#expect(throws: (any Error).self) {
				_ = try (nil as Int?).unwrapped
			})
		let localized = try #require(error as? LocalizedError)
		#expect(String(describing: error) == "Missing value of type Int")
		#expect("\(error)" == "Missing value of type Int")
		#expect(String(describing: error) == localized.errorDescription)
		#expect("\(error)" == localized.errorDescription)
	}

	/// `UnwrapError` retains value equality on its missing type name.
	@Test func unwrapErrorEqualityPreserved() throws {
		#expect(UnwrapError.missing("Int") == UnwrapError.missing("Int"))
		#expect(UnwrapError.missing("Int") != UnwrapError.missing("String"))

		let first = try #require(
			#expect(throws: UnwrapError.self) {
				_ = try (nil as Int?).unwrapped
			})
		let second = try #require(
			#expect(throws: UnwrapError.self) {
				_ = try (nil as Int?).unwrapped
			})
		#expect(first == second)
	}
}
