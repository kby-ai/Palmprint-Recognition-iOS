import UIKit

/// One enrolled palm.
struct PalmPerson {
    let id = UUID()
    let name: String
    let image: UIImage
    let template: Data
}

/// Enrolled palms. They are kept in memory until the app closes. Use it on the main thread.
final class PalmStore {
    static let shared = PalmStore()

    private(set) var people: [PalmPerson] = []

    @discardableResult
    func add(image: UIImage, template: Data) -> PalmPerson {
        let person = PalmPerson(
            name: "Person\(Int.random(in: 10000..<20000))", image: image, template: template
        )
        people.append(person)
        return person
    }

    func remove(_ person: PalmPerson) {
        people.removeAll { $0.id == person.id }
    }
}
