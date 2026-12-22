import SwiftUI

/// Contour lines of an imaginary landscape, like a topographic map. Each peak is a smooth hill; the lines are where
/// the terrain crosses evenly spaced heights, found with marching squares.
struct TopoMap: Shape {
    /// A hill. Position and radius are fractions of the rect's width and height, so the map scales with its view.
    struct Peak {
        var x: CGFloat
        var y: CGFloat
        var radius: CGFloat
        var height: CGFloat = 1
    }

    var peaks: [Peak]
    var levels = 12
    /// Grid size in points. Smaller is smoother and slower.
    var cell: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        let grid = heightGrid(in: rect)
        let top = grid.heights.max() ?? 1
        var path = Path()
        for level in 1...levels {
            let threshold = top * CGFloat(level) / CGFloat(levels + 1)
            for row in 0..<(grid.rows - 1) {
                for column in 0..<(grid.columns - 1) {
                    let crossings = crossings(of: threshold, inCellAt: (column, row), of: grid, in: rect)
                    // Two crossings make one segment; a saddle has four and makes two.
                    for pair in stride(from: 0, to: crossings.count - 1, by: 2) {
                        path.move(to: crossings[pair])
                        path.addLine(to: crossings[pair + 1])
                    }
                }
            }
        }
        return path
    }

    /// The terrain's height every `cell` points, row by row.
    private struct HeightGrid {
        let columns: Int
        let rows: Int
        let heights: [CGFloat]

        subscript(_ corner: (column: Int, row: Int)) -> CGFloat { heights[corner.row * columns + corner.column] }
    }

    private func heightGrid(in rect: CGRect) -> HeightGrid {
        let columns = Int(rect.width / cell) + 2
        let rows = Int(rect.height / cell) + 2
        var heights = [CGFloat](repeating: 0, count: columns * rows)
        for row in 0..<rows {
            for column in 0..<columns {
                heights[row * columns + column] = height(at: CGPoint(x: CGFloat(column) * cell, y: CGFloat(row) * cell), in: rect)
            }
        }
        return HeightGrid(columns: columns, rows: rows, heights: heights)
    }

    /// Where the contour at `threshold` crosses each edge of one grid cell: top, right, bottom, left.
    private func crossings(of threshold: CGFloat, inCellAt cell: (column: Int, row: Int), of grid: HeightGrid,
                           in rect: CGRect) -> [CGPoint] {
        let (column, row) = cell
        let corners = [(column, row), (column + 1, row), (column + 1, row + 1), (column, row + 1)]
        let values = corners.map { grid[$0] }
        var crossings: [CGPoint] = []
        for edge in 0..<4 {
            let a = values[edge], b = values[(edge + 1) % 4]
            guard (a < threshold) != (b < threshold) else { continue }
            let t = (threshold - a) / (b - a)
            assert((0...1).contains(t), "A crossing must lie on its edge")
            let p = corners[edge], q = corners[(edge + 1) % 4]
            crossings.append(CGPoint(x: rect.minX + (CGFloat(p.0) + t * CGFloat(q.0 - p.0)) * self.cell,
                                     y: rect.minY + (CGFloat(p.1) + t * CGFloat(q.1 - p.1)) * self.cell))
        }
        return crossings
    }

    private func height(at point: CGPoint, in rect: CGRect) -> CGFloat {
        peaks.reduce(0) { sum, peak in
            let dx = (point.x - peak.x * rect.width) / (peak.radius * rect.width)
            let dy = (point.y - peak.y * rect.height) / (peak.radius * rect.width)
            return sum + peak.height * exp(-(dx * dx + dy * dy))
        }
    }
}

#Preview {
    TopoMap(peaks: [.init(x: 0.3, y: 0.4, radius: 0.3), .init(x: 0.8, y: 0.7, radius: 0.25, height: 0.7)])
        .stroke(.green, lineWidth: 1)
}
