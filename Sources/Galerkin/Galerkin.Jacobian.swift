extension Galerkin {
    @frozen public struct Jacobian<Scalar: BinaryFloatingPoint> {
        public let xi: Vector<2, Scalar>
        public let eta: Vector<2, Scalar>

        @inlinable
        public init(xi: Vector<2, Scalar>, eta: Vector<2, Scalar>) {
            self.xi = xi
            self.eta = eta
        }
    }
}

extension Galerkin.Jacobian {
    @inlinable
    public init<let Count: Int>(_ shape: Galerkin.Shape<2, Count, Scalar>, corners: [Count of Point<2, Scalar>]) {
        let x = Vector(corners).map { $0.x }
        let y = Vector(corners).map { $0.y }
        self.init(
            xi: Vector(x: shape.xi.dot(x), y: shape.xi.dot(y)),
            eta: Vector(x: shape.eta.dot(x), y: shape.eta.dot(y))
        )
    }

    @inlinable
    public var determinant: Scalar { xi.x * eta.y - xi.y * eta.x }

    @inlinable
    public func cartesian(xi: Scalar, eta: Scalar) -> (x: Scalar, y: Scalar) {
        let det = determinant
        return ((self.eta.y * xi - self.xi.y * eta) / det, (self.xi.x * eta - self.eta.x * xi) / det)
    }

    @inlinable
    public func gradients<let Count: Int>(
        _ shape: Galerkin.Shape<2, Count, Scalar>
    ) -> (x: Vector<Count, Scalar>, y: Vector<Count, Scalar>) {
        let det = determinant
        return (
            (shape.xi.scaled(by: eta.y) - shape.eta.scaled(by: xi.y)).divided(by: det),
            (shape.eta.scaled(by: xi.x) - shape.xi.scaled(by: eta.x)).divided(by: det)
        )
    }
}

extension Galerkin.Jacobian: Equatable {}
extension Galerkin.Jacobian: Hashable where Scalar: Hashable {}
extension Galerkin.Jacobian: Sendable where Scalar: Sendable {}
