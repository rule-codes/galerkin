import Galerkin
import Testing

@Suite struct `Galerkin Tests` {}

extension `Galerkin Tests` {
    struct Stream {
        var state: UInt64

        mutating func next() -> Double {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Double(state >> 11) / Double(1 << 52) - 1
        }
    }

    static func factorial(_ n: Int) -> Double { n < 2 ? 1 : Double(n) * factorial(n - 1) }

    static func square(_ a: Int, _ b: Int) -> Double {
        func line(_ p: Int) -> Double { p % 2 == 1 ? 0 : 2 / Double(p + 1) }
        return line(a) * line(b)
    }

    static func triangle(_ a: Int, _ b: Int) -> Double {
        factorial(a) * factorial(b) / factorial(a + b + 2)
    }

    static func power(_ x: Double, _ p: Int) -> Double {
        var result = 1.0
        for _ in 0..<p { result *= x }
        return result
    }
}

extension InlineArray {
    var array: [Element] { indices.map { self[$0] } }
}

extension Vector where Scalar == Double {
    var sum: Double { components.array.reduce(0, +) }
}

extension `Galerkin Tests` {
    @Suite struct Quadrature {}
}

extension `Galerkin Tests`.Quadrature {
    @Test(arguments: 0...11)
    func `The square's rule integrates every polynomial of its degree exactly`(degree: Int) {
        let rule = Galerkin.Reference.Quadrilateral.quadrature(degree: Cardinal(UInt(degree)), Double.self)
        #expect(rule.degree == Cardinal(UInt(degree)))
        for a in (0...degree) {
            for b in (0...(degree - a)) {
                let found = rule.integral { `Galerkin Tests`.power($0.x, a) * `Galerkin Tests`.power($0.y, b) }
                let exact = `Galerkin Tests`.square(a, b)
                #expect(abs(found - exact) < 1e-13, "ξ^\(a) η^\(b): \(found), exact \(exact)")
            }
        }
    }

    @Test(arguments: 0...11)
    func `The triangle's rule integrates every polynomial of its degree exactly`(degree: Int) {
        let rule = Galerkin.Reference.Triangle.quadrature(degree: Cardinal(UInt(degree)), Double.self)
        #expect(rule.degree == Cardinal(UInt(degree)))
        for a in (0...degree) {
            for b in (0...(degree - a)) {
                let found = rule.integral { `Galerkin Tests`.power($0.x, a) * `Galerkin Tests`.power($0.y, b) }
                let exact = `Galerkin Tests`.triangle(a, b)
                #expect(abs(found - exact) < 1e-14, "ξ^\(a) η^\(b): \(found), exact \(exact)")
            }
        }
    }

    @Test(arguments: 0...11)
    func `The triangle's points lie inside it and its weights are positive`(degree: Int) {
        let rule = Galerkin.Reference.Triangle.quadrature(degree: Cardinal(UInt(degree)), Double.self)
        for sample in rule.samples {
            let point = sample.point
            #expect(point.x > 0 && point.y > 0 && point.x + point.y < 1)
            #expect(sample.weight > 0)
        }
    }

    @Test
    func `The square's rule is no better than its degree when that is odd`() {
        for count in (1...6) {
            let rule = Galerkin.Reference.Quadrilateral.quadrature(degree: Cardinal(UInt(2 * count - 1)), Double.self)
            let found = rule.integral { `Galerkin Tests`.power($0.x, 2 * count) }
            #expect(abs(found - `Galerkin Tests`.square(2 * count, 0)) > 1e-6)
        }
    }

    @Test(arguments: 0...9)
    func `Each rule has the fewest points its lines need`(degree: Int) {
        let asked = Cardinal(UInt(degree))
        let (even, odd, next) = (degree / 2 + 1, (degree + 1) / 2 + 1, degree / 2 + 2)
        #expect(Galerkin.Quadrature<1, Double>.gauss(degree: asked).samples.count == even)
        #expect(Galerkin.Quadrature<1, Double>.gauss(degree: asked).degree == asked)
        #expect(Galerkin.Reference.Quadrilateral.quadrature(degree: asked, Double.self).samples.count == even * even)
        #expect(Galerkin.Reference.Hexahedron.quadrature(degree: asked, Double.self).samples.count == even * even * even)
        #expect(Galerkin.Reference.Triangle.quadrature(degree: asked, Double.self).samples.count == even * odd)
        #expect(Galerkin.Reference.Tetrahedron.quadrature(degree: asked, Double.self).samples.count == even * odd * next)
    }

    @Test
    func `Gauss nodes and weights match the closed forms`() {
        let two = Galerkin.Quadrature<1, Double>.gauss(degree: 3).samples
        #expect(two.count == 2 && abs(two[1].point.x - 1 / 3.0.squareRoot()) < 1e-15 && two[0].point.x == -two[1].point.x)
        #expect(two.allSatisfy { abs($0.weight - 1) < 1e-15 })
        let three = Galerkin.Quadrature<1, Double>.gauss(degree: 5).samples
        #expect(three.count == 3 && three[1].point.x == 0)
        #expect(abs(three[2].point.x - 0.6.squareRoot()) < 1e-15)
        #expect(abs(three[1].weight - 8 / 9.0) < 1e-15 && abs(three[2].weight - 5 / 9.0) < 1e-15)
        let float = Galerkin.Quadrature<1, Float>.gauss(degree: 4).samples
        #expect(abs(float[2].point.x - Float(0.6).squareRoot()) < 1e-6)
    }
}

extension `Galerkin Tests` {
    @Suite struct Shape {}
}

extension `Galerkin Tests`.Shape {
    static func points(_ count: Int, inTriangle: Bool) -> [Point<2, Double>] {
        var stream = `Galerkin Tests`.Stream(state: 7)
        return (0..<count).map { _ in
            var x = stream.next()
            var y = stream.next()
            if inTriangle {
                x = (x + 1) / 2
                y = (y + 1) / 2
                if x + y > 1 { (x, y) = (1 - x, 1 - y) }
            }
            return Point(x: x, y: y)
        }
    }

    @Test
    func `The square's shape functions are a partition of unity`() {
        for point in Self.points(64, inTriangle: false) {
            let shape = Galerkin.Reference.Quadrilateral.shape(at: point)
            #expect(abs(shape.values.sum - 1) < 1e-15)
            #expect(abs(shape.xi.sum) < 1e-15)
            #expect(abs(shape.eta.sum) < 1e-15)
        }
    }

    @Test
    func `The triangle's shape functions are a partition of unity`() {
        for point in Self.points(64, inTriangle: true) {
            let shape = Galerkin.Reference.Triangle.shape(at: point)
            #expect(abs(shape.values.sum - 1) < 1e-15)
            #expect(shape.xi.sum == 0)
            #expect(shape.eta.sum == 0)
        }
    }

    @Test
    func `Each shape function is one at its own corner and zero at the others`() {
        let square = Galerkin.Reference.Quadrilateral.corners(Double.self).array
        for (index, corner) in square.enumerated() {
            let values = Galerkin.Reference.Quadrilateral.shape(at: corner).values.components.array
            #expect(values == values.indices.map { $0 == index ? 1 : 0 })
        }
        let triangle = Galerkin.Reference.Triangle.corners(Double.self).array
        for (index, corner) in triangle.enumerated() {
            let values = Galerkin.Reference.Triangle.shape(at: corner).values.components.array
            #expect(values == values.indices.map { $0 == index ? 1 : 0 })
        }
    }

    @Test
    func `The corners of the reference cells stand in the order of their shape functions`() {
        #expect(
            Galerkin.Reference.Quadrilateral.corners(Double.self).array
                == [Point(x: -1, y: -1), Point(x: 1, y: -1), Point(x: 1, y: 1), Point(x: -1, y: 1)]
        )
        #expect(
            Galerkin.Reference.Triangle.corners(Double.self).array == [Point(x: 0, y: 0), Point(x: 1, y: 0), Point(x: 0, y: 1)]
        )
        #expect(
            Galerkin.Reference.Tetrahedron.corners(Double.self).array
                == [Point(x: 0, y: 0, z: 0), Point(x: 1, y: 0, z: 0), Point(x: 0, y: 1, z: 0), Point(x: 0, y: 0, z: 1)]
        )
        #expect(
            Galerkin.Reference.Hexahedron.corners(Double.self).array
                == [
                    Point(x: -1, y: -1, z: -1), Point(x: 1, y: -1, z: -1), Point(x: 1, y: 1, z: -1),
                    Point(x: -1, y: 1, z: -1), Point(x: -1, y: -1, z: 1), Point(x: 1, y: -1, z: 1),
                    Point(x: 1, y: 1, z: 1), Point(x: -1, y: 1, z: 1),
                ]
        )
    }

    @Test
    func `Shape functions reproduce a linear field and its gradient on a distorted element`() {
        let corners: [4 of Point<2, Double>] = [
            Point(x: 0, y: 0), Point(x: 2, y: 0.3), Point(x: 1.7, y: 1.6), Point(x: -0.2, y: 1.1),
        ]
        let field = { (p: Point<2, Double>) in 3 + 2 * p.x - 5 * p.y }
        let values = Vector(corners).map(field)
        for point in Self.points(16, inTriangle: false) {
            let shape = Galerkin.Reference.Quadrilateral.shape(at: point)
            let jacobian = Galerkin.Jacobian(shape, corners: corners)
            #expect(jacobian.determinant > 0)
            let mapped = Point<2, Double>(
                x: shape.interpolated(Vector(corners).map(\.x)),
                y: shape.interpolated(Vector(corners).map(\.y))
            )
            #expect(abs(shape.interpolated(values) - field(mapped)) < 1e-13)
            let gradients = jacobian.gradients(shape)
            for index in (0..<4) {
                let slope = jacobian.cartesian(xi: shape.xi.components[index], eta: shape.eta.components[index])
                #expect(abs(slope.x - gradients.x.components[index]) < 1e-15)
                #expect(abs(slope.y - gradients.y.components[index]) < 1e-15)
            }
            let gx = gradients.x.dot(values)
            let gy = gradients.y.dot(values)
            #expect(abs(gx - 2) < 1e-12 && abs(gy + 5) < 1e-12)
        }
    }

    @Test
    func `The determinant integrated over the reference cell is the element's area`() {
        let quad: [4 of Point<2, Double>] = [Point(x: 0, y: 0), Point(x: 2, y: 0.3), Point(x: 1.7, y: 1.6), Point(x: -0.2, y: 1.1)]
        var shoelace = 0.0
        for i in (0..<4) { shoelace += quad[i].x * quad[(i + 1) % 4].y - quad[(i + 1) % 4].x * quad[i].y }
        let rule = Galerkin.Reference.Quadrilateral.quadrature(degree: 2, Double.self)
        let area = rule.integral {
            Galerkin.Jacobian(Galerkin.Reference.Quadrilateral.shape(at: $0), corners: quad).determinant
        }
        #expect(abs(area - shoelace / 2) < 1e-14)
        let triangle: [3 of Point<2, Double>] = [Point(x: 1, y: 1), Point(x: 4, y: 2), Point(x: 2, y: 5)]
        let found = Galerkin.Reference.Triangle.quadrature(degree: 0, Double.self).integral {
            Galerkin.Jacobian(Galerkin.Reference.Triangle.shape(at: $0), corners: triangle).determinant
        }
        #expect(abs(found - 5.5) < 1e-14)
    }
}

extension `Galerkin Tests` {
    @Suite struct Assembly {}
}

extension `Galerkin Tests`.Assembly {
    @Test
    func `Unknowns are numbered vertex by vertex, skipping the held ones`() {
        let unknowns = Galerkin.Unknowns<2>(vertices: Cardinal(3), held: [0: [1], 2: [0, 1]])
        #expect(unknowns.count == 3)
        #expect(unknowns.vertices == 3)
        func number(_ vertex: UInt, _ component: UInt) -> Ordinal? { unknowns[Ordinal(vertex), Ordinal(component)] }
        #expect(number(0, 0) == Ordinal(0) && number(0, 1) == nil)
        #expect(number(1, 0) == Ordinal(1) && number(1, 1) == Ordinal(2))
        #expect(number(2, 0) == nil && number(2, 1) == nil)
    }

    static func symmetric(_ order: Int, _ stream: inout `Galerkin Tests`.Stream) -> [Double] {
        var matrix = [Double](repeating: 0, count: order * order)
        for a in (0..<order) {
            for b in (a..<order) {
                let value = stream.next()
                matrix[order * a + b] = value
                matrix[order * b + a] = value
            }
        }
        return matrix
    }

    @Test
    func `Assembly equals the dense sum of the turned element matrices over the free unknowns`() throws {
        let columns = 3
        let components = 3
        var elements: [[Int]] = []
        for row in (0..<2) {
            for column in (0..<columns) {
                let first = row * (columns + 1) + column
                elements.append([first, first + 1, first + columns + 2, first + columns + 1])
            }
        }
        let vertices = 3 * (columns + 1)
        let held: [Int: Set<Int>] = [0: [0, 1, 2], 1: [0], 5: [0, 2], 11: [1]]
        let rotations: [Int: Galerkin.Rotation<3, Double>] = [
            1: try Galerkin.Rotation(Ordinal(1), Ordinal(2), along: (x: 3, y: 4)),
            6: try Galerkin.Rotation(Ordinal(0), Ordinal(2), along: (x: -1, y: 2)),
            11: try Galerkin.Rotation(Ordinal(1), Ordinal(2), along: (x: 0.6, y: -0.8)),
        ]
        let unknowns = Galerkin.Unknowns<3>(vertices: Cardinal(UInt(vertices)), held: held)
        var assembly = Galerkin.Assembly(unknowns, rotations: rotations)
        var stream = `Galerkin Tests`.Stream(state: 42)
        let matrices = elements.map { _ in Self.symmetric(4 * components, &stream) }
        for (corners, matrix) in zip(elements, matrices) { try assembly.add(matrix, at: corners) }
        let sparse = assembly.matrix

        let full = vertices * components
        var dense = [Double](repeating: 0, count: full * full)
        for (corners, matrix) in zip(elements, matrices) {
            for (i, p) in corners.enumerated() {
                for (j, q) in corners.enumerated() {
                    for a in (0..<components) {
                        for b in (0..<components) {
                            dense[full * (components * p + a) + components * q + b] +=
                                matrix[4 * components * (components * i + a) + components * j + b]
                        }
                    }
                }
            }
        }
        var turn = [Double](repeating: 0, count: full * full)
        for index in (0..<full) { turn[full * index + index] = 1 }
        for (vertex, rotation) in rotations {
            let p = components * vertex + rotation.first
            let q = components * vertex + rotation.second
            turn[full * p + p] = rotation.cosine
            turn[full * p + q] = -rotation.sine
            turn[full * q + p] = rotation.sine
            turn[full * q + q] = rotation.cosine
        }
        var turned = [Double](repeating: 0, count: full * full)
        for r in (0..<full) {
            for c in (0..<full) {
                var sum = 0.0
                for k in (0..<full) {
                    for l in (0..<full) {
                        guard turn[full * k + r] != 0 && turn[full * l + c] != 0 else { continue }
                        sum += turn[full * k + r] * dense[full * k + l] * turn[full * l + c]
                    }
                }
                turned[full * r + c] = sum
            }
        }
        var free: [Int] = []
        for vertex in (0..<vertices) {
            for component in (0..<components) {
                guard !(held[vertex]?.contains(component) ?? false) else { continue }
                free.append(components * vertex + component)
            }
        }
        #expect(sparse.order == free.count)
        #expect(Cardinal(UInt(sparse.order)) == unknowns.count)
        for (r, row) in free.enumerated() {
            for (c, column) in free.enumerated() {
                let found = try #require(sparse[Ordinal(UInt(r)), Ordinal(UInt(c))])
                #expect(abs(found - turned[full * row + column]) < 1e-13, "\(r), \(c)")
            }
        }
    }

    @Test
    func `Turning a component by the identity frame changes nothing`() throws {
        var stream = `Galerkin Tests`.Stream(state: 3)
        let matrix = Self.symmetric(6, &stream)
        let unknowns = Galerkin.Unknowns<3>(vertices: 2)
        let rotation = try Galerkin.Rotation<3, Double>(0, 1, along: (x: 2, y: 0))
        var straight = Galerkin.Assembly<3, Double>(unknowns)
        var turned = Galerkin.Assembly(unknowns, rotations: [1: rotation])
        try straight.add(matrix, at: [0, 1])
        try turned.add(matrix, at: [0, 1])
        #expect(turned.matrix == straight.matrix)
    }
}
