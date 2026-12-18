//
//  NetworkError.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 15.12.26.
//

import Foundation

enum NetworkError: LocalizedError, Equatable {
	case invalidURL
	case invalidResponse
	case httpStatusError(statusCode: Int)
	case decodingError(String)
	case networkFailure(String)

	var errorDescription: String? {
		switch self {
		case .invalidURL:
			return "The request URL was invalid."
		case .invalidResponse:
			return "Received an invalid response from the server."
		case .httpStatusError(let statusCode):
			return "Server returned an unexpected status code: \(statusCode)."
		case .decodingError(let details):
			return "Failed to parse server data: \(details)"
		case .networkFailure(let message):
			return "Network connection failed: \(message)"
		}
	}
}
