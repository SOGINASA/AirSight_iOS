import SwiftUI

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "cloud.sun.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                    .padding(.top, 40)
                
                Text("AirSight")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Версия 1.0.0")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Divider()
                    .background(Color.white.opacity(0.2))
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("О проекте")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    Text("AirSight - приложение для мониторинга качества воздуха на основе данных NASA TEMPO. Мы используем спутниковые данные и наземные измерения для предоставления точной информации о качестве воздуха в режиме реального времени.")
                        .foregroundColor(.gray)
                        .lineSpacing(6)
                        .padding(.horizontal)
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Технологии")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    VStack(spacing: 12) {
                        technologyRow(icon: "antenna.radiowaves.left.and.right", title: "NASA TEMPO", description: "Спутниковые данные")
                        technologyRow(icon: "globe", title: "OpenAQ", description: "Наземные станции")
                        technologyRow(icon: "brain", title: "ML Прогноз", description: "Машинное обучение")
                    }
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Команда")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    Text("Проект создан для NASA Space Apps Challenge 2025")
                        .foregroundColor(.gray)
                        .padding(.horizontal)
                    
                    Text("Петропавловск, Северный Казахстан")
                        .foregroundColor(.gray)
                        .padding(.horizontal)
                }
                
                VStack(spacing: 12) {
                    Link(destination: URL(string: "https://github.com/airsight")!) {
                        HStack {
                            Image(systemName: "arrow.up.forward.square")
                            Text("GitHub")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(12)
                    }
                    
                    Link(destination: URL(string: "https://www.nasa.gov/tempo")!) {
                        HStack {
                            Image(systemName: "link")
                            Text("NASA TEMPO")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                
                Text("© 2025 AirSight Team")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.top, 20)
            }
            .padding(.vertical)
        }
        .background(GradientBackground())
    }
    
    func technologyRow(icon: String, title: String, description: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}
