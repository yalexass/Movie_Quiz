import Foundation

final class QuestionFactory: QuestionFactoryProtocol {
    private var movies: [MostPopularMovie] = []
    private var currentMovie: MostPopularMovie?

    private let moviesLoader: MoviesLoading
    private weak var delegate: QuestionFactoryDelegate?

    init(moviesLoader: MoviesLoading, delegate: QuestionFactoryDelegate?) {
        self.moviesLoader = moviesLoader
        self.delegate = delegate
    }

    func loadData() {
        moviesLoader.loadMovies { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }

                switch result {
                case .success(let movies):
                    self.movies = movies
                    self.delegate?.didLoadDataFromServer()
                case .failure(let error):
                    self.delegate?.didFailToLoadData(with: error)
                }
            }
        }
    }

    func requestNextQuestion() {
        guard let movie = movies.randomElement() else {
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.didFailToLoadQuestion(with: QuestionFactoryError.noMovies)
            }
            return
        }

        currentMovie = movie
        loadQuestion(for: movie)
    }

    func retryCurrentQuestion() {
        guard let movie = currentMovie else {
            requestNextQuestion()
            return
        }

        loadQuestion(for: movie)
    }

    private func loadQuestion(for movie: MostPopularMovie) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            do {
                let imageData = try Data(contentsOf: movie.resizedImageURL)
                guard !imageData.isEmpty else {
                    throw QuestionFactoryError.emptyImageData
                }

                let rating = Float(movie.rating) ?? 0
                let question = QuizQuestion(
                    image: imageData,
                    text: "Рейтинг этого фильма больше чем 7?",
                    correctAnswer: rating > 7
                )

                DispatchQueue.main.async { [weak self] in
                    self?.delegate?.didReceiveNextQuestion(question: question)
                }
            } catch {
                DispatchQueue.main.async { [weak self] in
                    self?.delegate?.didFailToLoadQuestion(with: error)
                }
            }
        }
    }
}

private enum QuestionFactoryError: LocalizedError {
    case noMovies
    case emptyImageData

    var errorDescription: String? {
        switch self {
        case .noMovies:
            return "Список фильмов ещё не загружен. Попробуйте загрузить данные снова."
        case .emptyImageData:
            return "Сервер не передал изображение постера."
        }
    }
}
