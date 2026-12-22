import Foundation

protocol MoviesLoading {
    func loadMovies(handler: @escaping (Result<[MostPopularMovie], Error>) -> Void)
}

struct MoviesLoader: MoviesLoading {
    private let networkClient = NetworkClient()
    private let apiKey = "juv0ohccyeycmvbwn4du"

    private var top250MoviesURL: URL {
        makeURL(endpoint: "Top-250-Movies")
    }

    private var mostPopularMoviesURL: URL {
        makeURL(endpoint: "Most-Popular-Movies")
    }

    func loadMovies(handler: @escaping (Result<[MostPopularMovie], Error>) -> Void) {
        // Сначала загружаем топ-250, затем самые популярные фильмы.
        let top250URL = top250MoviesURL
        let popularMoviesURL = mostPopularMoviesURL

        fetchMovies(from: top250URL) { top250Result in
            switch top250Result {
            case .success(let top250Movies):
                self.fetchMovies(from: popularMoviesURL) { popularMoviesResult in
                    switch popularMoviesResult {
                    case .success(let popularMovies):
                        handler(.success(top250Movies + popularMovies))
                    case .failure(let error):
                        handler(.failure(error))
                    }
                }
            case .failure(let error):
                handler(.failure(error))
            }
        }
    }

    private func fetchMovies(
        from url: URL,
        completion: @escaping (Result<[MostPopularMovie], Error>) -> Void
    ) {
        networkClient.fetch(url: url) { result in
            switch result {
            case .success(let data):
                do {
                    let response = try JSONDecoder().decode(MoviesAPIResponse.self, from: data)

                    guard response.success else {
                        let message = response.errorMessage ?? "Не удалось получить список фильмов."
                        throw MoviesLoaderError.apiError(message)
                    }

                    guard let movies = response.items, !movies.isEmpty else {
                        throw MoviesLoaderError.emptyMovieList
                    }

                    completion(.success(movies))
                } catch {
                    completion(.failure(error))
                }

            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    private func makeURL(endpoint: String) -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "tv-api.com"
        components.path = "/api/\(endpoint)"
        components.queryItems = [URLQueryItem(name: "apikey", value: apiKey)]

        guard let url = components.url else {
            preconditionFailure("Unable to construct URL for endpoint: \(endpoint)")
        }

        return url
    }
}

private enum MoviesLoaderError: LocalizedError {
    case apiError(String)
    case emptyMovieList

    var errorDescription: String? {
        switch self {
        case .apiError(let message):
            return message.isEmpty ? "Ошибка при загрузке фильмов." : message
        case .emptyMovieList:
            return "Сервер вернул пустой список фильмов."
        }
    }
}
