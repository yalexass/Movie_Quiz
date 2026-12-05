
import Foundation
final class StatisticService {
    private let storage = UserDefaults.standard
    private var totalCorrectAnswers: Int {
        get {
            return storage.integer(forKey: "totalCorrectAnswers")
        }
        set {
            storage.set(newValue, forKey: "totalCorrectAnswers")
        }
    }
    
    private var totalQuestionsAsked: Int {
        get {
            return storage.integer(forKey: "totalQuestionsAsked")
        }
        set {
            storage.set(newValue, forKey: "totalQuestionsAsked")
        }
    }
    private enum Keys: String {
        case gamesCount
        case bestGameCorrect
        case bestGameTotal
        case bestGameDate
        case totalCorrectAnswers
        case totalQuestionsAsked
    }
}
extension StatisticService: StatisticServiceProtocol {
    var bestGame: GameResult {
        get {
            let correct = storage.integer(forKey: "bestGameCorrect")
            let total = storage.integer(forKey: "bestGameTotal")
            let date = storage.object(forKey: "bestGameDate") as? Date ?? Date()
            
            return GameResult(
                correct: correct,
                total: total,
                date: date
            )
        }
        set {
            storage.set(newValue.correct, forKey: "bestGameCorrect")
            storage.set(newValue.total, forKey: "bestGameTotal")
            storage.set(newValue.date, forKey: "bestGameDate")
        }
    }
    var totalAccuracy: Double {
        guard totalQuestionsAsked > 0 else {
            return 0
        }
        
        return Double(totalCorrectAnswers) / Double(totalQuestionsAsked) * 100
    }
    var gamesCount: Int {
        get {
            return storage.integer(forKey: Keys.gamesCount.rawValue)
        }
        set {
            storage.set(newValue, forKey: Keys.gamesCount.rawValue)
        }
    }
    func store(correct count: Int, total amount: Int) {
        totalCorrectAnswers += count
        totalQuestionsAsked += amount
        
        gamesCount += 1
        
        let newGame = GameResult(
            correct: count,
            total: amount,
            date: Date()
        )
        
        if newGame.isBetterThan(bestGame) {
            bestGame = newGame
        }
    }
}

