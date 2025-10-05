import SwiftUI
import Charts

struct ComparisonView: View {
    let data: [AirQuality]
    @State private var selectedPollutant: PollutantType = .no2

    var body: some View {
        VStack(spacing: 20) {
            Text("Сравнение загрязнителей")
                .font(.headline)
                .foregroundColor(.white)

            Picker("Загрязнитель", selection: $selectedPollutant) {
                ForEach([PollutantType.no2, .pm25, .o3, .hcho, .pm10, .co], id: \.self) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(data) { aq in
                        if let p = aq.pollutants.first(where: { $0.type == selectedPollutant }) {
                            BarMark(
                                x: .value("Дата", aq.timestamp, unit: .day),
                                y: .value("Значение", p.value)
                            )
                            .foregroundStyle(by: .value("Уровень", p.level.rawValue))
                        }
                    }
                }
                .frame(height: 250)
                .chartForegroundStyleScale([
                    "Хорошо": .green,
                    "Умеренно": .yellow,
                    "Нездорово": .orange,
                    "Опасно": .red
                ])
                .padding()
            }

            summaryCard
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let latest = data.last,
               let pollutant = latest.pollutants.first(where: { $0.type == selectedPollutant }) {

                HStack {
                    Image(systemName: selectedPollutant.icon).foregroundColor(.blue)
                    Text("Текущее значение:").foregroundColor(.gray)
                    Spacer()
                    Text("\(Int(pollutant.value)) \(selectedPollutant.unit)")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

                HStack {
                    Image(systemName: "arrow.up.circle.fill").foregroundColor(.orange)
                    Text("Максимум:").foregroundColor(.gray)
                    Spacer()
                    Text("\(maxValue) \(selectedPollutant.unit)").foregroundColor(.white)
                }

                HStack {
                    Image(systemName: "arrow.down.circle.fill").foregroundColor(.green)
                    Text("Минимум:").foregroundColor(.gray)
                    Spacer()
                    Text("\(minValue) \(selectedPollutant.unit)").foregroundColor(.white)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
    }

    private var maxValue: Int {
        let values = data.compactMap { $0.pollutants.first(where: { $0.type == selectedPollutant })?.value }
        return Int(values.max() ?? 0)
    }

    private var minValue: Int {
        let values = data.compactMap { $0.pollutants.first(where: { $0.type == selectedPollutant })?.value }
        return Int(values.min() ?? 0)
    }
}
