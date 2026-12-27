extension Galerkin.Reference {
    public enum Quadrilateral {}
}

extension Galerkin.Reference.Quadrilateral {
    @inlinable
    public static func corners<Scalar: BinaryFloatingPoint>(_: Scalar.Type = Scalar.self) -> [4 of Point<2, Scalar>] {
        [Point(x: -1, y: -1), Point(x: 1, y: -1), Point(x: 1, y: 1), Point(x: -1, y: 1)]
    }

    @inlinable
    public static func shape<Scalar: BinaryFloatingPoint>(at point: Point<2, Scalar>) -> Galerkin.Shape<2, 4, Scalar> {
        let xi = point.x
        let eta = point.y
        let functions = Vector(corners(Scalar.self)).map { corner in
            let a = 1 + corner.x * xi
            let b = 1 + corner.y * eta
            return (value: a * b / 4, xi: corner.x * b / 4, eta: corner.y * a / 4)
        }
        return Galerkin.Shape(
            values: functions.map { $0.value },
            slopes: Vector(x: functions.map { $0.xi }, y: functions.map { $0.eta })
        )
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint>(
        degree: Cardinal,
        _: Scalar.Type = Scalar.self
    ) -> Galerkin.Quadrature<2, Scalar> {
        let line = Galerkin.Quadrature<1, Scalar>.gauss(degree: degree).samples
        var samples: [Galerkin.Quadrature<2, Scalar>.Sample] = []
        samples.reserveCapacity(line.count &* line.count)
        for eta in line {
            for xi in line {
                samples.append(
                    Galerkin.Quadrature.Sample(
                        point: Point(x: xi.point.x, y: eta.point.x),
                        weight: eta.weight * xi.weight
                    )
                )
            }
        }
        return Galerkin.Quadrature(samples: samples, degree: degree)
    }
}
