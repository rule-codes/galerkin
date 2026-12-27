#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Galerkin
    import Testing

    extension Allocations {
        @Test
        func `Galerkin quadrature counted by hand`() {
            Self.record("Galerkin.Reference.Quadrilateral.quadrature(degree:_:)", expected: 3) {
                Benchmark.consume(Galerkin.Reference.Quadrilateral.quadrature(degree: 3, Swift.Double.self))
            }
            Self.record("Galerkin.Reference.Hexahedron.quadrature(degree:_:)", expected: 3) {
                Benchmark.consume(Galerkin.Reference.Hexahedron.quadrature(degree: 3, Swift.Double.self))
            }
            Self.record("Galerkin.Reference.Triangle.quadrature(degree:_:)", expected: 5) {
                Benchmark.consume(Galerkin.Reference.Triangle.quadrature(degree: 3, Swift.Double.self))
            }
            Self.record("Galerkin.Reference.Tetrahedron.quadrature(degree:_:)", expected: 7) {
                Benchmark.consume(Galerkin.Reference.Tetrahedron.quadrature(degree: 3, Swift.Double.self))
            }
        }

        @Test
        func `Galerkin assembly counted by hand`() throws {
            let unknowns = Galerkin.Unknowns<1>(vertices: 2)
            var assembly = Galerkin.Assembly<1, Swift.Double>(unknowns)
            try assembly.add([2, -1, -1, 2], at: [0, 1])
            Self.record("Galerkin.Unknowns.init(vertices:held:)", expected: 1) {
                Benchmark.consume(Galerkin.Unknowns<1>(vertices: 2))
            }
            Self.record("Galerkin.Assembly.matrix", expected: 9) { Benchmark.consume(assembly.matrix) }
        }
        @Test
        func `Galerkin shapes counted by hand`() {
            let flat = Point<2, Swift.Double>(x: 0.25, y: 0.25)
            let solid = Point<3, Swift.Double>(x: 0.25, y: 0.25, z: 0.25)
            Self.record("Galerkin.Reference.Quadrilateral.shape(at:)", expected: 0) {
                Benchmark.consume(Galerkin.Reference.Quadrilateral.shape(at: flat))
            }
            Self.record("Galerkin.Reference.Hexahedron.shape(at:)", expected: 0) {
                Benchmark.consume(Galerkin.Reference.Hexahedron.shape(at: solid))
            }
            Self.record("Galerkin.Reference.Triangle.shape(at:)", expected: 0) {
                Benchmark.consume(Galerkin.Reference.Triangle.shape(at: flat))
            }
            Self.record("Galerkin.Reference.Tetrahedron.shape(at:)", expected: 0) {
                Benchmark.consume(Galerkin.Reference.Tetrahedron.shape(at: solid))
            }
        }

        @Test
        func `Galerkin unknowns, rotations and assembly counted by hand`() throws {
            let unknowns = Galerkin.Unknowns<2>(vertices: 2)
            let local = [Swift.Double](repeating: 1, count: 16)
            let corners = [0, 1]
            Self.record("Galerkin.Unknowns.subscript(_:_:)", expected: 0) {
                Benchmark.consume(unknowns[1, 1])
            }
            Self.record("Galerkin.Rotation.init(_:_:along:)", expected: 0) {
                do { Benchmark.consume(try Galerkin.Rotation<2, Swift.Double>(0, 1, along: (x: 3, y: 4))) } catch {}
            }
            Self.record("Galerkin.Assembly.add(_:at:)", expected: 6) {
                var assembly = Galerkin.Assembly<2, Swift.Double>(unknowns)
                do { try assembly.add(local, at: corners) } catch {}
                Benchmark.consume(assembly)
            }
        }

        @Test
        func `Galerkin Jacobians counted by hand`() {
            let shape: Galerkin.Shape<3, 8, Swift.Double> = Galerkin.Reference.Hexahedron.shape(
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
            Self.record("Galerkin.Jacobian.Solid.gradients(_:)", expected: 0) {
                Benchmark.consume(jacobian.gradients(shape))
            }
        }

        @Test
        func `Galerkin quadrature rules counted by hand`() {
            let points = Galerkin.Reference.Triangle.corners(Swift.Double.self)
            let samples = [points[0], points[1], points[2]].map { Galerkin.Quadrature.Sample(point: $0, weight: 1) }
            let rule = Galerkin.Quadrature(samples: samples, degree: 1)
            let inside = Point<2, Swift.Double>(x: 0.25, y: 0.25)
            Self.record("Galerkin.Quadrature.init(samples:degree:)", expected: 0) {
                Benchmark.consume(Galerkin.Quadrature(samples: samples, degree: 1))
            }
            Self.record("Galerkin.Quadrature.gauss(degree:)", expected: 2) {
                Benchmark.consume(Galerkin.Quadrature<1, Swift.Double>.gauss(degree: 2))
            }
            Self.record("Galerkin.Quadrature.integral(_:)", expected: 0) {
                Benchmark.consume(rule.integral { $0.x })
            }
            Self.record("Galerkin.Reference.Triangle.quadrature(degree:around:)", expected: 6) {
                Benchmark.consume(Galerkin.Reference.Triangle.quadrature(degree: 3, around: inside))
            }
        }

        @Test
        func `Galerkin shapes read and mapped, counted by hand`() {
            let shape = Galerkin.Reference.Quadrilateral.shape(at: Point<2, Swift.Double>(x: 0.25, y: 0.25))
            let solid = Galerkin.Reference.Hexahedron.shape(at: Point<3, Swift.Double>(x: 0, y: 0, z: 0))
            let corners = Galerkin.Reference.Quadrilateral.corners(Swift.Double.self)
            let face: [4 of Point<3, Swift.Double>] = [
                Point(x: 0, y: 0, z: 0), Point(x: 1, y: 0, z: 0), Point(x: 1, y: 1, z: 1), Point(x: 0, y: 1, z: 0),
            ]
            let jacobian = Galerkin.Jacobian(shape, corners: corners)
            Self.record("Galerkin.Shape.init(values:slopes:)", expected: 0) {
                Benchmark.consume(Galerkin.Shape(values: shape.values, slopes: shape.slopes))
            }
            Self.record("Galerkin.Shape.interpolated(_:)", expected: 0) {
                Benchmark.consume(shape.interpolated(shape.values))
            }
            Self.record("Galerkin.Shape.xi where N == 2", expected: 0) { Benchmark.consume(shape.xi) }
            Self.record("Galerkin.Shape.eta where N == 2", expected: 0) { Benchmark.consume(shape.eta) }
            Self.record("Galerkin.Shape.xi where N == 3", expected: 0) { Benchmark.consume(solid.xi) }
            Self.record("Galerkin.Shape.eta where N == 3", expected: 0) { Benchmark.consume(solid.eta) }
            Self.record("Galerkin.Shape.zeta", expected: 0) { Benchmark.consume(solid.zeta) }
            Self.record("Galerkin.Jacobian.init(_:corners:)", expected: 0) {
                Benchmark.consume(Galerkin.Jacobian(shape, corners: corners))
            }
            Self.record("Galerkin.Jacobian.gradients(_:)", expected: 0) { Benchmark.consume(jacobian.gradients(shape)) }
            Self.record("Galerkin.Jacobian.Surface.init(_:corners:)", expected: 0) {
                Benchmark.consume(Galerkin.Jacobian.Surface(shape, corners: face))
            }
        }
    }
#endif
