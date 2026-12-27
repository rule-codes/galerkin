extension Galerkin.Reference {
    public enum Triangle {}
}

extension Galerkin.Reference.Triangle {
    @inlinable
    public static func corners<Scalar: BinaryFloatingPoint>(_: Scalar.Type = Scalar.self) -> [3 of Point<2, Scalar>] {
        [Point(x: 0, y: 0), Point(x: 1, y: 0), Point(x: 0, y: 1)]
    }

    @inlinable
    public static func shape<Scalar: BinaryFloatingPoint>(at point: Point<2, Scalar>) -> Galerkin.Shape<2, 3, Scalar> {
        Galerkin.Shape(
            values: Vector([1 - point.x - point.y, point.x, point.y]),
            slopes: Vector(x: Vector([-1, 1, 0]), y: Vector([-1, 0, 1]))
        )
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint>(
        degree: Cardinal,
        _: Scalar.Type = Scalar.self
    ) -> Galerkin.Quadrature<2, Scalar> {
        let count = UInt(degree) / 2 + 1
        let along = Galerkin.Quadrature<1, Scalar>.unit(count: count)
        let across = Galerkin.Quadrature<1, Scalar>.unit(count: count + UInt(degree) % 2)
        var samples: [Galerkin.Quadrature<2, Scalar>.Sample] = []
        samples.reserveCapacity(along.count &* across.count)
        for outer in across {
            let t = outer.point.x
            let left = 1 - t
            for inner in along {
                samples.append(
                    Galerkin.Quadrature.Sample(
                        point: Point(x: inner.point.x * left, y: t),
                        weight: outer.weight * inner.weight * left
                    )
                )
            }
        }
        return Galerkin.Quadrature(samples: samples, degree: degree)
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint>(
        degree: Cardinal,
        around point: Point<2, Scalar>
    ) -> Galerkin.Quadrature<2, Scalar> {
        let rule = quadrature(degree: degree, Scalar.self).samples
        let corners = corners(Scalar.self)
        var samples: [Galerkin.Quadrature<2, Scalar>.Sample] = []
        samples.reserveCapacity(3 &* rule.count)
        for (a, b) in [(corners[0], corners[1]), (corners[1], corners[2]), (corners[2], corners[0])] {
            let ratio = (b.x - a.x) * (point.y - a.y) - (b.y - a.y) * (point.x - a.x)
            guard ratio != 0 else { continue }
            for sample in rule {
                let s = sample.point.x
                let t = sample.point.y
                let r = 1 - s - t
                samples.append(
                    Galerkin.Quadrature.Sample(
                        point: Point(x: r * a.x + s * b.x + t * point.x, y: r * a.y + s * b.y + t * point.y),
                        weight: sample.weight * ratio
                    )
                )
            }
        }
        return Galerkin.Quadrature(samples: samples, degree: degree)
    }
}
