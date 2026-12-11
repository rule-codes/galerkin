extension Galerkin {
    @frozen public struct Rotation<Scalar: BinaryFloatingPoint> {
        public let first: Int
        public let second: Int
        public let cosine: Scalar
        public let sine: Scalar

        @inlinable
        public init(_ first: Ordinal, _ second: Ordinal, along direction: (x: Scalar, y: Scalar)) {
            precondition(first != second, "two different components")
            let first = Int(bitPattern: first)
            let second = Int(bitPattern: second)
            let length = (direction.x * direction.x + direction.y * direction.y).squareRoot()
            precondition(length > 0, "a direction is not zero")
            self.first = first
            self.second = second
            self.cosine = direction.x / length
            self.sine = direction.y / length
        }
    }
}

extension Galerkin.Rotation {

    @inlinable
    public func turn(_ matrix: inout [Scalar], order: Cardinal, offset: Ordinal) {
        let order = Int(bitPattern: order)
        let offset = Int(bitPattern: offset)
        let p = offset + first
        let q = offset + second
        for row in (0..<order) {
            let a = matrix[order * row + p]
            let b = matrix[order * row + q]
            matrix[order * row + p] = a * cosine + b * sine
            matrix[order * row + q] = -a * sine + b * cosine
        }
        for column in (0..<order) {
            let a = matrix[order * p + column]
            let b = matrix[order * q + column]
            matrix[order * p + column] = a * cosine + b * sine
            matrix[order * q + column] = -a * sine + b * cosine
        }
    }
}

extension Galerkin.Rotation: Equatable {}
extension Galerkin.Rotation: Hashable where Scalar: Hashable {}
extension Galerkin.Rotation: Sendable where Scalar: Sendable {}
