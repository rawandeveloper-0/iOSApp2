//
//  ContentView.swift
//  iOSApp2
//
//  Created by Rawan Ayman on 2026-06-04.
//

import SwiftUI

// This struct represents one scavenger hunt card/item.
struct HuntItem: Identifiable {
    let id = UUID()
    var itemName: String
    var businessName: String
    var clue: String
    var isFound: Bool = false
}

struct ContentView: View {
    
    // This array stores the 10 hidden scavenger hunt items.
    @State private var huntItems: [HuntItem] = [
        HuntItem(itemName: "Red Mug", businessName: "Downtown Coffee Shop", clue: "Look near the pickup counter."),
        HuntItem(itemName: "Golden Ticket", businessName: "City Movie Theatre", clue: "Find it close to the popcorn station."),
        HuntItem(itemName: "Bookmark", businessName: "Main Street Bookstore", clue: "Check near the mystery novels."),
        HuntItem(itemName: "Mini Pizza Box", businessName: "Local Pizza Place", clue: "Look near the takeout area."),
        HuntItem(itemName: "Blue Keychain", businessName: "Gift Shop", clue: "Search near the souvenir shelf."),
        HuntItem(itemName: "Toy Car", businessName: "Toy Store", clue: "Look beside the building blocks."),
        HuntItem(itemName: "Green Apple", businessName: "Fresh Market", clue: "Find it near the fruit display."),
        HuntItem(itemName: "Movie Star Card", businessName: "Entertainment Store", clue: "Check beside the new releases."),
        HuntItem(itemName: "Cupcake Sticker", businessName: "Bakery", clue: "Look near the display case."),
        HuntItem(itemName: "Fitness Badge", businessName: "Local Gym", clue: "Search near the front desk.")
    ]
    
    // This controls when the submit result alert appears.
    @State private var showResultAlert = false
    
    // This counts how many items have been found.
    var foundCount: Int {
        huntItems.filter { $0.isFound }.count
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                
                // Shows the user's progress.
                Text("Items Found: \(foundCount) / 10")
                    .font(.headline)
                    .padding(.top)
                
                ProgressView(value: Double(foundCount), total: 10)
                    .padding(.horizontal)
                
                ScrollView {
                    VStack(spacing: 15) {
                        ForEach(huntItems.indices, id: \.self) { index in
                            HuntCardView(item: huntItems[index]) {
                                markItemFound(at: index)
                            }
                        }
                    }
                    .padding()
                }
                
                Button("Submit Results") {
                    showResultAlert = true
                }
                .buttonStyle(.borderedProminent)
                .padding()
            }
            .navigationTitle("City Hunt")
            .alert("Scavenger Hunt Results", isPresented: $showResultAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(rewardMessage())
            }
        }
    }
    
    // Marks one item as found when the user presses the card button.
    func markItemFound(at index: Int) {
        huntItems[index].isFound = true
    }
    
    // Returns the correct reward message based on how many items were found.
    func rewardMessage() -> String {
        if foundCount == 10 {
            return "Amazing! You found all 10 items. You earned a 20% discount code and entered the $5000 grand prize draw."
        } else if foundCount >= 7 {
            return "Great job! You found \(foundCount) items and earned a 20% discount code."
        } else if foundCount >= 5 {
            return "Good job! You found \(foundCount) items and earned a 10% discount code."
        } else {
            return "You found \(foundCount) items. Find at least 5 items to earn a discount code."
        }
    }
}

// This view displays one scavenger hunt item as a card.
struct HuntCardView: View {
    var item: HuntItem
    var markFoundAction: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            Text(item.businessName)
                .font(.headline)
            
            Text("Hidden Item: \(item.itemName)")
                .font(.subheadline)
            
            Text("Clue: \(item.clue)")
                .font(.body)
            
            Text(item.isFound ? "Status: Found" : "Status: Not Found")
                .foregroundStyle(item.isFound ? .green : .red)
            
            Button(item.isFound ? "Picture Taken" : "Take Picture / Mark Found") {
                markFoundAction()
            }
            .buttonStyle(.borderedProminent)
            .disabled(item.isFound)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 15))
        .shadow(radius: 2)
    }
}

#Preview {
    ContentView()
}
