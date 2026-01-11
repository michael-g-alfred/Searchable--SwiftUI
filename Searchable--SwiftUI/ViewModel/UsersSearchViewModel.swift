import Foundation
import Combine

@MainActor
final class UsersViewModel: ObservableObject {
    
    @Published var query: String = ""
    @Published var users: [User] = []
    @Published var isLoading = false
    
    private var task: Task<Void, Never>?
    
    init() {
        loadAllUsers()
    }
    
    func onQueryChange() {
        task?.cancel()
        
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        
        guard !trimmed.isEmpty else {
            loadAllUsers()
            return
        }
        
        task = Task {
            try? await Task.sleep(nanoseconds: 400_000_000)
            guard !Task.isCancelled else { return }
            
            isLoading = true
            defer { isLoading = false }
            
            do {
                let result = try await searchUsers(query: trimmed)
                guard !Task.isCancelled else { return }
                users = result
            } catch {
                guard !Task.isCancelled else { return }
                users = []
            }
        }
    }
    
    private func loadAllUsers() {
        task?.cancel()
        
        task = Task {
            isLoading = true
            defer { isLoading = false }
            
            do {
                let result = try await fetchAllUsers()
                guard !Task.isCancelled else { return }
                users = result
            } catch {
                users = []
            }
        }
    }
    
        // MARK: - API
    
    private func fetchAllUsers() async throws -> [User] {
        let url = URL(string: "https://dummyjson.com/users")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(UsersResponse.self, from: data)
        return response.users
    }
    
    private func searchUsers(query: String) async throws -> [User] {
        var components = URLComponents(string: "https://dummyjson.com/users/search")!
        components.queryItems = [
            URLQueryItem(name: "q", value: query)
        ]
        
        let url = components.url!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(UsersResponse.self, from: data)
        return response.users
    }
}
