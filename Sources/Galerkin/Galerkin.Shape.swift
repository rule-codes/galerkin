extension Galerkin {
    @frozen public struct Shape<Scalar: BinaryFloatingPoint> {
        public let values: [Scalar]
        public let xi: [Scalar]
        public let eta: [Scalar]
        public let zeta: [Scalar]

        @inlinable
        public init(values: [Scalar], xi: [Scalar], eta: [Scalar], zeta: [Scalar] = []) {
            precondition(values.count == xi.count && values.count == eta.count, "one value and gradient per corner")
            precondition(zeta.isEmpty || zeta.count == values.count, "no ζ, or one per corner")
            self.values = values
            self.xi = xi
            self.eta = eta
            self.zeta = zeta
        }
    }
}

extension Galerkin.Shape {
    @inlinable
    public var count: Int { values.count }

    @inlinable
    public func interpolated(_ corners: [Scalar]) -> Scalar {
        precondition(corners.count == count, "one value per corner")
        var sum: Scalar = 0
        for index in values.indices { sum += values[index] * corners[index] }
        return sum
    }
}

extension Galerkin.Shape: Equatable {}
extension Galerkin.Shape: Hashable where Scalar: Hashable {}
extension Galerkin.Shape: Sendable where Scalar: Sendable {}
