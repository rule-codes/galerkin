extension Galerkin {
    @frozen public struct Assembly<Scalar: BinaryFloatingPoint> {
        public let unknowns: Unknowns
        public let rotations: [Int: Rotation<Scalar>]
        @usableFromInline var storage: [Sparse.Symmetric<Scalar>.Entry]

        @inlinable
        public init(_ unknowns: Unknowns, rotations: [Int: Rotation<Scalar>] = [:]) {
            self.unknowns = unknowns
            self.rotations = rotations
            self.storage = []
        }
    }
}

extension Galerkin.Assembly {
    @inlinable
    public var entries: [Sparse.Symmetric<Scalar>.Entry] { storage }

    @inlinable
    public mutating func add(_ matrix: [Scalar], at corners: [Int]) {
        let components = unknowns.components
        let order = components * corners.count
        precondition(matrix.count == order * order, "one row and column per component of each corner")
        var matrix = matrix
        for (local, vertex) in corners.enumerated() {
            rotations[vertex]?.turn(&matrix, order: Cardinal(UInt(order)), offset: Ordinal(UInt(components * local)))
        }
        var map: [Ordinal?] = []
        map.reserveCapacity(order)
        for vertex in corners {
            for component in (0..<components) {
                map.append(unknowns[Ordinal(UInt(vertex)), Ordinal(UInt(component))])
            }
        }
        for a in (0..<order) {
            guard let row = map[a] else { continue }
            for b in (a..<order) {
                guard let column = map[b] else { continue }
                storage.append(Sparse.Symmetric.Entry(row, column, matrix[order * a + b]))
            }
        }
    }

    @inlinable
    public var matrix: Sparse.Symmetric<Scalar> {
        do throws(Sparse.Error) {
            return try Sparse.Symmetric(order: Cardinal(UInt(unknowns.count)), entries: storage)
        } catch {
            preconditionFailure("every unknown is numbered below the order")
        }
    }
}

extension Galerkin.Assembly: Equatable {}
extension Galerkin.Assembly: Sendable where Scalar: Sendable {}
