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
    public init(_ shape: Galerkin.Shape<Scalar>, corners: [Point<3, Scalar>]) {
        precondition(corners.count == shape.count, "one corner per shape function")
        precondition(shape.zeta.count == shape.count, "a solid cell's shape")
        var xi = Vector<3, Scalar>.zero
        var eta = Vector<3, Scalar>.zero
        var zeta = Vector<3, Scalar>.zero
        for index in corners.indices {
            let corner = corners[index].coordinates
            xi += corner.scaled(by: shape.xi[index])
            eta += corner.scaled(by: shape.eta[index])
            zeta += corner.scaled(by: shape.zeta[index])
        }
        self.init(xi: xi, eta: eta, zeta: zeta)
    }

    @inlinable
    public var determinant: Scalar { xi.dot(eta.cross(zeta)) }

    @inlinable
    public func cartesian(xi a: Scalar, eta b: Scalar, zeta c: Scalar) -> (x: Scalar, y: Scalar, z: Scalar) {
        let sum = eta.cross(zeta).scaled(by: a) + zeta.cross(xi).scaled(by: b) + xi.cross(eta).scaled(by: c)
        let det = determinant
        return (sum.x / det, sum.y / det, sum.z / det)
    }

    @inlinable
    public func gradients(_ shape: Galerkin.Shape<Scalar>) -> (x: [Scalar], y: [Scalar], z: [Scalar]) {
        precondition(shape.zeta.count == shape.count, "a solid cell's shape")
        var x: [Scalar] = []
        var y: [Scalar] = []
        var z: [Scalar] = []
        x.reserveCapacity(shape.count)
        y.reserveCapacity(shape.count)
        z.reserveCapacity(shape.count)
        for index in (0..<shape.count) {
            let gradient = cartesian(xi: shape.xi[index], eta: shape.eta[index], zeta: shape.zeta[index])
            x.append(gradient.x)
            y.append(gradient.y)
            z.append(gradient.z)
        }
        return (x, y, z)
    }
}

extension Galerkin.Jacobian.Solid: Equatable {}
extension Galerkin.Jacobian.Solid: Hashable where Scalar: Hashable {}
extension Galerkin.Jacobian.Solid: Sendable where Scalar: Sendable {}
