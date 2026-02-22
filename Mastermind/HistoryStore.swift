//
//  HistoryStore.swift
//  Mastermind
//
//  Created by 万俟修杰 on 2025/10/28.
//
import Foundation

enum HistoryStore {
    private static let key = "mastermind_history"
    /// load all saved game results from UserDefaults
    static func load() -> [GameResult] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([GameResult].self, from: data)) ?? []
    }
    /// save given list of game results to UserDefaults
    static func save(_ items: [GameResult]) {
        let data = try? JSONEncoder().encode(items)
        UserDefaults.standard.set(data, forKey: key)
    }
    /// add a new game result to the beginning of the history
    static func append(_ result: GameResult) {
        var items = load()
        items.insert(result, at: 0)
        save(items)
    }
    /// remove all saved game results
    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
