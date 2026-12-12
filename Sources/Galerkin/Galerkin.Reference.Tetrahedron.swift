extension Galerkin.Reference {
    @frozen public enum Tetrahedron {}
}

extension Galerkin.Reference.Tetrahedron {
    @inlinable
    public static func corners<Scalar: BinaryFloatingPoint>(_: Scalar.Type = Scalar.self) -> [Point<3, Scalar>] {
        [Point(x: 0, y: 0, z: 0), Point(x: 1, y: 0, z: 0), Point(x: 0, y: 1, z: 0), Point(x: 0, y: 0, z: 1)]
    }

    @inlinable
    public static func shape<Scalar: BinaryFloatingPoint>(at point: Point<3, Scalar>) -> Galerkin.Shape<Scalar> {
        Galerkin.Shape(
            values: [1 - point.x - point.y - point.z, point.x, point.y, point.z],
            xi: [-1, 1, 0, 0],
            eta: [-1, 0, 1, 0],
            zeta: [-1, 0, 0, 1]
        )
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint, Degree: BinaryInteger>(
        degree: Degree,
        _: Scalar.Type = Scalar.self
    ) -> Galerkin.Quadrature<3, Scalar> {
        let degree = Int(degree)
        precondition(degree >= 0, "a degree is not negative")
        let first = Galerkin.Quadrature<1, Scalar>.gauss(count: Cardinal(UInt(degree / 2 + 1)))
        let second = Galerkin.Quadrature<1, Scalar>.gauss(count: Cardinal(UInt((degree + 1) / 2 + 1)))
        let third = Galerkin.Quadrature<1, Scalar>.gauss(count: Cardinal(UInt((degree + 2) / 2 + 1)))
        var points: [Point<3, Scalar>] = []
        var weights: [Scalar] = []
        points.reserveCapacity(first.nodes.count * second.nodes.count * third.nodes.count)
        weights.reserveCapacity(first.nodes.count * second.nodes.count * third.nodes.count)
        for (w, outer) in zip(third.nodes, third.weights) {
            let c = (1 + w) / 2
            for (v, middle) in zip(second.nodes, second.weights) {
                let b = (1 + v) / 2
                for (u, inner) in zip(first.nodes, first.weights) {
                    let a = (1 + u) / 2
                    points.append(Point(x: a * (1 - b) * (1 - c), y: b * (1 - c), z: c))
                    weights.append(outer * middle * inner * (1 - b) * (1 - c) * (1 - c) / 8)
                }
            }
        }
        return Galerkin.Quadrature(points: points, weights: weights, degree: degree)
    }
}
