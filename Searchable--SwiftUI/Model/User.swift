import Foundation

struct UsersResponse: Decodable {
    let users: [User]
    let total: Int
    let skip: Int
    let limit: Int
}

struct User: Identifiable, Decodable {
    let id: Int
    let firstName: String
    let lastName: String
    let email: String
    let image: String
    let role: String
    
    var fullName: String {
        "\(firstName) \(lastName)"
    }
}
