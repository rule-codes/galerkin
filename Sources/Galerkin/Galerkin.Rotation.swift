extension Galerkin {
    @frozen public struct Rotation<let Components: Int, Scalar: BinaryFloatingPoint> {
        public let first: Int
        public let second: Int
        public let cosine: Scalar
        public let sine: Scalar

        @inlinable
        public init(
            _ first: Ordinal,
            _ second: Ordinal,
            along direction: (x: Scalar, y: Scalar)
        ) throws(Galerkin.Error) {
            guard first != second, let first = Int(exactly: first), let second = Int(exactly: second),
                Swift.max(first, second) < Components
            else { throw .components }
            let length = (direction.x * direction.x + direction.y * direction.y).squareRoot()
            guard length > 0, length.isFinite else { throw .direction }
            self.first = first
            self.second = second
            self.cosine = direction.x / length
            self.sine = direction.y / length
        }
    }
}

extension Galerkin.Rotation {

    @inlinable
    func turn(_ matrix: inout [Scalar], order: Int, offset: Int) {
        let p = offset &+ first
        let q = offset &+ second
        for line in (0..<order) { turn(&matrix, order &* line &+ p, order &* line &+ q) }
        for line in (0..<order) { turn(&matrix, order &* p &+ line, order &* q &+ line) }
    }

    @inlinable
    func turn(_ matrix: inout [Scalar], _ p: Int, _ q: Int) {
        let a = matrix[p]
        let b = matrix[q]
        matrix[p] = a * cosine + b * sine
        matrix[q] = -a * sine + b * cosine
    }
}

extension Galerkin.Rotation: Equatable {}
extension Galerkin.Rotation: Hashable where Scalar: Hashable {}
extension Galerkin.Rotation: Sendable where Scalar: Sendable {}
