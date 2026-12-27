extension Galerkin {
    @frozen public struct Shape<let N: Int, let Count: Int, Scalar: BinaryFloatingPoint> {
        public let values: Vector<Count, Scalar>
        public let slopes: Vector<N, Vector<Count, Scalar>>

        @inlinable
        public init(values: Vector<Count, Scalar>, slopes: Vector<N, Vector<Count, Scalar>>) {
            self.values = values
            self.slopes = slopes
        }
    }
}

extension Galerkin.Shape {
    @inlinable
    public func interpolated(_ corners: Vector<Count, Scalar>) -> Scalar { values.dot(corners) }
}

extension Galerkin.Shape where N == 2 {
    @inlinable
    public var xi: Vector<Count, Scalar> { slopes.x }

    @inlinable
    public var eta: Vector<Count, Scalar> { slopes.y }
}

extension Galerkin.Shape where N == 3 {
    @inlinable
    public var xi: Vector<Count, Scalar> { slopes.x }

    @inlinable
    public var eta: Vector<Count, Scalar> { slopes.y }

    @inlinable
    public var zeta: Vector<Count, Scalar> { slopes.z }
}

extension Galerkin.Shape: Equatable {}
extension Galerkin.Shape: Hashable where Scalar: Hashable {}
extension Galerkin.Shape: Sendable where Scalar: Sendable {}
