extension Galerkin.Reference {
    public enum Hexahedron {}
}

extension Galerkin.Reference.Hexahedron {
    @inlinable
    public static func corners<Scalar: BinaryFloatingPoint>(_: Scalar.Type = Scalar.self) -> [8 of Point<3, Scalar>] {
        [
            Point(x: -1, y: -1, z: -1), Point(x: 1, y: -1, z: -1), Point(x: 1, y: 1, z: -1), Point(x: -1, y: 1, z: -1),
            Point(x: -1, y: -1, z: 1), Point(x: 1, y: -1, z: 1), Point(x: 1, y: 1, z: 1), Point(x: -1, y: 1, z: 1),
        ]
    }

    @inlinable
    public static func shape<Scalar: BinaryFloatingPoint>(at point: Point<3, Scalar>) -> Galerkin.Shape<3, 8, Scalar> {
        let xi = point.x
        let eta = point.y
        let zeta = point.z
        let functions = Vector(corners(Scalar.self)).map { corner in
            let a = 1 + corner.x * xi
            let b = 1 + corner.y * eta
            let c = 1 + corner.z * zeta
            return (value: a * b * c / 8, xi: corner.x * b * c / 8, eta: corner.y * a * c / 8, zeta: corner.z * a * b / 8)
        }
        return Galerkin.Shape(
            values: functions.map { $0.value },
            slopes: Vector(x: functions.map { $0.xi }, y: functions.map { $0.eta }, z: functions.map { $0.zeta })
        )
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint>(
        degree: Cardinal,
        _: Scalar.Type = Scalar.self
    ) -> Galerkin.Quadrature<3, Scalar> {
        let line = Galerkin.Quadrature<1, Scalar>.gauss(degree: degree).samples
        var samples: [Galerkin.Quadrature<3, Scalar>.Sample] = []
        samples.reserveCapacity(line.count &* line.count &* line.count)
        for zeta in line {
            for eta in line {
                for xi in line {
                    samples.append(
                        Galerkin.Quadrature.Sample(
                            point: Point(x: xi.point.x, y: eta.point.x, z: zeta.point.x),
                            weight: zeta.weight * eta.weight * xi.weight
                        )
                    )
                }
            }
        }
        return Galerkin.Quadrature(samples: samples, degree: degree)
    }
}
