import Charts
import SwiftUI

/// The climb along a trail, from start to finish.
struct ElevationChart: View {
    let trail: Trail

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Elevation profile").font(.title3.bold())
                Spacer()
                Label(trail.elevation.formatted(.measurement(width: .abbreviated, usage: .asProvided)),
                      systemImage: "arrow.up.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(trail.tint)
            }
            Chart(trail.profile) { sample in
                AreaMark(x: .value("Distance", sample.kilometers), y: .value("Elevation", sample.meters))
                    .foregroundStyle(trail.tint.opacity(0.35).gradient)
                    .interpolationMethod(.catmullRom)
                LineMark(x: .value("Distance", sample.kilometers), y: .value("Elevation", sample.meters))
                    .foregroundStyle(trail.tint)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                    .interpolationMethod(.catmullRom)
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine()
                    AxisValueLabel { if let km = value.as(Double.self) { Text("\(km, format: .number) km") } }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                    AxisGridLine()
                    AxisValueLabel { if let m = value.as(Double.self) { Text("\(Int(m)) m") } }
                }
            }
            .frame(height: 170)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

#Preview {
    ElevationChart(trail: Trail.all[2]).padding()
}
