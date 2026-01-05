import Foundation

/// A type-erased route handler for internal use.
internal struct AnyRoute {
    let matcher: ([String]) -> Any?
    let handler: (URL, Any) -> Void
}

/// A hierarchical route group that allows nesting routes without repeating parent patterns.
///
/// `RouteGroup` enables you to define nested routes in a tree structure, avoiding repetition
/// of common path prefixes. Each group maintains its parent pattern and can contain
/// child groups or route handlers.
///
/// ## Overview
///
/// Instead of repeating path segments:
/// ```swift
/// router.append { "users"; Parameter() } handler: { ... }
/// router.append { "users"; Parameter(); "posts"; Parameter() } handler: { ... }
/// ```
///
/// Use hierarchical groups:
/// ```swift
/// router.group("users") { users in
///     users.group(Parameter()) { user in
///         user.route { url, userID in
///             print("User: \(userID)")
///         }
///         user.group("posts") { posts in
///             posts.group(Parameter()) { post in
///                 post.route { url, (userID, postID) in
///                     print("Post \(postID) by \(userID)")
///                 }
///             }
///         }
///     }
/// }
/// ```
public struct RouteGroup<ParentOutput> {
    internal let parentPattern: PathPattern<ParentOutput>
    internal var collectedRoutes: [AnyRoute] = []

    internal init(parentPattern: PathPattern<ParentOutput>) {
        self.parentPattern = parentPattern
    }

    /// Registers a handler for the current path pattern.
    ///
    /// - Parameter handler: A closure that receives the URL and the extracted parameters.
    public mutating func route(handler: @escaping (URL, ParentOutput) -> Void) {
        let pattern = parentPattern
        collectedRoutes.append(AnyRoute(
            matcher: { components in
                var index = components.startIndex
                guard let result = pattern.match(components, &index),
                      index == components.endIndex else {
                    return nil
                }
                return result
            },
            handler: { url, output in
                handler(url, output as! ParentOutput)
            }
        ))
    }

    /// Creates a child group with a literal path segment.
    ///
    /// - Parameters:
    ///   - literal: The literal path segment to match.
    ///   - children: A closure that configures the child group.
    public mutating func group(
        _ literal: String,
        children: (inout RouteGroup<ParentOutput>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            Literal(literal).pattern
        )
        var childGroup = RouteGroup<ParentOutput>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}

// MARK: - Void Parent Extensions

extension RouteGroup where ParentOutput == Void {
    /// Creates a child group with a parameter component.
    ///
    /// When the parent output is `Void`, the child group's output becomes the parameter's output type.
    ///
    /// - Parameters:
    ///   - component: The parameter component to match.
    ///   - children: A closure that configures the child group.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<C.Output>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<C.Output>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}

// MARK: - Single Parameter Parent Extensions

extension RouteGroup where ParentOutput == String {
    /// Creates a child group with a parameter component.
    ///
    /// When the parent output is `String`, the child group's output becomes `(String, C.Output)`.
    ///
    /// - Parameters:
    ///   - component: The parameter component to match.
    ///   - children: A closure that configures the child group.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<(String, C.Output)>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<(String, C.Output)>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}

extension RouteGroup where ParentOutput == String? {
    /// Creates a child group with a parameter component.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<(String?, C.Output)>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<(String?, C.Output)>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}
