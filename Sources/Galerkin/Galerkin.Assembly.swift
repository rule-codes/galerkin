extension Galerkin {
    @frozen public struct Assembly<let Components: Int, Scalar: BinaryFloatingPoint> {
        public let unknowns: Unknowns<Components>
        public let rotations: [Int: Rotation<Components, Scalar>]
        @usableFromInline var storage: [Sparse.Symmetric<Scalar>.Entry]

        @inlinable
        public init(_ unknowns: Unknowns<Components>, rotations: [Int: Rotation<Components, Scalar>] = [:]) {
            self.unknowns = unknowns
            self.rotations = rotations
            self.storage = []
        }
    }
}

extension Galerkin.Assembly {
    @inlinable
    public mutating func add(_ matrix: [Scalar], at corners: [Int]) throws(Galerkin.Error) {
        var map: [Ordinal?] = []
        map.reserveCapacity(corners.count &* Components)
        for vertex in corners {
            guard let numbers = unknowns.row(of: vertex)?.components else { throw .vertex(vertex) }
            for component in numbers.indices { map.append(numbers[component]) }
        }
        let order = map.count
        guard order.multipliedReportingOverflow(by: order) == (matrix.count, false) else { throw .matrix }
        var matrix = matrix
        if !rotations.isEmpty {
            for (corner, vertex) in corners.enumerated() {
                rotations[vertex]?.turn(&matrix, order: order, offset: corner &* Components)
            }
        }
        for (a, row) in map.enumerated() {
            guard let row else { continue }
            for b in (a..<order) {
                guard let column = map[b] else { continue }
                storage.append(Sparse.Symmetric.Entry(row, column, matrix[order &* a &+ b]))
            }
        }
    }

    @inlinable
    public var matrix: Sparse.Symmetric<Scalar> {
        do throws(Sparse.Error) {
            return try Sparse.Symmetric(order: unknowns.count, entries: storage)
        } catch {
            preconditionFailure("every unknown is numbered below the order")
        }
    }
}

extension Galerkin.Assembly: Hashable {}
extension Galerkin.Assembly: Sendable where Scalar: Sendable {}
