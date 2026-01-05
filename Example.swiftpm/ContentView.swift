import PathMatcher
import SwiftUI

struct ContentView: View {
    @State private var path = NavigationPath()
    @State private var pathRouter: PathRouter!

    var body: some View {
        NavigationStack(path: $path) {
            RootView()
                .navigationDestination(for: UserView.Destination.self) { UserView($0) }
                .navigationDestination(for: PostView.Destination.self) { PostView($0) }
                .navigationDestination(for: SettingsView.Destination.self) { SettingsView($0) }
                .navigationDestination(for: SearchView.Destination.self) { SearchView($0) }
        }
        .environment(\.openURL, OpenURLAction { url in
            pathRouter.handle(url)
            return .handled
        })
        .onAppear {
            setupRouter()
        }
    }

    private func setupRouter() {
        guard pathRouter == nil else { return }

        pathRouter = PathRouter()

        // Hierarchical routing - "users" is defined once
        pathRouter.group("users") { users in
            users.group(Parameter()) { user in
                // /users/:id
                user.route { _, userID in
                    path.append(UserView.Destination(id: userID))
                }

                // /users/:id/posts/:postId
                user.group("posts") { posts in
                    posts.group(Parameter()) { post in
                        post.route { _, params in
                            let (userID, postID) = params
                            path.append(UserView.Destination(id: userID))
                            path.append(PostView.Destination(userID: userID, postID: postID))
                        }
                    }
                }
            }
        }

        // Flat routes still work
        pathRouter.group("settings") { settings in
            settings.route { _, _ in
                path.append(SettingsView.Destination())
            }
        }

        pathRouter.group("search") { search in
            search.group(OptionalParameter()) { query in
                query.route { _, q in
                    path.append(SearchView.Destination(query: q))
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
