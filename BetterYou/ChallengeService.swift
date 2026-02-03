import Foundation

protocol ChallengeServiceProtocol {
    func fetchDays() async throws -> [DayChallenge]
}

final class ChallengeService: ChallengeServiceProtocol {
    
    func fetchDays() async throws -> [DayChallenge] {
        // Local stub so you can run tests immediately.
        // Replace with Base44/network later.
        let dayData: [Int: (title: String, desc: String, cat: ChallengeCategory, tasks: [String])] = [
            1: (
                "Start Your Morning Right",
                "Begin your transformation journey by establishing a powerful morning routine. Today's focus is on waking up with intention and setting the tone for success.",
                .mindfulness,
                ["Drink a full glass of water within 5 minutes of waking up", "Make your bed immediately after getting up", "Take 3 deep breaths and set one intention for the day"]
            ),
            2: (
                "Focus and Productivity",
                "Master your time and attention. Today is about eliminating distractions and accomplishing what matters most.",
                .productivity,
                ["Make a to-do list with 3 priority tasks", "Turn off all non-essential notifications", "Complete one important task without multitasking"]
            ),
            3: (
                "Connection and Communication",
                "Strengthen your relationships. Today is about reaching out, listening deeply, and showing the people in your life that they matter.",
                .relationships,
                ["Send a heartfelt message to someone you care about", "give someone a genuine compliment", "Put your phone away during a conversation"]
            )
        ]
        
        return (1...31).map { day in
            if let data = dayData[day] {
                return DayChallenge(
                    dayNumber: day, title: data.title, description: data.desc, category: data.cat, beginner: data.tasks, intermediate: data.tasks + ["Extra 5-min effort"], advanced: data.tasks + ["Extra 15-min effort"]
                )
            } else {
                //Placeholder for days 4-31
                return DayChallenge(
                    dayNumber: day, title: "Growth Mindset", description: "Level up your daily habits and reflect", category: .growth, beginner: ["Complete daily task", "Reflect on progress"], intermediate: ["Complete daily task", "Reflect on progress"], advanced: ["Complete daily task", "Reflect on progress"]
                )
            }
        }
    }
}
