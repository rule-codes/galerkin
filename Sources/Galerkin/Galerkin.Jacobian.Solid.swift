extension Galerkin.Jacobian {
    @frozen public struct Solid {
        public let xi: Vector<3, Scalar>
        public let eta: Vector<3, Scalar>
        public let zeta: Vector<3, Scalar>

        @inlinable
        public init(xi: Vector<3, Scalar>, eta: Vector<3, Scalar>, zeta: Vector<3, Scalar>) {
            self.xi = xi
            self.eta = eta
            self.zeta = zeta
        }
    }
}

extension Galerkin.Jacobian.Solid {
    @inlinable
    public init<let Count: Int>(_ shape: Galerkin.Shape<3, Count, Scalar>, corners: [Count of Point<3, Scalar>]) {
        let x = Vector(corners).map { $0.x }
        let y = Vector(corners).map { $0.y }
        let z = Vector(corners).map { $0.z }
        func row(_ slopes: Vector<Count, Scalar>) -> Vector<3, Scalar> {
            Vector(x: slopes.dot(x), y: slopes.dot(y), z: slopes.dot(z))
        }
        self.init(xi: row(shape.xi), eta: row(shape.eta), zeta: row(shape.zeta))
    }

    @inlinable
    public var determinant: Scalar { xi.dot(eta.cross(zeta)) }

    @inlinable
    public func gradients<let Count: Int>(
        _ shape: Galerkin.Shape<3, Count, Scalar>
    ) -> (x: Vector<Count, Scalar>, y: Vector<Count, Scalar>, z: Vector<Count, Scalar>) {
        let a = eta.cross(zeta)
        let b = zeta.cross(xi)
        let c = xi.cross(eta)
        let det = determinant
        func along(_ a: Scalar, _ b: Scalar, _ c: Scalar) -> Vector<Count, Scalar> {
            (shape.xi.scaled(by: a) + shape.eta.scaled(by: b) + shape.zeta.scaled(by: c)).divided(by: det)
        }
        return (along(a.x, b.x, c.x), along(a.y, b.y, c.y), along(a.z, b.z, c.z))
    }
}

extension Galerkin.Jacobian.Solid: Equatable {}
extension Galerkin.Jacobian.Solid: Hashable where Scalar: Hashable {}
extension Galerkin.Jacobian.Solid: Sendable where Scalar: Sendable {}
