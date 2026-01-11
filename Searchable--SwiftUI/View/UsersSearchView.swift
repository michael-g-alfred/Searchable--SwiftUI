import SwiftUI

struct UsersSearchView: View {
    
    @StateObject private var vm = UsersViewModel()
    
    var body: some View {
        NavigationStack {
            List(vm.users) { user in
                HStack(spacing: 12) {
                    AsyncImage(url: URL(string: user.image)) { image in
                        image.resizable()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
                    
                    VStack(alignment: .leading) {
                        Text(user.fullName)
                            .font(.headline)
                        Text(user.email)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .overlay {
                if vm.isLoading {
                    ProgressView()
                }
            }
            .navigationTitle("Users")
            .searchable(
                text: $vm.query,
                placement: .navigationBarDrawer(displayMode:.automatic),
                prompt: "Search users"
            )
            .onChange(of: vm.query) {
                vm.onQueryChange()
            }
        }
    }
}
