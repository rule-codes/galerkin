#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Galerkin
    import Testing

    extension Allocations {
        @Test
        func `Galerkin quadrature counted by hand`() {
            Self.record("Galerkin.Reference.Quadrilateral.quadrature(degree:_:)", expected: 4) {
                Benchmark.consume(Galerkin.Reference.Quadrilateral.quadrature(degree: 3, Swift.Double.self))
            }
            Self.record("Galerkin.Reference.Hexahedron.quadrature(degree:_:)", expected: 4) {
                Benchmark.consume(Galerkin.Reference.Hexahedron.quadrature(degree: 3, Swift.Double.self))
            }
            Self.record("Galerkin.Reference.Triangle.quadrature(degree:_:)", expected: 6) {
                Benchmark.consume(Galerkin.Reference.Triangle.quadrature(degree: 3, Swift.Double.self))
            }
            Self.record("Galerkin.Reference.Tetrahedron.quadrature(degree:_:)", expected: 8) {
                Benchmark.consume(Galerkin.Reference.Tetrahedron.quadrature(degree: 3, Swift.Double.self))
            }
        }

        @Test
        func `Galerkin assembly counted by hand`() {
            let unknowns = Galerkin.Unknowns(vertices: 2, components: 1)
            var assembly = Galerkin.Assembly<Swift.Double>(unknowns)
            assembly.add([2, -1, -1, 2], at: [0, 1])
            Self.record("Galerkin.Unknowns.init(vertices:components:held:)", expected: 1) {
                Benchmark.consume(Galerkin.Unknowns(vertices: 2, components: 1))
            }
            Self.record("Galerkin.Assembly.matrix", expected: 11) { Benchmark.consume(assembly.matrix) }
        }
        @Test
        func `Galerkin shapes counted by hand`() {
            let flat = Point<2, Swift.Double>(x: 0.25, y: 0.25)
            let solid = Point<3, Swift.Double>(x: 0.25, y: 0.25, z: 0.25)
            Self.record("Galerkin.Reference.Quadrilateral.shape(at:)", expected: 3) {
                Benchmark.consume(Galerkin.Reference.Quadrilateral.shape(at: flat))
            }
            Self.record("Galerkin.Reference.Hexahedron.shape(at:)", expected: 4) {
                Benchmark.consume(Galerkin.Reference.Hexahedron.shape(at: solid))
            }
            Self.record("Galerkin.Reference.Triangle.shape(at:)", expected: 1) {
                Benchmark.consume(Galerkin.Reference.Triangle.shape(at: flat))
            }
            Self.record("Galerkin.Reference.Tetrahedron.shape(at:)", expected: 1) {
                Benchmark.consume(Galerkin.Reference.Tetrahedron.shape(at: solid))
            }
        }

        @Test
        func `Galerkin unknowns, rotations and assembly counted by hand`() {
            let unknowns = Galerkin.Unknowns(vertices: 2, components: 2)
            let rotation = Galerkin.Rotation<Swift.Double>(0, 1, along: (x: 3, y: 4))
            let local = [Swift.Double](repeating: 1, count: 16)
            let corners = [0, 1]
            var turned = local
            Self.record("Galerkin.Unknowns.subscript(_:_:)", expected: 0) {
                Benchmark.consume(unknowns[1, 1])
            }
            Self.record("Galerkin.Rotation.init(_:_:along:)", expected: 0) {
                Benchmark.consume(Galerkin.Rotation<Swift.Double>(0, 1, along: (x: 3, y: 4)))
            }
            Self.record("Galerkin.Rotation.turn(_:order:offset:)", expected: 0) {
                rotation.turn(&turned, order: 4, offset: 2)
                Benchmark.consume(turned)
            }
            Self.record("Galerkin.Assembly.add(_:at:)", expected: 6) {
                var assembly = Galerkin.Assembly<Swift.Double>(unknowns)
                assembly.add(local, at: corners)
                Benchmark.consume(assembly)
            }
        }

        @Test
        func `Galerkin Jacobians counted by hand`() {
            let shape: Galerkin.Shape<Swift.Double> = Galerkin.Reference.Hexahedron.shape(
                at: Point<3, Swift.Double>(x: 0, y: 0, z: 0)
            )
            let corners = Galerkin.Reference.Hexahedron.corners(Swift.Double.self)
            let jacobian = Galerkin.Jacobian<Swift.Double>.Solid(shape, corners: corners)
            let first = jacobian.xi
            let second = jacobian.eta
            let third = jacobian.zeta
            let flat = Vector<2, Swift.Double>(x: 1, y: 0)
            let across = Vector<2, Swift.Double>(x: 0, y: 1)
            Self.record("Galerkin.Jacobian.init(xi:eta:)", expected: 0) {
                Benchmark.consume(Galerkin.Jacobian<Swift.Double>(xi: flat, eta: across))
            }
            Self.record("Galerkin.Jacobian.Surface.init(xi:eta:)", expected: 0) {
                Benchmark.consume(Galerkin.Jacobian<Swift.Double>.Surface(xi: first, eta: second))
            }
            Self.record("Galerkin.Jacobian.Solid.init(xi:eta:zeta:)", expected: 0) {
                Benchmark.consume(Galerkin.Jacobian<Swift.Double>.Solid(xi: first, eta: second, zeta: third))
            }
            Self.record("Galerkin.Jacobian.Solid.init(_:corners:)", expected: 0) {
                Benchmark.consume(Galerkin.Jacobian<Swift.Double>.Solid(shape, corners: corners))
            }
            Self.record("Galerkin.Jacobian.Solid.determinant", expected: 0) {
                Benchmark.consume(jacobian.determinant)
            }
            Self.record("Galerkin.Jacobian.Solid.cartesian(xi:eta:zeta:)", expected: 0) {
                Benchmark.consume(jacobian.cartesian(xi: 1, eta: 0, zeta: 0))
            }
            Self.record("Galerkin.Jacobian.Solid.gradients(_:)", expected: 3) {
                Benchmark.consume(jacobian.gradients(shape))
            }
        }

        @Test
        func `Galerkin quadrature rules counted by hand`() {
            let points = Galerkin.Reference.Triangle.corners(Swift.Double.self)
            let weights: [Swift.Double] = [1, 1, 1]
            let rule = Galerkin.Quadrature(points: points, weights: weights, degree: 1)
            let inside = Point<2, Swift.Double>(x: 0.25, y: 0.25)
            Self.record("Galerkin.Quadrature.init(points:weights:degree:)", expected: 0) {
                Benchmark.consume(Galerkin.Quadrature(points: points, weights: weights, degree: 1))
            }
            Self.record("Galerkin.Quadrature.gauss(count:)", expected: 2) {
                Benchmark.consume(Galerkin.Quadrature<1, Swift.Double>.gauss(count: 2))
            }
            Self.record("Galerkin.Quadrature.integral(_:)", expected: 0) {
                Benchmark.consume(rule.integral { $0.x })
            }
            Self.record("Galerkin.Reference.Triangle.quadrature(degree:around:)", expected: 9) {
                Benchmark.consume(Galerkin.Reference.Triangle.quadrature(degree: 3, around: inside))
            }
        }
    }
#endif
