extension Galerkin {
    public enum Error: Swift.Error, Hashable {
        case vertex(Int)
        case matrix
        case components
        case direction
    }
}
