@testable import PathMatcher
import Foundation
import Testing

@Suite("RouteGroup Tests")
struct RouteGroupTests {
    // MARK: - Basic Group Routing

    @Suite("Basic Group Routing")
    struct BasicGroupRoutingTests {
        @Test("Single level group with literal")
        func singleLevelGroup() {
            var router = PathRouter()
            var handlerCalled = false

            router.group("users") { users in
                users.route { _, _ in
                    handlerCalled = true
                }
            }

            router.handle(URL(string: "https://example.com/users")!)
            #expect(handlerCalled)
        }

        @Test("Single level group with parameter")
        func singleLevelGroupWithParameter() {
            var router = PathRouter()
            var extractedID: String?

            router.group("users") { users in
                users.group(Parameter()) { user in
                    user.route { _, userID in
                        extractedID = userID
                    }
                }
            }

            router.handle(URL(string: "https://example.com/users/123")!)
            #expect(extractedID == "123")
        }

        @Test("Non-matching route does not call handler")
        func nonMatchingRoute() {
            var router = PathRouter()
            var handlerCalled = false

            router.group("users") { users in
                users.route { _, _ in
                    handlerCalled = true
                }
            }

            router.handle(URL(string: "https://example.com/posts")!)
            #expect(!handlerCalled)
        }
    }

    // MARK: - Nested Group Routing

    @Suite("Nested Group Routing")
    struct NestedGroupRoutingTests {
        @Test("Two level nesting with parameters")
        func twoLevelNesting() {
            var router = PathRouter()
            var extractedUserID: String?
            var extractedPostID: String?

            router.group("users") { users in
                users.group(Parameter()) { user in
                    user.group("posts") { posts in
                        posts.group(Parameter()) { post in
                            post.route { _, params in
                                let (userID, postID) = params
                                extractedUserID = userID
                                extractedPostID = postID
                            }
                        }
                    }
                }
            }

            router.handle(URL(string: "https://example.com/users/alice/posts/post-123")!)
            #expect(extractedUserID == "alice")
            #expect(extractedPostID == "post-123")
        }

        @Test("Multiple routes at different levels")
        func multipleRoutesAtDifferentLevels() {
            var router = PathRouter()
            var routes: [String] = []

            router.group("users") { users in
                users.group(Parameter()) { user in
                    // /users/:id
                    user.route { _, userID in
                        routes.append("user:\(userID)")
                    }

                    // /users/:id/posts/:postId
                    user.group("posts") { posts in
                        posts.group(Parameter()) { post in
                            post.route { _, params in
                                let (userID, postID) = params
                                routes.append("post:\(userID)/\(postID)")
                            }
                        }
                    }
                }
            }

            router.handle(URL(string: "https://example.com/users/alice")!)
            router.handle(URL(string: "https://example.com/users/bob/posts/post-456")!)

            #expect(routes == ["user:alice", "post:bob/post-456"])
        }

        @Test("Three level nesting")
        func threeLevelNesting() {
            var router = PathRouter()
            var extractedParams: (String, String, String)?

            router.group("api") { api in
                api.group("users") { users in
                    users.group(Parameter()) { user in
                        user.group("posts") { posts in
                            posts.group(Parameter()) { post in
                                post.group("comments") { comments in
                                    comments.group(Parameter()) { comment in
                                        comment.route { _, params in
                                            extractedParams = params
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            router.handle(URL(string: "https://example.com/api/users/alice/posts/post-1/comments/comment-1")!)
            #expect(extractedParams?.0 == "alice")
            #expect(extractedParams?.1 == "post-1")
            #expect(extractedParams?.2 == "comment-1")
        }
    }

    // MARK: - Mixed API Usage

    @Suite("Mixed API Usage")
    struct MixedAPIUsageTests {
        @Test("Group API and append API can coexist")
        func mixedAPIs() {
            var router = PathRouter()
            var routes: [String] = []

            // Using group API
            router.group("users") { users in
                users.group(Parameter()) { user in
                    user.route { _, userID in
                        routes.append("group:user:\(userID)")
                    }
                }
            }

            // Using traditional append API
            router.append {
                Literal("posts")
                Parameter()
            } handler: { _, postID in
                routes.append("append:post:\(postID)")
            }

            router.handle(URL(string: "https://example.com/users/alice")!)
            router.handle(URL(string: "https://example.com/posts/post-123")!)

            #expect(routes == ["group:user:alice", "append:post:post-123"])
        }

        @Test("Route order is preserved")
        func routeOrderPreserved() {
            var router = PathRouter()
            var matchedRoute: String?

            // More specific route first via group
            router.group("api") { api in
                api.group("users") { users in
                    users.group(Parameter()) { user in
                        user.route { _, _ in
                            matchedRoute = "specific"
                        }
                    }
                }
            }

            // More general route second via append
            router.append {
                Literal("api")
                Parameter()
            } handler: { _, _ in
                matchedRoute = "general"
            }

            router.handle(URL(string: "https://example.com/api/users/123")!)
            #expect(matchedRoute == "specific")

            matchedRoute = nil
            router.handle(URL(string: "https://example.com/api/other")!)
            #expect(matchedRoute == "general")
        }
    }

    // MARK: - Optional Parameter Support

    @Suite("Optional Parameter Support")
    struct OptionalParameterSupportTests {
        @Test("Optional parameter in nested group")
        func optionalParameterInNestedGroup() {
            var router = PathRouter()
            var extractedQuery: String?
            var handlerCalled = false

            router.group("search") { search in
                search.group(OptionalParameter()) { query in
                    query.route { _, q in
                        handlerCalled = true
                        extractedQuery = q
                    }
                }
            }

            // With parameter
            router.handle(URL(string: "https://example.com/search/swift")!)
            #expect(handlerCalled)
            #expect(extractedQuery == "swift")

            // Without parameter
            handlerCalled = false
            extractedQuery = "sentinel"
            router.handle(URL(string: "https://example.com/search")!)
            #expect(handlerCalled)
            #expect(extractedQuery == nil)
        }
    }

    // MARK: - Edge Cases

    @Suite("Edge Cases")
    struct EdgeCaseTests {
        @Test("Empty group does not crash")
        func emptyGroup() {
            var router = PathRouter()

            router.group("users") { _ in
                // Empty group
            }

            router.handle(URL(string: "https://example.com/users")!)
            // Should not crash, no handler called
        }

        @Test("URL with query parameters")
        func urlWithQueryParameters() {
            var router = PathRouter()
            var extractedID: String?
            var receivedURL: URL?

            router.group("users") { users in
                users.group(Parameter()) { user in
                    user.route { url, userID in
                        extractedID = userID
                        receivedURL = url
                    }
                }
            }

            let testURL = URL(string: "https://example.com/users/123?tab=profile")!
            router.handle(testURL)

            #expect(extractedID == "123")
            #expect(receivedURL?.query == "tab=profile")
        }

        @Test("Deeply nested routes work correctly")
        func deeplyNestedRoutes() {
            var router = PathRouter()
            var result: String?

            router.group("a") { a in
                a.group("b") { b in
                    b.group("c") { c in
                        c.group("d") { d in
                            d.group("e") { e in
                                e.route { _, _ in
                                    result = "matched"
                                }
                            }
                        }
                    }
                }
            }

            router.handle(URL(string: "https://example.com/a/b/c/d/e")!)
            #expect(result == "matched")

            result = nil
            router.handle(URL(string: "https://example.com/a/b/c/d")!)
            #expect(result == nil)
        }

        @Test("Parameter at root level")
        func parameterAtRootLevel() {
            var router = PathRouter()
            var extractedID: String?

            router.group(Parameter()) { item in
                item.route { _, id in
                    extractedID = id
                }
            }

            router.handle(URL(string: "https://example.com/anything")!)
            #expect(extractedID == "anything")
        }
    }
}
