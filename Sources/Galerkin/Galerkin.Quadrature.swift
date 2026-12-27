extension Galerkin {
    @frozen public struct Quadrature<let N: Int, Scalar: BinaryFloatingPoint> {
        public let samples: [Sample]
        public let degree: Cardinal

        @inlinable
        public init(samples: [Sample], degree: Cardinal) {
            self.samples = samples
            self.degree = degree
        }
    }
}

extension Galerkin.Quadrature {
    @inlinable
    public func integral(_ integrand: (Point<N, Scalar>) -> Scalar) -> Scalar {
        var sum: Scalar = 0
        for sample in samples { sum += sample.weight * integrand(sample.point) }
        return sum
    }
}

extension Galerkin.Quadrature where N == 1 {
    @inlinable
    public static func gauss(degree: Cardinal) -> Self {
        Self(
            samples: gauss(count: UInt(degree) / 2 + 1) { Sample(point: Point(x: $0), weight: $1) },
            degree: degree
        )
    }

    @inlinable
    static func gauss(count: UInt, _ sample: (_ x: Scalar, _ weight: Scalar) -> Sample) -> [Sample] {
        let one: Scalar = 1
        let two: Scalar = 2
        let last = Scalar(count)
        let settled = two * Scalar.ulpOfOne
        func legendre(_ x: Scalar) -> (value: Scalar, derivative: Scalar) {
            var previous = one
            var current = x
            var step = one
            var odd = one
            var k: UInt = 1
            while k < count {
                k += 1
                let below = step
                step += one
                odd += two
                let next = (odd * x * current - below * previous) / step
                previous = current
                current = next
            }
            return (current, last * (x * current - previous) / (x * x - one))
        }
        func root(_ index: UInt) -> (x: Scalar, weight: Scalar) {
            var x = Scalar(Galerkin.guess(root: index, of: count))
            var step = 0
            while step < 100 {
                let p = legendre(x)
                let moved = x - p.value / p.derivative
                step += 1
                let shift = (moved - x).magnitude
                x = moved
                if shift <= settled { break }
            }
            let derivative = legendre(x).derivative
            return (x, two / ((one - x * x) * derivative * derivative))
        }
        let pairs = count / 2
        var roots: [(x: Scalar, weight: Scalar)] = []
        roots.reserveCapacity(Int(clamping: pairs))
        for index in (0..<pairs) { roots.append(root(index)) }
        var samples: [Sample] = []
        samples.reserveCapacity(Int(clamping: count))
        for root in roots { samples.append(sample(-root.x, root.weight)) }
        if count % 2 == 1 { samples.append(sample(0, root(pairs).weight)) }
        for root in roots.reversed() { samples.append(sample(root.x, root.weight)) }
        return samples
    }

    @inlinable
    static func unit(count: UInt) -> [Sample] {
        gauss(count: count) { Sample(point: Point(x: (1 + $0) / 2), weight: $1 / 2) }
    }
}

extension Galerkin.Quadrature: Equatable {}
extension Galerkin.Quadrature: Hashable where Scalar: Hashable {}
extension Galerkin.Quadrature: Sendable where Scalar: Sendable {}
