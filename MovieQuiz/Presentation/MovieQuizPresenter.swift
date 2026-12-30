


import Foundation
import UIKit

final class MovieQuizPresenter: QuestionFactoryDelegate {
    private let statisticService: StatisticServiceProtocol
    private var questionFactory: QuestionFactoryProtocol?
    private weak var viewController: MovieQuizViewControllerProtocol?
    var currentQuestion: QuizQuestion?
    var correctAnswers = 0
    let questionsAmount = 10
    private var currentQuestionIndex = 0

    // MARK: - Initialization

    init(viewController: MovieQuizViewControllerProtocol) {        self.viewController = viewController

        statisticService = StatisticService()

        questionFactory = QuestionFactory(
            moviesLoader: MoviesLoader(),
            delegate: self
        )

        questionFactory?.loadData()
        viewController.showLoadingIndicator()
    }
    // MARK: - Convert

    func convert(model: QuizQuestion) -> QuizStepViewModel {
        QuizStepViewModel(
            image: UIImage(data: model.image) ?? UIImage(),
            question: model.text,
            questionNumber: "\(currentQuestionIndex + 1)/\(questionsAmount)"
        )
    }

    // MARK: - Question Index

    func isLastQuestion() -> Bool {
        currentQuestionIndex == questionsAmount - 1
    }
    func resetQuestionIndex() {
        currentQuestionIndex = 0
    }
    func switchToNextQuestion() {
        currentQuestionIndex += 1
    }

    // MARK: - Actions

    func yesButtonClicked() {
        didAnswer(isYes: true)
    }
    func noButtonClicked() {
        didAnswer(isYes: false)
    }
    private func didAnswer(isYes: Bool) {
        guard let currentQuestion = currentQuestion else {
            return
        }
        showAnswerResult(
            isCorrect: isYes == currentQuestion.correctAnswer
        )
    }
    func didAnswer(isCorrectAnswer: Bool) {
        if isCorrectAnswer {
            correctAnswers += 1
        }
    }
    func showAnswerResult(isCorrect: Bool) {
        didAnswer(isCorrectAnswer: isCorrect)

        viewController?.highlightImageBorder(
            isCorrectAnswer: isCorrect
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            self.proceedToNextQuestionOrResults()
        }
    }
    // MARK: - QuestionFactoryDelegate

    func didReceiveNextQuestion(question: QuizQuestion?) {
        guard let question = question else {
            return
        }
        viewController?.hideLoadingIndicator()
        currentQuestion = question
        let viewModel = convert(model: question)
        viewController?.show(quiz: viewModel)
    }
    func didLoadDataFromServer() {
        questionFactory?.requestNextQuestion()
    }
    func didFailToLoadData(with error: Error) {
        viewController?.showNetworkError(
            message: error.localizedDescription
        ) { [weak self] in
            self?.loadData()
        }
    }
    func didFailToLoadQuestion(with error: Error) {
        viewController?.hideLoadingIndicator()

        viewController?.showNetworkError(
            message: error.localizedDescription
        ) { [weak self] in
            guard let self = self else { return }

            self.viewController?.showLoadingIndicator()
            self.questionFactory?.retryCurrentQuestion()
        }
    }
    // MARK: - Game Flow

    func loadData() {
        resetGame()
        viewController?.showLoadingIndicator()
        questionFactory?.loadData()
    }
    private func proceedToNextQuestionOrResults() {
        if isLastQuestion() {
            let viewModel = QuizResultsViewModel(
                title: "Этот раунд окончен!",
                text: makeResultsMessage(),
                buttonText: "Сыграть ещё раз"
            )

            viewController?.show(quiz: viewModel)
        } else {
            switchToNextQuestion()
            questionFactory?.requestNextQuestion()
        }
    }
    func makeResultsMessage() -> String {
        statisticService.store(
            correct: correctAnswers,
            total: questionsAmount
        )

        let bestGame = statisticService.bestGame
        let totalPlaysCountLine = "Количество сыгранных квизов: \(statisticService.gamesCount)"
        let currentGameResultLine = "Ваш результат: \(correctAnswers)/\(questionsAmount)"
        let bestGameInfoLine = "Рекорд: \(bestGame.correct)/\(bestGame.total) (\(bestGame.date.dateTimeString))"
        let averageAccuracyLine = "Средняя точность: \(String(format: "%.2f", statisticService.totalAccuracy))%"
        let resultMessage = [
            currentGameResultLine,
            totalPlaysCountLine,
            bestGameInfoLine,
            averageAccuracyLine
        ].joined(separator: "\n")
        return resultMessage
    }

    func resetGame() {
        correctAnswers = 0
        resetQuestionIndex()
    }
    func restartGame() {
        resetGame()
        questionFactory?.requestNextQuestion()
    }
}
