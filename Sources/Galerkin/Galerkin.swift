internal import Numeric

public enum Galerkin {}

extension Galerkin {
    @usableFromInline
    static func guess(root index: UInt, of count: UInt) -> Double {
        Double.cos(Double.pi * (Double(index) + 0.75) / (Double(count) + 0.5))
    }
}
