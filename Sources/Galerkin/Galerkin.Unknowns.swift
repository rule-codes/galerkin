extension Galerkin {
    /// The numbering of a model's unknowns: `components` at every vertex, numbered vertex by vertex and component by
    /// component from zero, skipping those that are held.
    public struct Unknowns {
        /// How many unknowns each vertex has before any is held.
        public let components: Int
        /// How many unknowns are numbered: the order of the assembled matrices.
        public let count: Int
        /// The number of each vertex's each component, or −1 where it is held.
        @usableFromInline let numbers: [Int]

        /// Numbers `components` unknowns at each of `vertices` vertices, except the components `held` names for a
        /// vertex.
        @inlinable
        public init(vertices: Cardinal, components: Cardinal, held: [Int: Set<Int>] = [:]) {
            precondition(components > .zero, "a vertex has at least one unknown")
            let vertices = Int(bitPattern: vertices)
            let components = Int(bitPattern: components)
            var numbers = [Int](repeating: -1, count: vertices * components)
            var count = 0
            (0..<vertices).forEach { vertex in
                let fixed = held[vertex] ?? []
                (0..<components).forEach { component in
                    guard !fixed.contains(component) else { return }
                    numbers[components * vertex + component] = count
                    count += 1
                }
            }
            self.components = components
            self.count = count
            self.numbers = numbers
        }
    }
}

extension Galerkin.Unknowns {
    @available(*, deprecated, message: "rewrite: init(vertices: Cardinal(UInt($0)), components: Cardinal(UInt($1)))")
    @inlinable
    public init(vertices: Int, components: Int) {
        self.init(vertices: Cardinal(UInt(vertices)), components: Cardinal(UInt(components)))
    }

    @available(
        *,
        deprecated,
        message: "rewrite: init(vertices: Cardinal(UInt($0)), components: Cardinal(UInt($1)), held: $2)"
    )
    @inlinable
    public init(vertices: Int, components: Int, held: [Int: Set<Int>]) {
        self.init(vertices: Cardinal(UInt(vertices)), components: Cardinal(UInt(components)), held: held)
    }

    /// How many vertices are numbered.
    @inlinable
    public var vertices: Int { numbers.count / components }

    /// The number of `component` at `vertex`, or nil where it is held.
    @inlinable
    public subscript(vertex: Ordinal, component: Ordinal) -> Ordinal? {
        let vertex = Int(bitPattern: vertex)
        let component = Int(bitPattern: component)
        let number = numbers[components * vertex + component]
        return number >= 0 ? Ordinal(UInt(number)) : nil
    }

    @available(*, deprecated, message: "subscript with Ordinal(UInt(vertex)), Ordinal(UInt(component)); it returns an Ordinal")
    @inlinable
    public subscript(vertex: Int, component: Int) -> Int? {
        self[Ordinal(UInt(vertex)), Ordinal(UInt(component))].map(Int.init(bitPattern:))
    }
}

extension Galerkin.Unknowns: Hashable {}
extension Galerkin.Unknowns: Sendable {}
