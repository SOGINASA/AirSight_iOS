import SwiftUI
import Charts

struct AnalyticsView: View {
    @StateObject private var viewModel = AnalyticsViewModel()
    @EnvironmentObject var locationService: LocationService
    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                VStack(spacing: 0) {
                    timeRangePicker

                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                            .scaleEffect(1.4)
                            .frame(maxHeight: .infinity)
                    } else if let error = viewModel.errorMessage {
                        errorView(error)
                    } else {
                        content
                    }
                }
            }
            .navigationTitle("Аналитика")
            .navigationBarTitleDisplayMode(.large)
            .task {
                if let loc = locationService.currentLocation {
                    await viewModel.load(for: loc)
                }
            }
        }
    }

    // MARK: - UI

    private var content: some View {
        TabView(selection: $selectedTab) {
            aqiTrend
                .tag(0)

            pollutantsPie
                .tag(1)

            distributionList
                .tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
    }

    private var timeRangePicker: some View {
        Picker("Период", selection: $viewModel.timeRange) {
            ForEach(AnalyticsViewModel.TimeRange.allCases, id: \.self) { r in
                Text(title(for: r)).tag(r)
            }
        }
        .pickerStyle(.segmented)
        .padding()
        .onChange(of: viewModel.timeRange) { _, _ in
            viewModel.refresh()
        }
    }

    @ViewBuilder
    private var aqiTrend: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Динамика AQI")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)

            if #available(iOS 16.0, *) {
                Chart(viewModel.timeSeries) { p in
                    LineMark(
                        x: .value("Время", p.time),
                        y: .value("AQI", p.aqi)
                    )
                }
                .frame(height: 260)
                .padding(.horizontal)
            } else {
                Text("Графики Charts доступны с iOS 16+")
                    .foregroundColor(.gray)
                    .padding(.horizontal)
            }

            if let stats = viewModel.aqiStats {
                HStack(spacing: 16) {
                    stat("Средний", "\(stats.average)")
                    stat("Макс.", "\(stats.max)")
                    stat("Мин.", "\(stats.min)")
                    stat("≤100", "\(stats.goodPercentage)%")
                }
                .padding(.horizontal)
            }
        }
    }

    @ViewBuilder
    private var pollutantsPie: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Вклад загрязнителей")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)

            if #available(iOS 16.0, *) {
                Chart(viewModel.pollutantPie) { s in
                    SectorMark(
                        angle: .value("Значение", s.value),
                        innerRadius: .ratio(0.55)
                    )
                    .foregroundStyle(by: .value("Имя", s.name))
                }
                .frame(height: 260)
                .padding(.horizontal)
            } else {
                ForEach(viewModel.pollutantPie) { s in
                    HStack {
                        Text(s.name)
                        Spacer()
                        Text(String(format: "%.1f", s.value))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal)
                }
            }
        }
    }

    @ViewBuilder
    private var distributionList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Распределение AQI")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)

            ForEach(viewModel.aqiDistribution) { b in
                HStack {
                    Text(b.name)
                    Spacer()
                    Text("\(b.value) • \(b.percentage)%")
                }
                .foregroundColor(.white)
                .padding(.horizontal)
            }
        }
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3).bold()
                .foregroundColor(.white)
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.05))
        .cornerRadius(10)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 56))
                .foregroundColor(.orange)

            Text(message)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Повторить") {
                Task {
                    if let loc = locationService.currentLocation {
                        await viewModel.load(for: loc)
                    }
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxHeight: .infinity)
    }

    private func title(for r: AnalyticsViewModel.TimeRange) -> String {
        switch r {
        case .days7:  return "7 дн."
        case .days30: return "30 дн."
        case .days90: return "90 дн."
        }
    }
}
