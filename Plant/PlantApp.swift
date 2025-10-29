import SwiftUI
import Foundation
import UIKit
import UserNotifications

// MARK: - 0. Extensions & Colors (Required Definitions)


extension View {
    // 💡 توحيد الـ Modifiers الوهمية (Placeholders)
    func glassEffect() -> some View {
        self
    }
    func glassEffect(_ color: Color) -> some View {
        self
    }
}


// MARK: - 1. Data Model and ViewModel

struct Plant: Identifiable, Codable {
    var id = UUID()
    var name: String
    var room: String
    var light: String
    var waterAmount: String
    var wateringDays: String
    var isChecked: Bool = false

    enum CodingKeys: String, CodingKey {
        case id, name, room, light, waterAmount, wateringDays, isChecked
    }
}

class MyPlantsViewModel: ObservableObject {
    @Published var plants: [Plant] = [] {
        didSet {
            // حفظ البيانات
            if let encoded = try? JSONEncoder().encode(plants) {
                UserDefaults.standard.set(encoded, forKey: "plantsData")
            }
        }
    }

    init() {
        // تحميل البيانات المحفوظة
        if let savedPlants = UserDefaults.standard.data(forKey: "plantsData") {
            if let decodedPlants = try? JSONDecoder().decode([Plant].self, from: savedPlants) {
                self.plants = decodedPlants
                for plant in self.plants {
                    scheduleNotification(for: plant)
                }
                return
            }
        }
        self.plants = []
    }

    var progress: Double {
        guard !plants.isEmpty else { return 0 }
        let checkedCount = plants.filter { $0.isChecked }.count
        return Double(checkedCount) / Double(plants.count)
    }

    // MARK: - CRUD Operations

    func addPlant(name: String, room: String, light: String, waterAmount: String, wateringDays: String) {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let newPlant = Plant(name: name, room: room, light: light, waterAmount: waterAmount, wateringDays: wateringDays)
        plants.insert(newPlant, at: 0)
        scheduleNotification(for: newPlant)
    }

    func toggleCheck(plant: Plant) {
        if let index = plants.firstIndex(where: { $0.id == plant.id }) {
            var updatedPlant = plants[index]
            updatedPlant.isChecked.toggle()
            plants[index] = updatedPlant
        }
    }

    func deletePlant(at offsets: IndexSet) {
        let plantsToRemove = offsets.map { plants[$0] }
        for plant in plantsToRemove {
            removeNotification(for: plant)
        }
        plants.remove(atOffsets: offsets)
    }

    func deletePlant(plant: Plant) {
        removeNotification(for: plant)
        plants.removeAll { $0.id == plant.id }
    }

    func updatePlant(_ plant: Plant) {
        if let index = plants.firstIndex(where: { $0.id == plant.id }) {
            plants[index] = plant
            scheduleNotification(for: plant)
        }
    }

    // MARK: - Notification Logic

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            if success {
                print("Notification permission granted.")
            } else if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }

    func removeNotification(for plant: Plant) {
        let identifier = plant.id.uuidString
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        print("Removed notification for \(plant.name) with ID \(identifier)")
    }

    func scheduleNotification(for plant: Plant) {

        removeNotification(for: plant)

        guard let interval = getWateringInterval(from: plant.wateringDays) else {
            print("Could not parse watering days for \(plant.name). Not scheduling notification.")
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Time to Water \(plant.name)!"
        content.body = "Your plant in the \(plant.room) needs about \(plant.waterAmount) of water. Don't forget to check the soil first! 💧"
        content.sound = UNNotificationSound.default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: plant.id.uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification for \(plant.name): \(error.localizedDescription)")
            } else {
                print("Scheduled notification for \(plant.name) every \(plant.wateringDays).")

                UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
                     print("Total pending notifications: \(requests.count)")
                }
            }
        }
    }

    private func getWateringInterval(from daysString: String) -> TimeInterval? {
        let dayInSeconds: TimeInterval = 24 * 60 * 60 // 86400.0 seconds

        switch daysString {
        case "Every day":
            // تصحيح: يضمن أن التذكير يومي
            return dayInSeconds
        case "Every 2 days":
            return dayInSeconds * 2
        case "Every 3 days":
            return dayInSeconds * 3
        case "Once a week":
            return dayInSeconds * 7
        case "Every 10 days":
            return dayInSeconds * 10
        case "Every 2 weeks":
            return dayInSeconds * 14
        default:
            return nil
        }
    }
}

// MARK: - 2. Components (Custom Views)

struct CustomRoundedTextField: View {
    @Binding var text: String
    var title: String
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
                .font(.body)
                .padding(.leading, 16)
                .frame(width: 120, alignment: .leading)

            VStack {
                TextField("Pothos", text: $text)
                    .focused($isFocused)
                    .foregroundColor(.white)
                    .tint(.green1)
                    .font(.body)
                    .textInputAutocapitalization(.words)
                    .padding(.trailing, 16)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onTapGesture {
                isFocused = true
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.box)
        .cornerRadius(12)
        .padding(.horizontal)
    }
}


struct NewCombinedMenuItem<T: Hashable & CustomStringConvertible>: View {
    var icon: String
    var title: String
    @Binding var selection: T
    var options: [T]

    var body: some View {
        HStack {
            Label(title, systemImage: icon)
                .foregroundColor(.white)
                .frame(alignment: .leading)

            Spacer()

            Picker("", selection: $selection) {
                ForEach(options, id: \.self) { option in
                    Text(option.description)
                }
            }
            .pickerStyle(.menu)
            .accentColor(.white.opacity(0.8))
            .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}


struct CustomVerticalCombinedBox<Content1: View, Content2: View>: View {
    let item1: Content1
    let item2: Content2

    var body: some View {
        VStack(spacing: 0) {
            item1

            Divider()
                .background(Color.lightGrayDivider)
                .padding(.horizontal, 16)

            item2
        }
        .background(Color.box)
        .cornerRadius(12)
        .padding(.horizontal)
    }
}


// MARK: - 3. SetReminderView & 4. EditPlantView

struct SetReminderView: View {
    @EnvironmentObject var viewModel: MyPlantsViewModel
    @State private var plantName: String = ""
    @State private var selectedRoom: String = "Bedroom"
    @State private var selectedLight: String = "Full Sun"
    @State private var selectedWateringDays: String = "Every day"
    @State private var selectedWaterAmount: String = "20-50 ml"

    let rooms = ["Bedroom", "Living Room", "Kitchen", "Balcony", "Bathroom"]
    let lights = ["Full Sun", "Partial Sun", "Low Light"]
    let wateringDaysOptions = ["Every day", "Every 2 days", "Every 3 days", "Once a week", "Every 10 days", "Every 2 weeks"]
    let waterAmounts = ["20-50 ml", "50-100 ml", "100-200 ml", "200-300 ml"]

    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color(red: 0.1, green: 0.1, blue: 0.1).ignoresSafeArea()

            VStack(spacing: 0) {
                headerView
                    .padding(.horizontal)
                    .padding(.top, 10)

                Divider()
                    .background(Color.clear)
                    .padding(.top, 10)

                VStack(spacing: 12) {

                    CustomRoundedTextField(text: $plantName, title: "Plant Name")
                        .padding(.top, 8)

                    CustomVerticalCombinedBox(
                        item1: NewCombinedMenuItem(icon: "paperplane", title: "Room", selection: $selectedRoom, options: rooms),
                        item2: NewCombinedMenuItem(icon: "sun.max", title: "Light", selection: $selectedLight, options: lights)
                    )

                    CustomVerticalCombinedBox(
                        item1: NewCombinedMenuItem(icon: "drop", title: "Watering Days", selection: $selectedWateringDays, options: wateringDaysOptions),
                        item2: NewCombinedMenuItem(icon: "drop", title: "Water Amount", selection: $selectedWaterAmount, options: waterAmounts)
                    )

                    Spacer()
                }
            }
        }
        .presentationDetents([.height(820)])
        .presentationBackground(Color(red: 0.1, green: 0.1, blue: 0.1))
        .presentationCornerRadius(30)
    }

    var headerView: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .foregroundColor(.white)
                    .font(.title2)
                    .padding(8)
            }
            .glassEffect()

            Spacer()

            Text("Set Reminder")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Spacer()

            Button {
                // ADD PLANT & SCHEDULE NOTIFICATION
                viewModel.addPlant(
                    name: plantName,
                    room: selectedRoom,
                    light: selectedLight,
                    waterAmount: selectedWaterAmount,
                    wateringDays: selectedWateringDays
                )
                dismiss()
            } label: {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green1)
                    .font(.largeTitle)
                    .padding(8)

            }
            .glassEffect(.clear)

        }
    }
}

struct EditPlantView: View {
    @EnvironmentObject var viewModel: MyPlantsViewModel
    @Binding var plant: Plant

    @State private var editedPlant: Plant

    let rooms = ["Bedroom", "Living Room", "Kitchen", "Balcony", "Bathroom"]
    let lights = ["Full Sun", "Partial Sun", "Low Light"]
    let wateringDaysOptions = ["Every day", "Every 2 days", "Every 3 days", "Once a week", "Every 10 days", "Every 2 weeks"]
    let waterAmounts = ["20-50 ml", "50-100 ml", "100-200 ml", "200-300 ml"]

    @Environment(\.dismiss) var dismiss

    init(plant: Binding<Plant>) {
        self._plant = plant
        self._editedPlant = State(initialValue: plant.wrappedValue)
    }

    var body: some View {
        ZStack {
            Color(red: 0.1, green: 0.1, blue: 0.1).ignoresSafeArea()

            VStack(spacing: 0) {
                editHeaderView
                    .padding(.horizontal)
                    .padding(.top, 10)

                Divider()
                    .background(Color.clear)
                    .padding(.top, 10)

                VStack(spacing: 12) {

                    CustomRoundedTextField(text: $editedPlant.name, title: "Plant Name")
                        .padding(.top, 8)

                    CustomVerticalCombinedBox(
                        item1: NewCombinedMenuItem(icon: "paperplane", title: "Room", selection: $editedPlant.room, options: rooms),
                        item2: NewCombinedMenuItem(icon: "sun.max", title: "Light", selection: $editedPlant.light, options: lights)
                    )

                    CustomVerticalCombinedBox(
                        item1: NewCombinedMenuItem(icon: "drop", title: "Watering Days", selection: $editedPlant.wateringDays, options: wateringDaysOptions),
                        item2: NewCombinedMenuItem(icon: "drop", title: "Water Amount", selection: $editedPlant.waterAmount, options: waterAmounts)
                    )

                    deleteButton
                        .padding(.top, 20)

                    Spacer()
                }
            }
        }
        .presentationDetents([.height(820)])
        .presentationBackground(Color(red: 0.1, green: 0.1, blue: 0.1))
        .presentationCornerRadius(30)
    }

    var editHeaderView: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .foregroundColor(.white)
                    .font(.title2)
                    .padding(8)
            }


            Spacer()

            Text("Edit Reminder")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Spacer()

            Button {
                // UPDATE PLANT & RESCHEDULE NOTIFICATION
                plant = editedPlant
                viewModel.updatePlant(plant)
                dismiss()
            }
            label: {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green1)
                    .font(.largeTitle)
                    .padding(8)
            }

        }
    }
    //الحذف (Delete)
    var deleteButton: some View {
        Button(role: .destructive) {
            // DELETE PLANT & REMOVE NOTIFICATION
            viewModel.deletePlant(plant: plant)
            dismiss()
        } label: {
            Text("Delete Reminder")
                .fontWeight(.semibold)
                .foregroundColor(.darkRed)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.box)
                .cornerRadius(12)
        }
        .padding(.horizontal)
    }
}


// MARK: - 5. PlantRow (Row in List)

struct PlantRow: View {
    @Binding var plant: Plant
    @EnvironmentObject var viewModel: MyPlantsViewModel
    @State private var showingEditSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            HStack(spacing: 13) {
                Button {
                    viewModel.toggleCheck(plant: plant)
                } label: {
                    if plant.isChecked {
                        ZStack {
                            Image(systemName: "circle.fill")
                                .foregroundColor(.green1)
                                .imageScale(.large)

                            Image(systemName: "checkmark")
                                .foregroundColor(.white)
                                .imageScale(.medium)
                        }
                    } else {
                        Image(systemName: "circle")
                            .foregroundColor(.gray)
                            .imageScale(.large)
                    }
                }
                .buttonStyle(.plain)


                Button {
                    showingEditSheet = true
                } label: {
                    VStack(alignment: .leading) {

                        HStack(spacing: 4) {
                            Image(systemName: "paperplane")
                                .font(.caption)
                            Text("in \(plant.room)")
                                .font(.caption)
                        }
                        .foregroundColor(.gray)

                        Text(plant.name)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)

                Spacer()
            }

            HStack(spacing: 12) {

                HStack(spacing: 4) {
                    Image(systemName: "sun.max")
                        .foregroundColor(.sun)
                    Text(plant.light)
                        .foregroundColor(.sun)
                }
                .font(.subheadline)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.box)

                .cornerRadius(8)

                HStack(spacing: 4) {
                    Image(systemName: "drop")
                        .foregroundColor(.drop)

                    Text(plant.waterAmount)
                        .foregroundColor(.drop)

                }
                .font(.subheadline)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.box)
                .cornerRadius(8)
            }
            .padding(.leading, 40)

            Divider().background(Color.white.opacity(0.4))
        }
        .padding(.vertical, 8)
        .sheet(isPresented: $showingEditSheet) {
            EditPlantView(plant: $plant)
                .environmentObject(viewModel)
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - 6. Main Views (Welcome, MyPlants, ContentView)

struct WelcomeView: View {
    @Binding var showingReminderSheet: Bool
    @Binding var hasSeenWelcome: Bool

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "plant")
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
                .foregroundColor(.green1)

            Text("Start your plant journey!")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Text("Now all your plants will be in one place and we will help you take care of them :) 🌿")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.white.opacity(0.8))
                .padding(.horizontal )

            Button(action: {
                // Set the flag and open the sheet
                UserDefaults.standard.set(true, forKey: "hasSeenWelcome")
                hasSeenWelcome = true
                showingReminderSheet.toggle()
            }) {
                Text("Set Plant Reminder")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: 280, minHeight: 41)
                    .background(Color.green1)
                    .cornerRadius(25)
                    .padding(.horizontal, 43)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
    }
}

struct MyPlantsView: View {
    @EnvironmentObject var viewModel: MyPlantsViewModel

    var allPlantsChecked: Bool {
        return !viewModel.plants.isEmpty && viewModel.plants.allSatisfy { $0.isChecked }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar
                    .padding(.bottom, 15)
                    .padding(.top, 10)

                if viewModel.plants.isEmpty {
                    emptyStateView
                } else if allPlantsChecked {
                    allDoneView
                } else {
                    progressSection
                        .padding(.horizontal)
                        .padding(.bottom, 20)

                    List {
                        ForEach($viewModel.plants) { $plant in
                            PlantRow(plant: $plant)
                                .listRowBackground(Color.black)
                                .listRowSeparator(.hidden)
                        }
                        .onDelete(perform: viewModel.deletePlant)
                    }
                    .listStyle(.plain)
                    .background(Color.black)
                    .scrollIndicators(.hidden)
                }
            }
        }
    }

    var headerBar: some View {
        HStack {
            Text("My Plants")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
            Text("🌿")
                .font(.largeTitle)
            Spacer()
        }
        .padding(.horizontal)
    }

    var progressSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            let checkedCount = viewModel.plants.filter { $0.isChecked }.count
            let totalCount = viewModel.plants.count

            if totalCount > 0 {
                let progressText = checkedCount > 0 ? "\(checkedCount) of your plants feel loved today ✨" : "Your plants are waiting for a sip 💦"

                Text(progressText)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))

                ProgressView(value: viewModel.progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .green1))
                    .scaleEffect(x: 1, y: 3, anchor: .center)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
            } else {
                EmptyView()
            }
        }
    }

    var allDoneView: some View {
        VStack {
            Spacer()
            Image(systemName: "plant")
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
                .foregroundColor(.brightGreen)

            Text("All Done! 🎉")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.top, 10)

            Text("All Reminders Completed")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.white.opacity(0.6))
                .padding(.horizontal, 40)

            Spacer()
        }
    }

    var emptyStateView: some View {
        VStack {
            Spacer()
            Image(systemName: "plant")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.gray.opacity(0.7))

            Text("No Plants Yet!")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.top, 10)

            Text("Tap the '+' button below to add your first plant and start tracking its watering schedule.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.white.opacity(0.6))
                .padding(.horizontal, 40)

            Spacer()
        }
    }
}

struct ContentView: View {
    @StateObject private var viewModel = MyPlantsViewModel()
    @State private var showingReminderSheet = false
    @State private var hasSeenWelcome = UserDefaults.standard.bool(forKey: "hasSeenWelcome")

    var body: some View {
        ZStack(alignment: .bottomTrailing) {

            NavigationView {

                if !hasSeenWelcome {
                    WelcomeView(showingReminderSheet: $showingReminderSheet, hasSeenWelcome: $hasSeenWelcome)
                } else {
                    MyPlantsView()
                        .navigationBarHidden(true)
                }
            }
            .environmentObject(viewModel)
            .onAppear {
                // طلب الإذن للإشعارات
                viewModel.requestNotificationPermission()
            }

            if hasSeenWelcome {
                Button {
                    showingReminderSheet.toggle()
                }

                label: {
                    Image(systemName: "plus.circle.fill")
                        .resizable()
                        .frame(width: 55, height: 55)
                        .foregroundColor(.green1)
                        .shadow(radius: 5)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showingReminderSheet) {
            SetReminderView()
                .environmentObject(viewModel)
                .preferredColorScheme(.dark)
        }
    }
}

#Preview {
    ContentView()
}
