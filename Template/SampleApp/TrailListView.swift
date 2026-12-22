import SwiftUI

struct TrailListView: View {
    var body: some View {
        NavigationStack {
            List(Trail.all) { trail in
                NavigationLink(value: trail) {
                    TrailRow(trail: trail)
                }
                // Snapshot tests tap rows by identifier, never by (translated) text.
                .accessibilityIdentifier("trail.\(trail.id)")
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Trails")
            .navigationDestination(for: Trail.self) { TrailDetailView(trail: $0) }
        }
    }
}

struct TrailRow: View {
    let trail: Trail

    var body: some View {
        HStack(spacing: 14) {
            TrailBadge(trail: trail, size: 52)
            VStack(alignment: .leading, spacing: 3) {
                Text(trail.name).font(.headline)
                Text(trail.region).font(.subheadline).foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    Label(trail.distance.formatted(.measurement(width: .abbreviated, usage: .road)),
                          systemImage: "figure.hiking")
                    Label(trail.elevation.formatted(.measurement(width: .abbreviated, usage: .asProvided)),
                          systemImage: "arrow.up.right")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
            .layoutPriority(1)
            Spacer(minLength: 0)
            Text(trail.difficulty.label)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(trail.difficulty.color.opacity(0.15), in: Capsule())
                .foregroundStyle(trail.difficulty.color)
        }
        .padding(.vertical, 4)
    }
}

struct TrailBadge: View {
    let trail: Trail
    let size: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
            .fill(trail.tint.gradient)
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: trail.symbol)
                    .font(.system(size: size * 0.45, weight: .semibold))
                    .foregroundStyle(.white)
            }
    }
}

#Preview {
    TrailListView()
}
