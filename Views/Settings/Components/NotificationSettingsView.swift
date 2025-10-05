import SwiftUI

struct NotificationSettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @State private var aqiThreshold: Double = 100
    @State private var dailyForecastEnabled = true
    @State private var alertsEnabled = true
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Toggle(isOn: $viewModel.notificationsEnabled) {
                        HStack {
                            Image(systemName: "bell.fill")
                                .foregroundColor(.blue)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Уведомления")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Text("Включить все уведомления")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .blue))
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                
                if viewModel.notificationsEnabled {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Типы уведомлений")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        Toggle(isOn: $dailyForecastEnabled) {
                            HStack {
                                Image(systemName: "sun.max.fill")
                                    .foregroundColor(.orange)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Ежедневный прогноз")
                                        .foregroundColor(.white)
                                    
                                    Text("Каждый день в 8:00")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                        .padding(.horizontal)
                        
                        Toggle(isOn: $alertsEnabled) {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.red)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Предупреждения")
                                        .foregroundColor(.white)
                                    
                                    Text("При плохом качестве воздуха")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Порог AQI для предупреждений")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("AQI")
                                    .foregroundColor(.gray)
                                
                                Spacer()
                                
                                Text("\(Int(aqiThreshold))")
                                    .font(.headline)
                                    .foregroundColor(aqiColor(Int(aqiThreshold)))
                            }
                            
                            Slider(value: $aqiThreshold, in: 50...200, step: 10)
                                .accentColor(.blue)
                            
                            HStack {
                                Text("50")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                Spacer()
                                
                                Text("200")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Информация")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            infoRow(icon: "checkmark.circle.fill", text: "Уведомления отправляются при превышении порога AQI", color: .green)
                            infoRow(icon: "clock.fill", text: "Ежедневный прогноз приходит в 8:00", color: .blue)
                            infoRow(icon: "bell.badge.fill", text: "Можно отключить в любой момент", color: .orange)
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
        .background(GradientBackground())
    }
    
    func aqiColor(_ aqi: Int) -> Color {
        switch aqi {
        case 0...50: return .green
        case 51...100: return .yellow
        case 101...150: return .orange
        default: return .red
        }
    }
    
    func infoRow(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
            
            Text(text)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}
