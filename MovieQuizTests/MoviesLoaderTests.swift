
import Foundation

import XCTest
@testable import MovieQuiz

final class MoviesLoaderTests: XCTestCase {

    func testSuccessLoading() {
        let stubNetworkClient = StubNetworkClient(emulateError: false)
        let loader = MoviesLoader(networkClient: stubNetworkClient)

        let loadingExpectation = expectation(description: "Loading expectation")

        loader.loadMovies { result in
            switch result {
            case .success(let movies):
                XCTAssertEqual(movies.count, 2)
                loadingExpectation.fulfill()

            case .failure(let error):
                XCTFail("Unexpected failure: \(error)")
            }
        }

        waitForExpectations(timeout: 1)
    }

    func testFailureLoading() {
        let stubNetworkClient = StubNetworkClient(emulateError: true)
        let loader = MoviesLoader(networkClient: stubNetworkClient)

        let loadingExpectation = expectation(description: "Loading expectation")

        loader.loadMovies { result in
            switch result {
            case .failure(let error):
                XCTAssertNotNil(error)
                loadingExpectation.fulfill()

            case .success:
                XCTFail("Unexpected success")
            }
        }

        waitForExpectations(timeout: 1)
    }
}
