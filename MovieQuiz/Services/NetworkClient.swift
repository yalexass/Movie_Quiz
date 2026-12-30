
import Foundation

protocol NetworkRouting {
    func fetch(url: URL, handler: @escaping (Result<Data, Error>) -> Void)
}

struct NetworkClient: NetworkRouting {

    private enum NetworkError: LocalizedError {
        case invalidResponse
        case statusCode(Int)
        case noData

        var errorDescription: String? {
            switch self {
            case .invalidResponse:
                return "Сервер вернул некорректный ответ."
            case .statusCode(let code):
                return "Ошибка сервера. Код: \(code)."
            case .noData:
                return "Сервер не передал данные."
            }
        }
    }

    func fetch(url: URL, handler: @escaping (Result<Data, Error>) -> Void) {
        let request = URLRequest(url: url)

        let task = URLSession.shared.dataTask(with: request) {
            data, response, error in

            if let error = error {
                handler(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                handler(.failure(NetworkError.invalidResponse))
                return
            }

            guard (200..<300).contains(httpResponse.statusCode) else {
                handler(.failure(NetworkError.statusCode(httpResponse.statusCode)))
                return
            }

            guard let data = data, !data.isEmpty else {
                handler(.failure(NetworkError.noData))
                return
            }

            handler(.success(data))
        }

        task.resume()
    }
}

// MARK: - StubNetworkClient

struct StubNetworkClient: NetworkRouting {

    enum TestError: Error {
        case test
    }

    let emulateError: Bool

    func fetch(url: URL, handler: @escaping (Result<Data, Error>) -> Void) {
        if emulateError {
            handler(.failure(TestError.test))
        } else {
            handler(.success(expectedResponse))
        }
    }

    private var expectedResponse: Data {
        """
        {
            "errorMessage": "",
            "items": [
                {
                    "crew": "Dan Trachtenberg (dir.), Amber Midthunder, Dakota Beavers",
                    "fullTitle": "Prey (2022)",
                    "id": "tt11866324",
                    "imDbRating": "7.2",
                    "imDbRatingCount": "93332",
                    "image": "https://example.com/prey.jpg",
                    "rank": "1",
                    "rankUpDown": "+23",
                    "title": "Prey",
                    "year": "2022"
                },
                {
                    "crew": "Anthony Russo (dir.), Ryan Gosling, Chris Evans",
                    "fullTitle": "The Gray Man (2022)",
                    "id": "tt1649418",
                    "imDbRating": "6.5",
                    "imDbRatingCount": "132890",
                    "image": "https://example.com/grayman.jpg",
                    "rank": "2",
                    "rankUpDown": "-1",
                    "title": "The Gray Man",
                    "year": "2022"
                }
            ]
        }
        """.data(using: .utf8) ?? Data()
    }
}
