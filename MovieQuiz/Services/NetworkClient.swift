import Foundation

struct NetworkClient {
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

        URLSession.shared.dataTask(with: request) { data, response, error in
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
        }.resume()
    }
}
