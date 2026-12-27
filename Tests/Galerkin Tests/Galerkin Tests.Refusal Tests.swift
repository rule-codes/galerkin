import Galerkin
import Testing

extension `Galerkin Tests` {
    @Suite struct Refusal {}
}

extension `Galerkin Tests`.Refusal {
    static let unknowns = Galerkin.Unknowns<2>(vertices: 3)

    @Test(arguments: [-1, 3, Int.min, Int.max])
    func `An element at a vertex that is not there is refused and adds nothing`(vertex: Int) throws {
        var assembly = Galerkin.Assembly<2, Double>(Self.unknowns)
        let empty = assembly
        #expect(throws: Galerkin.Error.vertex(vertex)) {
            try assembly.add([Double](repeating: 1, count: 16), at: [0, vertex])
        }
        #expect(assembly == empty)
        try assembly.add([Double](repeating: 1, count: 16), at: [0, 2])
        #expect(assembly != empty)
    }

    @Test(arguments: [0, 4, 15, 17])
    func `A matrix without one row and column per component of each corner is refused`(count: Int) {
        var assembly = Galerkin.Assembly<2, Double>(Self.unknowns)
        let empty = assembly
        #expect(throws: Galerkin.Error.matrix) {
            try assembly.add([Double](repeating: 1, count: count), at: [0, 1])
        }
        #expect(assembly == empty)
    }

    @Test(arguments: [(1, 1), (0, 2), (2, 0), (0, UInt.max), (UInt.max, 0)] as [(UInt, UInt)])
    func `A rotation is between two different components of a vertex`(first: UInt, second: UInt) {
        #expect(throws: Galerkin.Error.components) {
            try Galerkin.Rotation<2, Double>(Ordinal(first), Ordinal(second), along: (x: 1, y: 0))
        }
    }

    @Test(arguments: [(0, 0), (.nan, 1), (1, .infinity), (-.infinity, 0)] as [(Double, Double)])
    func `A rotation is along a direction with a length`(x: Double, y: Double) {
        #expect(throws: Galerkin.Error.direction) { try Galerkin.Rotation<2, Double>(0, 1, along: (x: x, y: y)) }
    }

    @Test
    func `A rotation holds its components and the cosine and sine of its direction`() throws {
        let rotation = try Galerkin.Rotation<2, Double>(1, 0, along: (x: 3, y: -4))
        #expect(rotation.first == 1 && rotation.second == 0)
        #expect(rotation.cosine == 0.6 && rotation.sine == -0.8)
    }

    @Test
    func `There is no unknown at a vertex or a component that is not there`() {
        #expect(Self.unknowns[2, 1] == 5)
        #expect(Self.unknowns[3, 0] == nil)
        #expect(Self.unknowns[0, 2] == nil)
        #expect(Self.unknowns[Ordinal(UInt.max), 0] == nil)
        #expect(Self.unknowns[0, Ordinal(UInt.max)] == nil)
    }

    @Test
    func `Without vertices or without components there are no unknowns`() {
        #expect(Galerkin.Unknowns<2>(vertices: 0).count == 0)
        #expect(Galerkin.Unknowns<2>(vertices: 0).vertices == 0)
        #expect(Galerkin.Unknowns<0>(vertices: 4).count == 0)
        #expect(Galerkin.Unknowns<0>(vertices: 4).vertices == 4)
        #expect(Galerkin.Assembly<2, Double>(Galerkin.Unknowns(vertices: 0)).matrix.order == 0)
    }
}
