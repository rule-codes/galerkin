extension Galerkin {
    @frozen public struct Unknowns<let Components: Int> {
        public let count: Cardinal
        @usableFromInline let numbers: [Vector<Components, Ordinal?>]

        @inlinable
        public init(vertices: Cardinal, held: [Int: Set<Int>] = [:]) {
            var numbers: [Vector<Components, Ordinal?>] = []
            numbers.reserveCapacity(Int(clamping: vertices))
            var count: UInt = 0
            for _ in (0..<UInt(vertices)) {
                let fixed = held[numbers.count] ?? []
                var row = Vector<Components, Ordinal?>(repeating: nil)
                for component in row.components.indices {
                    guard !fixed.contains(component) else { continue }
                    row.components[component] = Ordinal(count)
                    count += 1
                }
                numbers.append(row)
            }
            self.count = Cardinal(count)
            self.numbers = numbers
        }
    }
}

extension Galerkin.Unknowns {

    @inlinable
    public var vertices: Int { numbers.count }

    @inlinable
    public subscript(vertex: Ordinal, component: Ordinal) -> Ordinal? {
        let component = Int(bitPattern: component)
        guard let row = row(of: Int(bitPattern: vertex))?.components, component >= 0, component < row.count else {
            return nil
        }
        return row[component]
    }

    @inlinable
    func row(of vertex: Int) -> Vector<Components, Ordinal?>? {
        guard vertex >= 0, vertex < numbers.count else { return nil }
        return numbers[vertex]
    }
}

extension Galerkin.Unknowns: Hashable {}
