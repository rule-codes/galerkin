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
    }
#endif
