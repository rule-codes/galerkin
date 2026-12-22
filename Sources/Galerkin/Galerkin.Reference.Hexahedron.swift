extension Galerkin.Reference {
    @frozen public enum Hexahedron {}
}

extension Galerkin.Reference.Hexahedron {
    @inlinable
    public static func corners<Scalar: BinaryFloatingPoint>(_: Scalar.Type = Scalar.self) -> [Point<3, Scalar>] {
        let values = cornerValues(Scalar.self)
        return values.indices.map { values[$0] }
    }

    @inlinable
    static func cornerValues<Scalar: BinaryFloatingPoint>(_: Scalar.Type) -> [8 of Point<3, Scalar>] {
        [
            Point(x: -1, y: -1, z: -1), Point(x: 1, y: -1, z: -1), Point(x: 1, y: 1, z: -1), Point(x: -1, y: 1, z: -1),
            Point(x: -1, y: -1, z: 1), Point(x: 1, y: -1, z: 1), Point(x: 1, y: 1, z: 1), Point(x: -1, y: 1, z: 1),
        ]
    }

    @inlinable
    public static func shape<Scalar: BinaryFloatingPoint>(at point: Point<3, Scalar>) -> Galerkin.Shape<Scalar> {
        let xi = point.x
        let eta = point.y
        let zeta = point.z
        var values: [Scalar] = []
        var alongXi: [Scalar] = []
        var alongEta: [Scalar] = []
        var alongZeta: [Scalar] = []
        values.reserveCapacity(8)
        alongXi.reserveCapacity(8)
        alongEta.reserveCapacity(8)
        alongZeta.reserveCapacity(8)
        let corners = cornerValues(Scalar.self)
        for index in corners.indices {
            let corner = corners[index]
            let a = 1 + corner.x * xi
            let b = 1 + corner.y * eta
            let c = 1 + corner.z * zeta
            values.append(a * b * c / 8)
            alongXi.append(corner.x * b * c / 8)
            alongEta.append(corner.y * a * c / 8)
            alongZeta.append(corner.z * a * b / 8)
        }
        return Galerkin.Shape(values: values, xi: alongXi, eta: alongEta, zeta: alongZeta)
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint, Degree: BinaryInteger>(
        degree: Degree,
        _: Scalar.Type = Scalar.self
    ) -> Galerkin.Quadrature<3, Scalar> {
        let degree = Int(degree)
        precondition(degree >= 0, "a degree is not negative")
        let line = Galerkin.Quadrature<1, Scalar>.gauss(count: Cardinal(UInt(degree / 2 + 1)))
        var points: [Point<3, Scalar>] = []
        var weights: [Scalar] = []
        points.reserveCapacity(line.nodes.count * line.nodes.count * line.nodes.count)
        weights.reserveCapacity(line.nodes.count * line.nodes.count * line.nodes.count)
        for (zeta, outer) in zip(line.nodes, line.weights) {
            for (eta, middle) in zip(line.nodes, line.weights) {
                for (xi, inner) in zip(line.nodes, line.weights) {
                    points.append(Point(x: xi, y: eta, z: zeta))
                    weights.append(outer * middle * inner)
                }
            }
        }
        return Galerkin.Quadrature(points: points, weights: weights, degree: degree)
    }
}
