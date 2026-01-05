import Foundation

// MARK: - Two Parameter Tuple Extensions

extension RouteGroup where ParentOutput == (String, String) {
    /// Creates a child group with a parameter component.
    ///
    /// Flattens `(String, String)` + `C.Output` into `(String, String, C.Output)`.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<(String, String, C.Output)>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<(String, String, C.Output)>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}

// MARK: - Three Parameter Tuple Extensions

extension RouteGroup where ParentOutput == (String, String, String) {
    /// Creates a child group with a parameter component.
    ///
    /// Flattens `(String, String, String)` + `C.Output` into `(String, String, String, C.Output)`.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<(String, String, String, C.Output)>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<(String, String, String, C.Output)>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}

// MARK: - Four Parameter Tuple Extensions

extension RouteGroup where ParentOutput == (String, String, String, String) {
    /// Creates a child group with a parameter component.
    ///
    /// Flattens `(String, String, String, String)` + `C.Output` into `(String, String, String, String, C.Output)`.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<(String, String, String, String, C.Output)>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<(String, String, String, String, C.Output)>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}

// MARK: - Five Parameter Tuple Extensions

extension RouteGroup where ParentOutput == (String, String, String, String, String) {
    /// Creates a child group with a parameter component.
    ///
    /// Flattens `(String, String, String, String, String)` + `C.Output` into `(String, String, String, String, String, C.Output)`.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<(String, String, String, String, String, C.Output)>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<(String, String, String, String, String, C.Output)>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}

// MARK: - Optional String Tuple Extensions

extension RouteGroup where ParentOutput == (String, String?) {
    /// Creates a child group with a parameter component.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<(String, String?, C.Output)>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<(String, String?, C.Output)>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}

extension RouteGroup where ParentOutput == (String?, String) {
    /// Creates a child group with a parameter component.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<(String?, String, C.Output)>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<(String?, String, C.Output)>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}

extension RouteGroup where ParentOutput == (String?, String?) {
    /// Creates a child group with a parameter component.
    public mutating func group<C: PathComponent>(
        _ component: C,
        children: (inout RouteGroup<(String?, String?, C.Output)>) -> Void
    ) {
        let childPattern = PathMatcherFactory.concatenate(
            parentPattern,
            component.pattern
        )
        var childGroup = RouteGroup<(String?, String?, C.Output)>(parentPattern: childPattern)
        children(&childGroup)
        collectedRoutes.append(contentsOf: childGroup.collectedRoutes)
    }
}
