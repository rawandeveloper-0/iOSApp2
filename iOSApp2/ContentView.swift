//
//  ContentView.swift
//  iOSApp2
//
//  Created by Rawan Ayman on 2026-06-04.
//

import SwiftUI

// Represents one item hidden at a local business.
struct HuntItem: Identifiable, Codable {
    let id: UUID
    var itemName: String
    var businessName: String
    var clue: String
    var isFound: Bool
}

struct ContentView: View {
    
    // Stores all scavenger hunt cards.
    @State private var huntItems: [HuntItem] = []
    
    // Controls the result alert after the user submits.
    @State private var showResultAlert = false
    
    // Counts how many items have been found.
    var foundCount: Int {
        huntItems.filter { $0.isFound }.count
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                
                VStack(spacing: 8) {
                    Text("City Scavenger Hunt")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Items Found: \(foundCount) / 10")
                        .font(.headline)
                    
                    ProgressView(value: Double(foundCount), total: 10)
                        .padding(.horizontal)
                    
                    Text(currentRewardText())
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                }
                .padding(.top)
                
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
                
                HStack {
                    Button("Reset Hunt") {
                        resetHunt()
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Submit Results") {
                        showResultAlert = true
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(foundCount == 0)
                }
                .padding(.bottom)
            }
            .navigationTitle("City Hunt")
            .onAppear {
                loadItems()
            }
            .alert("Scavenger Hunt Results", isPresented: $showResultAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(finalRewardMessage())
            }
        }
    }
    
    // Marks an item as found and saves the user's progress.
    func markItemFound(at index: Int) {
        huntItems[index].isFound = true
        saveItems()
    }
    
    // Resets all hunt cards back to not found.
    func resetHunt() {
        for index in huntItems.indices {
            huntItems[index].isFound = false
        }
        saveItems()
    }
    
    // Shows live reward progress before final submission.
    func currentRewardText() -> String {
        if foundCount == 10 {
            return "You found everything! You qualify for 20% off and the $5000 grand prize draw."
        } else if foundCount >= 7 {
            return "You qualify for a 20% discount code."
        } else if foundCount >= 5 {
            return "You qualify for a 10% discount code."
        } else {
            return "Find at least 5 items to unlock a discount code."
        }
    }
    
    // Shows the final reward result after the user submits.
    func finalRewardMessage() -> String {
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
    
    // Saves the hunt progress to UserDefaults.
    func saveItems() {
        if let encoded = try? JSONEncoder().encode(huntItems) {
            UserDefaults.standard.set(encoded, forKey: "SavedHuntItems")
        }
    }
    
    // Loads saved progress when possible, otherwise loads the starting data.
    func loadItems() {
        if let savedData = UserDefaults.standard.data(forKey: "SavedHuntItems"),
           let decodedItems = try? JSONDecoder().decode([HuntItem].self, from: savedData) {
            huntItems = decodedItems
        } else {
            huntItems = startingItems()
        }
    }
    
    // Creates the 10 starting scavenger hunt cards.
    func startingItems() -> [HuntItem] {
        return [
            HuntItem(id: UUID(), itemName: "Red Mug", businessName: "Downtown Coffee Shop", clue: "Look near the pickup counter.", isFound: false),
            HuntItem(id: UUID(), itemName: "Golden Ticket", businessName: "City Movie Theatre", clue: "Find it close to the popcorn station.", isFound: false),
            HuntItem(id: UUID(), itemName: "Bookmark", businessName: "Main Street Bookstore", clue: "Check near the mystery novels.", isFound: false),
            HuntItem(id: UUID(), itemName: "Mini Pizza Box", businessName: "Local Pizza Place", clue: "Look near the takeout area.", isFound: false),
            HuntItem(id: UUID(), itemName: "Blue Keychain", businessName: "Gift Shop", clue: "Search near the souvenir shelf.", isFound: false),
            HuntItem(id: UUID(), itemName: "Toy Car", businessName: "Toy Store", clue: "Look beside the building blocks.", isFound: false),
            HuntItem(id: UUID(), itemName: "Green Apple", businessName: "Fresh Market", clue: "Find it near the fruit display.", isFound: false),
            HuntItem(id: UUID(), itemName: "Movie Star Card", businessName: "Entertainment Store", clue: "Check beside the new releases.", isFound: false),
            HuntItem(id: UUID(), itemName: "Cupcake Sticker", businessName: "Bakery", clue: "Look near the display case.", isFound: false),
            HuntItem(id: UUID(), itemName: "Fitness Badge", businessName: "Local Gym", clue: "Search near the front desk.", isFound: false)
        ]
    }
}

// Displays one scavenger hunt item as a card.
struct HuntCardView: View {
    var item: HuntItem
    var markFoundAction: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            HStack {
                Text(item.businessName)
                    .font(.headline)
                
                Spacer()
                
                Text(item.isFound ? "FOUND" : "OPEN")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(6)
                    .background(item.isFound ? Color.green.opacity(0.2) : Color.orange.opacity(0.2))
                    .clipShape(Capsule())
            }
            
            Text("Hidden Item: \(item.itemName)")
                .font(.subheadline)
            
            Text("Clue: \(item.clue)")
                .font(.body)
            
            Text(item.isFound ? "Status: Picture Taken" : "Status: Not Found")
                .foregroundStyle(item.isFound ? .green : .red)
            
            Button(item.isFound ? "Picture Taken" : "Take Picture / Mark Found") {
                markFoundAction()
            }
            .buttonStyle(.borderedProminent)
            .disabled(item.isFound)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(item.isFound ? Color.green.opacity(0.08) : Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 2)
    }
}

#Preview {
    ContentView()
}
