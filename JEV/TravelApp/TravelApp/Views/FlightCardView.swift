//
//  FlightCardView.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import SwiftUI
import FoundationModels

struct FlightCardView: View {

    let flight: FlightDTO.PartiallyGenerated

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            HStack {
                Text(flight.origin ?? "")
                    .font(.headline)

                Spacer()

                Image(systemName: "airplane")
                    .foregroundStyle(.blue)

                Spacer()

                Text(flight.destination ?? "")
                    .font(.headline)
            }

            Divider()

            if let departureDate = flight.departureDate {
                HStack {
                    Label("Departure", systemImage: "calendar")
                    Spacer()
                    Text(departureDate)
                }
            }

            if let returnDate = flight.returnDate {
                HStack {
                    Label("Return", systemImage: "calendar")
                    Spacer()
                    Text(returnDate)
                }
            }
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {

    let flight = FlightDTO(
        origin: "Houston",
        destination: "London",
        departureDate: "01-10-2027",
        returnDate: "01-20-2027"
    )

    FlightCardView(flight: flight.asPartiallyGenerated())
        .padding()
}
