extension Galerkin {
    public enum Error: Swift.Error, Hashable, Sendable {
        case vertex(Int)
        case matrix
        case components
        case direction
    }
}
