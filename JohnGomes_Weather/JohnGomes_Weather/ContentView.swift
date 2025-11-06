//
//  ContentView.swift
//  JohnGomes_Weather
//
//  Created by John Gomes on 2025-11-05.
//

import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var weatherService = WeatherService()
    
    @State private var cityName: String = ""
    @State private var showingError = false

    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient based on current weather
                LinearGradient(
                    gradient: Gradient(colors: backgroundColors()),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        Text("🌤️ John Gomes Weather")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(.white)
                            .padding(.top)
                        
                        // City Search
                        HStack {
                            TextField("Enter city", text: $cityName)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(.leading)
                            
                            Button(action: {
                                Task {
                                    if let _ = await weatherService.fetchWeather(for: cityName) {
                                    } else {
                                        showingError = true
                                    }
                                }
                            }) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.white)
                                    .padding(10)
                                    .background(Color.blue.opacity(0.7))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal)
                        
                        // Current Location Button
                        Button(action: {
                            locationManager.requestLocation()
                            if let loc = locationManager.lastKnownLocation {
                                Task {
                                    if let _ = await weatherService.fetchWeather(
                                        latitude: loc.latitude,
                                        longitude: loc.longitude
                                    ) {
                                    } else {
                                        showingError = true
                                    }
                                }
                            }
                        }) {
                            HStack {
                                Image(systemName: "location.fill")
                                Text("Current Location")
                            }
                            .padding()
                            .background(Color.blue.opacity(0.7))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        
                        // Weather Card
                        if let weather = weatherService.weather {
                            VStack(spacing: 20) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("\(weather.location.name), \(weather.location.country)")
                                            .font(.title2)
                                            .bold()
                                        Text(weather.current.condition.text)
                                            .font(.headline)
                                    }
                                    Spacer()
                                    AsyncImage(url: URL(string: "https:\(weather.current.condition.icon)")) { image in
                                        image
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 80, height: 80)
                                    } placeholder: {
                                        ProgressView()
                                    }
                                }
                                .padding()
                                
                                Text("\(Int(weather.current.temp_c))°C")
                                    .font(.system(size: 64))
                                    .bold()
                                
                                HStack(spacing: 20) {
                                    WeatherInfoView(title: "Feels Like", value: "\(Int(weather.current.feelslike_c))°C", icon: "thermometer")
                                    WeatherInfoView(title: "Wind", value: "\(Int(weather.current.wind_kph)) kph \(weather.current.wind_dir)", icon: "wind")
                                }
                                
                                HStack(spacing: 20) {
                                    WeatherInfoView(title: "Humidity", value: "\(weather.current.humidity)%", icon: "humidity.fill")
                                    WeatherInfoView(title: "UV Index", value: "\(weather.current.uv)", icon: "sun.max.fill")
                                    WeatherInfoView(title: "Visibility", value: "\(weather.current.vis_km) km", icon: "eye.fill")
                                }
                                .padding(.bottom)
                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .cornerRadius(20)
                            .shadow(radius: 10)
                            .padding()
                        } else {
                            Text("Search for a city or use your location to view weather.")
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding()
                        }
                        
                        Spacer()
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("")
            .alert("Error fetching weather", isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            }
        }
    }
    
    // Change background color based on temperature
    private func backgroundColors() -> [Color] {
        guard let temp = weatherService.weather?.current.temp_c else {
            return [Color.blue, Color.purple]
        }
        if temp < 10 {
            return [Color.blue, Color.gray]
        } else if temp < 25 {
            return [Color.orange, Color.yellow]
        } else {
            return [Color.red, Color.orange]
        }
    }
}

// Reusable small weather info view
struct WeatherInfoView: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
        }
        .frame(minWidth: 80)
    }
}
