
import Foundation

protocol MoviesLoading {
    func loadMovies(
        handler: @escaping (Result<[MostPopularMovie], Error>) -> Void
    )
}

struct MoviesLoader: MoviesLoading {

    private let networkClient: NetworkRouting
    private let apiKey = "juv0ohccyeycmvbwn4du"

    init(networkClient: NetworkRouting = NetworkClient()) {
        self.networkClient = networkClient
    }

    // MARK: - URL

    private var mostPopularMoviesUrl: URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "tv-api.com"
        components.path = "/api/top-250-movies"
        components.queryItems = [
            URLQueryItem(name: "apikey", value: apiKey)
        ]

        guard let url = components.url else {
            preconditionFailure("Unable to construct movies URL")
        }

        return url
    }

    // MARK: - Load Movies

    func loadMovies(
        handler: @escaping (Result<[MostPopularMovie], Error>) -> Void
    ) {
        networkClient.fetch(url: mostPopularMoviesUrl) { result in

            switch result {

            case .success(let data):
                do {
                    print(String(data: data, encoding: .utf8) ?? "Не удалось прочитать ответ")
                    let response = try JSONDecoder().decode(
                        MoviesAPIResponse.self,
                        from: data
                    )

                    guard response.success else {
                        let message = response.errorMessage
                            ?? "Не удалось получить список фильмов."

                        throw MoviesLoaderError.apiError(message)
                    }

                    guard let movies = response.items,
                          !movies.isEmpty else {
                        throw MoviesLoaderError.emptyMovieList
                    }

                    handler(.success(movies))

                } catch {
                    handler(.failure(error))
                }

            case .failure(let error):
                handler(.failure(error))
            }
        }
    }
}

// MARK: - Errors

private enum MoviesLoaderError: LocalizedError {
    case apiError(String)
    case emptyMovieList

    var errorDescription: String? {
        switch self {
        case .apiError(let message):
            return message.isEmpty
                ? "Ошибка при загрузке фильмов."
                : message

        case .emptyMovieList:
            return "Сервер вернул пустой список фильмов."
        }
    }
}
