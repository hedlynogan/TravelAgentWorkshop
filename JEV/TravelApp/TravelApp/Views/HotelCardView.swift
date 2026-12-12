//
//  HotelCardView.swift
//  TravelApp
//
//  Created by Mohammad Azam on 12/5/26.
//

import SwiftUI
import FoundationModels

struct HotelCardView: View {

    let hotel: HotelDTO.PartiallyGenerated

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            HStack {
                Image(systemName: "building.2")
                    .foregroundStyle(.blue)

                Text(hotel.name ?? "")
                    .font(.headline)

                Spacer()

                if let rating = hotel.rating {
                    Label(
                        rating.formatted(.number.precision(.fractionLength(1))),
                        systemImage: "star.fill"
                    )
                    .foregroundStyle(.orange)
                }
            }

            if let city = hotel.city {
                Text(city)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Divider()

            if let checkInDate = hotel.checkInDate {
                HStack {
                    Label("Check-in", systemImage: "calendar")
                    Spacer()
                    Text(checkInDate)
                }
            }

            if let checkOutDate = hotel.checkOutDate {
                HStack {
                    Label("Check-out", systemImage: "calendar")
                    Spacer()
                    Text(checkOutDate)
                }
            }

            Divider()

            if let pricePerNight = hotel.pricePerNight {
                HStack {
                    Text("Price per night")
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(pricePerNight, format: .currency(code: "USD"))
                        .font(.title3)
                        .fontWeight(.semibold)
                }
            }
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {

    let hotel = HotelDTO(
        name: "Royal Kensington Hotel",
        city: "London",
        checkInDate: "01-10-2027",
        checkOutDate: "01-20-2027",
        pricePerNight: 249.99,
        rating: 4.8
    )

    HotelCardView(hotel: hotel.asPartiallyGenerated())
        .padding()
}
