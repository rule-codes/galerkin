extension Galerkin.Reference {
    @frozen public enum Quadrilateral {}
}

extension Galerkin.Reference.Quadrilateral {
    @inlinable
    public static func corners<Scalar: BinaryFloatingPoint>(_: Scalar.Type = Scalar.self) -> [Point<2, Scalar>] {
        let values = cornerValues(Scalar.self)
        return values.indices.map { values[$0] }
    }

    @inlinable
    static func cornerValues<Scalar: BinaryFloatingPoint>(_: Scalar.Type) -> [4 of Point<2, Scalar>] {
        [Point(x: -1, y: -1), Point(x: 1, y: -1), Point(x: 1, y: 1), Point(x: -1, y: 1)]
    }

    @inlinable
    public static func shape<Scalar: BinaryFloatingPoint>(at point: Point<2, Scalar>) -> Galerkin.Shape<Scalar> {
        let xi = point.x
        let eta = point.y
        var values: [Scalar] = []
        var alongXi: [Scalar] = []
        var alongEta: [Scalar] = []
        values.reserveCapacity(4)
        alongXi.reserveCapacity(4)
        alongEta.reserveCapacity(4)
        let corners = cornerValues(Scalar.self)
        for index in corners.indices {
            let corner = corners[index]
            let a = corner.x
            let b = corner.y
            values.append((1 + a * xi) * (1 + b * eta) / 4)
            alongXi.append(a * (1 + b * eta) / 4)
            alongEta.append(b * (1 + a * xi) / 4)
        }
        return Galerkin.Shape(values: values, xi: alongXi, eta: alongEta)
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint, Degree: BinaryInteger>(
        degree: Degree,
        _: Scalar.Type = Scalar.self
    ) -> Galerkin.Quadrature<2, Scalar> {
        let degree = Int(degree)
        precondition(degree >= 0, "a degree is not negative")
        let line = Galerkin.Quadrature<1, Scalar>.gauss(count: Cardinal(UInt(degree / 2 + 1)))
        var points: [Point<2, Scalar>] = []
        var weights: [Scalar] = []
        points.reserveCapacity(line.nodes.count * line.nodes.count)
        weights.reserveCapacity(line.nodes.count * line.nodes.count)
        for (eta, weight) in zip(line.nodes, line.weights) {
            for (xi, other) in zip(line.nodes, line.weights) {
                points.append(Point(x: xi, y: eta))
                weights.append(weight * other)
            }
        }
        return Galerkin.Quadrature(points: points, weights: weights, degree: degree)
    }
}
