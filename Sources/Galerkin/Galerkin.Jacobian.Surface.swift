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
    public init(_ shape: Galerkin.Shape<Scalar>, corners: [Point<3, Scalar>]) {
        precondition(corners.count == shape.count, "one corner per shape function")
        var xi = Vector<3, Scalar>.zero
        var eta = Vector<3, Scalar>.zero
        for index in corners.indices {
            let corner = corners[index].coordinates
            xi += corner.scaled(by: shape.xi[index])
            eta += corner.scaled(by: shape.eta[index])
        }
        self.init(xi: xi, eta: eta)
    }

    @inlinable
    public var normal: Vector<3, Scalar> { xi.cross(eta) }

    @inlinable
    public var determinant: Scalar { normal.length }
}

extension Galerkin.Jacobian.Surface: Equatable {}
extension Galerkin.Jacobian.Surface: Hashable where Scalar: Hashable {}
extension Galerkin.Jacobian.Surface: Sendable where Scalar: Sendable {}
