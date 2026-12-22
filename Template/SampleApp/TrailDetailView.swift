import SwiftUI

struct TrailDetailView: View {
    let trail: Trail

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    StatTile(title: "Distance", systemImage: "figure.hiking",
                             value: trail.distance.formatted(.measurement(width: .abbreviated, usage: .road)))
                    StatTile(title: "Elevation gain", systemImage: "arrow.up.right",
                             value: trail.elevation.formatted(.measurement(width: .abbreviated, usage: .asProvided)))
                    StatTile(title: "Duration", systemImage: "clock",
                             value: trail.duration.formatted(.measurement(width: .wide)))
                    StatTile(title: "Difficulty", systemImage: "gauge.with.dots.needle.50percent",
                             value: String(localized: trail.difficulty.label))
                }
                ElevationChart(trail: trail)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Highlights").font(.title3.bold())
                    FlowRow(items: trail.highlights)
                }
                Button {} label: {
                    Label("Start route", systemImage: "location.north.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(trail.tint)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(trail.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(trail.tint.gradient)
                .frame(height: 220)
                .overlay {
                    TopoMap(peaks: [.init(x: 0.85, y: 0.3, radius: 0.22), .init(x: 0.35, y: 0.95, radius: 0.3, height: 0.6)])
                        .stroke(.white.opacity(0.18), lineWidth: 1)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                }
                .overlay(alignment: .topTrailing) {
                    Image(systemName: trail.symbol)
                        .font(.system(size: 120, weight: .bold))
                        .foregroundStyle(.white.opacity(0.25))
                        .padding(20)
                }
            VStack(alignment: .leading, spacing: 4) {
                Text(trail.name).font(.largeTitle.bold())
                Label(trail.region, systemImage: "mappin.and.ellipse").font(.headline)
            }
            .foregroundStyle(.white)
            .padding(20)
        }
    }
}

struct StatTile: View {
    let title: LocalizedStringKey
    let systemImage: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: systemImage).font(.subheadline).foregroundStyle(.secondary)
            Text(value).font(.title3.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// Tags that wrap onto new lines.
struct FlowRow: View {
    let items: [LocalizedStringResource]

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(items.indices, id: \.self) { index in
                Text(items[index])
                    .font(.subheadline.weight(.medium))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.secondarySystemGroupedBackground), in: Capsule())
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(width: proposal.width ?? .infinity, subviews: subviews)
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: proposal.width ?? rows.map(\.width).max() ?? 0, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private func rows(width: CGFloat, subviews: Subviews) -> [(indices: [Int], width: CGFloat, height: CGFloat)] {
        var rows: [(indices: [Int], width: CGFloat, height: CGFloat)] = []
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            if let last = rows.last, last.width + spacing + size.width <= width {
                rows[rows.count - 1].indices.append(index)
                rows[rows.count - 1].width += spacing + size.width
                rows[rows.count - 1].height = max(last.height, size.height)
            } else {
                rows.append(([index], size.width, size.height))
            }
        }
        return rows
    }
}

#Preview {
    NavigationStack { TrailDetailView(trail: Trail.all[0]) }
}
