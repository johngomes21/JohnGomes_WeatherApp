//
//  WeatherService.swift
//  JohnGomes_Weather
//
//  Created by John Gomes on 2025-11-05.
//

import Foundation
import Combine
import CoreLocation

@MainActor
class WeatherService: ObservableObject {
    @Published var weather: WeatherResponse?
    @Published var errorMessage: String?

    private let apiKey = "46e2d3a4c8ef4ce985d181500252910"

    func fetchWeather(for city: String) async -> WeatherResponse? {
        let query = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let urlString = "https://api.weatherapi.com/v1/current.json?key=\(apiKey)&q=\(query)"
        return await fetch(from: urlString)
    }

    func fetchWeather(latitude: Double, longitude: Double) async -> WeatherResponse? {
        let urlString = "https://api.weatherapi.com/v1/current.json?key=\(apiKey)&q=\(latitude),\(longitude)"
        return await fetch(from: urlString)
    }

    private func fetch(from urlString: String) async -> WeatherResponse? {
        guard let url = URL(string: urlString) else {
            errorMessage = "Invalid URL"
            return nil
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(WeatherResponse.self, from: data)
            weather = decoded
            errorMessage = nil
            return decoded
        } catch {
            print("Fetch failed: \(error)")
            errorMessage = "Error fetching weather: \(error.localizedDescription)"
            return nil
        }
    }
}

struct WeatherResponse: Codable {
    let location: Location
    let current: Current
}

struct Location: Codable {
    let name: String
    let country: String
}

struct Current: Codable {
    let temp_c: Double
    let feelslike_c: Double
    let wind_kph: Double
    let wind_dir: String
    let humidity: Int
    let uv: Double
    let vis_km: Double
    let condition: Condition
}

struct Condition: Codable {
    let text: String
    let icon: String
}
