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
    public init(_ shape: Galerkin.Shape<Scalar>, corners: [Point<2, Scalar>]) {
        precondition(corners.count == shape.count, "one corner per shape function")
        var xXi: Scalar = 0
        var yXi: Scalar = 0
        var xEta: Scalar = 0
        var yEta: Scalar = 0
        for index in corners.indices {
            xXi += shape.xi[index] * corners[index].x
            yXi += shape.xi[index] * corners[index].y
            xEta += shape.eta[index] * corners[index].x
            yEta += shape.eta[index] * corners[index].y
        }
        self.init(xi: Vector(x: xXi, y: yXi), eta: Vector(x: xEta, y: yEta))
    }

    @inlinable
    public var determinant: Scalar { xi.x * eta.y - xi.y * eta.x }

    @inlinable
    public func cartesian(xi: Scalar, eta: Scalar) -> (x: Scalar, y: Scalar) {
        let det = determinant
        return ((self.eta.y * xi - self.xi.y * eta) / det, (self.xi.x * eta - self.eta.x * xi) / det)
    }

    @inlinable
    public func gradients(_ shape: Galerkin.Shape<Scalar>) -> (x: [Scalar], y: [Scalar]) {
        var x: [Scalar] = []
        var y: [Scalar] = []
        x.reserveCapacity(shape.count)
        y.reserveCapacity(shape.count)
        for index in (0..<shape.count) {
            let gradient = cartesian(xi: shape.xi[index], eta: shape.eta[index])
            x.append(gradient.x)
            y.append(gradient.y)
        }
        return (x, y)
    }
}

extension Galerkin.Jacobian: Equatable {}
extension Galerkin.Jacobian: Hashable where Scalar: Hashable {}
extension Galerkin.Jacobian: Sendable where Scalar: Sendable {}
