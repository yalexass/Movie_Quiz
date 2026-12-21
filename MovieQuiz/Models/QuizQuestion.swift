
import UIKit
struct QuizQuestion {
    let image: Data
    let text: String
    let correctAnswer: Bool
}
private func convert(model: QuizQuestion, currentQuestionIndex: Int, questionsAmount: Int) -> QuizStepViewModel {
    return QuizStepViewModel(
        image: UIImage(data: model.image) ?? UIImage(),
        question: model.text,
        questionNumber: "\(currentQuestionIndex + 1)/\(questionsAmount)")
}



