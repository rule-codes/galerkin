extension Galerkin.Jacobian {
    @frozen public struct Surface {
        public let xi: Vector<3, Scalar>
        public let eta: Vector<3, Scalar>

        @inlinable
        public init(xi: Vector<3, Scalar>, eta: Vector<3, Scalar>) {
            self.xi = xi
            self.eta = eta
        }
    }
}

extension Galerkin.Jacobian.Surface {
    @inlinable
    public init<let Count: Int>(_ shape: Galerkin.Shape<2, Count, Scalar>, corners: [Count of Point<3, Scalar>]) {
        let x = Vector(corners).map { $0.x }
        let y = Vector(corners).map { $0.y }
        let z = Vector(corners).map { $0.z }
        func row(_ slopes: Vector<Count, Scalar>) -> Vector<3, Scalar> {
            Vector(x: slopes.dot(x), y: slopes.dot(y), z: slopes.dot(z))
        }
        self.init(xi: row(shape.xi), eta: row(shape.eta))
    }

    @inlinable
    public var normal: Vector<3, Scalar> { xi.cross(eta) }

    @inlinable
    public var determinant: Scalar { normal.length }
}

extension Galerkin.Jacobian.Surface: Equatable {}
extension Galerkin.Jacobian.Surface: Hashable where Scalar: Hashable {}
extension Galerkin.Jacobian.Surface: Sendable where Scalar: Sendable {}
