extension Galerkin.Quadrature {
    @frozen public struct Sample {
        public let point: Point<N, Scalar>
        public let weight: Scalar

        @inlinable
        public init(point: Point<N, Scalar>, weight: Scalar) {
            self.point = point
            self.weight = weight
        }
    }
}

extension Galerkin.Quadrature.Sample: Equatable {}
extension Galerkin.Quadrature.Sample: Hashable where Scalar: Hashable {}
extension Galerkin.Quadrature.Sample: Sendable where Scalar: Sendable {}
