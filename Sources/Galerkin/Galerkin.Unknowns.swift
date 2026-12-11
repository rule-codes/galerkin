extension Galerkin {
    @frozen public struct Unknowns {
        public let components: Int
        public let count: Int
        @usableFromInline let numbers: [Int]

        @inlinable
        public init(vertices: Cardinal, components: Cardinal, held: [Int: Set<Int>] = [:]) {
            precondition(components > .zero, "a vertex has at least one unknown")
            let vertices = Int(bitPattern: vertices)
            let components = Int(bitPattern: components)
            var numbers = [Int](repeating: -1, count: vertices * components)
            var count = 0
            for vertex in (0..<vertices) {
                let fixed = held[vertex] ?? []
                for component in (0..<components) {
                    guard !fixed.contains(component) else { continue }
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

    @inlinable
    public var vertices: Int { numbers.count / components }

    @inlinable
    public subscript(vertex: Ordinal, component: Ordinal) -> Ordinal? {
        let vertex = Int(bitPattern: vertex)
        let component = Int(bitPattern: component)
        let number = numbers[components * vertex + component]
        return number >= 0 ? Ordinal(UInt(number)) : nil
    }
}

extension Galerkin.Unknowns: Hashable {}
extension Galerkin.Unknowns: Sendable {}
