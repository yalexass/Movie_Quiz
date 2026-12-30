import Foundation

protocol QuestionFactoryProtocol {
    func requestNextQuestion()
    func retryCurrentQuestion()
    func loadData()
}
