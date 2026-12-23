extension Galerkin.Reference {
    @frozen public enum Triangle {}
}

extension Galerkin.Reference.Triangle {
    @inlinable
    public static func corners<Scalar: BinaryFloatingPoint>(_: Scalar.Type = Scalar.self) -> [Point<2, Scalar>] {
        [Point(x: 0, y: 0), Point(x: 1, y: 0), Point(x: 0, y: 1)]
    }

    @inlinable
    public static func shape<Scalar: BinaryFloatingPoint>(at point: Point<2, Scalar>) -> Galerkin.Shape<Scalar> {
        Galerkin.Shape(
            values: [1 - point.x - point.y, point.x, point.y],
            xi: [-1, 1, 0],
            eta: [-1, 0, 1]
        )
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint, Degree: BinaryInteger>(
        degree: Degree,
        _: Scalar.Type = Scalar.self
    ) -> Galerkin.Quadrature<2, Scalar> {
        let degree = Int(degree)
        precondition(degree >= 0, "a degree is not negative")
        let along = Galerkin.Quadrature<1, Scalar>.gauss(count: Cardinal(UInt(degree / 2 + 1)))
        let across = Galerkin.Quadrature<1, Scalar>.gauss(count: Cardinal(UInt((degree + 1) / 2 + 1)))
        var points: [Point<2, Scalar>] = []
        var weights: [Scalar] = []
        points.reserveCapacity(along.nodes.count * across.nodes.count)
        weights.reserveCapacity(along.nodes.count * across.nodes.count)
        for (v, weight) in zip(across.nodes, across.weights) {
            let t = (1 + v) / 2
            for (u, other) in zip(along.nodes, along.weights) {
                let s = (1 + u) / 2
                points.append(Point(x: s * (1 - t), y: t))
                weights.append(weight * other * (1 - t) / 4)
            }
        }
        return Galerkin.Quadrature(points: points, weights: weights, degree: degree)
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint, Degree: BinaryInteger>(
        degree: Degree,
        around point: Point<2, Scalar>
    ) -> Galerkin.Quadrature<2, Scalar> {
        let degree = Int(degree)
        precondition(
            point.x >= 0 && point.y >= 0 && point.x + point.y <= 1,
            "the singular point lies in the triangle"
        )
        let rule = quadrature(degree: degree, Scalar.self)
        let corners = corners(Scalar.self)
        var points: [Point<2, Scalar>] = []
        var weights: [Scalar] = []
        points.reserveCapacity(3 * rule.points.count)
        weights.reserveCapacity(3 * rule.points.count)
        for edge in (0..<3) {
            let a = corners[edge]
            let b = corners[(edge + 1) % 3]
            let ratio = (b.x - a.x) * (point.y - a.y) - (b.y - a.y) * (point.x - a.x)
            guard ratio > 0 else { continue }
            for (reference, weight) in zip(rule.points, rule.weights) {
                let s = reference.x
                let t = reference.y
                let r = 1 - s - t
                points.append(Point(x: r * a.x + s * b.x + t * point.x, y: r * a.y + s * b.y + t * point.y))
                weights.append(weight * ratio)
            }
        }
        return Galerkin.Quadrature(points: points, weights: weights, degree: degree)
    }
}
