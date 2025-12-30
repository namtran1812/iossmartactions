import Foundation

public struct Similarity {
    public static func dot(_ a: [Float], _ b: [Float]) -> Float {
        let n = min(a.count, b.count)
        var s: Float = 0
        for i in 0..<n { s += a[i] * b[i] }
        return s
    }

    public static func norm(_ a: [Float]) -> Float {
        return sqrt(dot(a, a))
    }

    public static func cosine(_ a: [Float], _ b: [Float]) -> Float {
        let na = norm(a)
        let nb = norm(b)
        if na == 0 || nb == 0 { return 0 }
        return dot(a, b) / (na * nb)
    }
}
