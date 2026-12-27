extension Galerkin.Reference {
    public enum Tetrahedron {}
}

extension Galerkin.Reference.Tetrahedron {
    @inlinable
    public static func corners<Scalar: BinaryFloatingPoint>(_: Scalar.Type = Scalar.self) -> [4 of Point<3, Scalar>] {
        [Point(x: 0, y: 0, z: 0), Point(x: 1, y: 0, z: 0), Point(x: 0, y: 1, z: 0), Point(x: 0, y: 0, z: 1)]
    }

    @inlinable
    public static func shape<Scalar: BinaryFloatingPoint>(at point: Point<3, Scalar>) -> Galerkin.Shape<3, 4, Scalar> {
        Galerkin.Shape(
            values: Vector([1 - point.x - point.y - point.z, point.x, point.y, point.z]),
            slopes: Vector(x: Vector([-1, 1, 0, 0]), y: Vector([-1, 0, 1, 0]), z: Vector([-1, 0, 0, 1]))
        )
    }

    @inlinable
    public static func quadrature<Scalar: BinaryFloatingPoint>(
        degree: Cardinal,
        _: Scalar.Type = Scalar.self
    ) -> Galerkin.Quadrature<3, Scalar> {
        let count = UInt(degree) / 2 + 1
        let first = Galerkin.Quadrature<1, Scalar>.unit(count: count)
        let second = Galerkin.Quadrature<1, Scalar>.unit(count: count + UInt(degree) % 2)
        let third = Galerkin.Quadrature<1, Scalar>.unit(count: count + 1)
        var samples: [Galerkin.Quadrature<3, Scalar>.Sample] = []
        samples.reserveCapacity(first.count &* second.count &* third.count)
        for outer in third {
            let c = outer.point.x
            let above = 1 - c
            for middle in second {
                let b = middle.point.x
                let beside = 1 - b
                for inner in first {
                    samples.append(
                        Galerkin.Quadrature.Sample(
                            point: Point(x: inner.point.x * beside * above, y: b * above, z: c),
                            weight: outer.weight * middle.weight * inner.weight * beside * above * above
                        )
                    )
                }
            }
        }
        return Galerkin.Quadrature(samples: samples, degree: degree)
    }
}
