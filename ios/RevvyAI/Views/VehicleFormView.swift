import SwiftUI

struct VehicleFormView: View {
    @EnvironmentObject var app: AppState
    var onDone: (Vehicle) -> Void

    @State private var year = ""
    @State private var make = ""
    @State private var model = ""
    @State private var state = ""

    private let years: [String] = (1990...2027).reversed().map(String.init)
    private let makes = ["Toyota","Honda","Ford","Chevrolet","Nissan","Jeep","Hyundai","Kia",
                         "Subaru","BMW","Mercedes-Benz","Volkswagen","Audi","Lexus","Mazda",
                         "Dodge","Ram","GMC","Tesla","Volvo","Other"]
    private let states = ["","AL","AK","AZ","AR","CA","CO","CT","DE","FL","GA","HI","ID","IL","IN",
                          "IA","KS","KY","LA","ME","MD","MA","MI","MN","MS","MO","MT","NE","NV",
                          "NH","NJ","NM","NY","NC","ND","OH","OK","OR","PA","RI","SC","SD","TN",
                          "TX","UT","VT","VA","WA","WV","WI","WY"]

    var body: some View {
        Form {
            if !app.vehicles.isEmpty {
                Section("Your garage") {
                    ForEach(app.vehicles) { v in
                        Button {
                            onDone(v)
                        } label: {
                            Label(v.display, systemImage: "car.fill")
                        }
                    }
                }
            }
            Section("Vehicle") {
                Picker("Year", selection: $year) {
                    Text("Select").tag("")
                    ForEach(years, id: \.self) { Text($0).tag($0) }
                }
                Picker("Make", selection: $make) {
                    Text("Select").tag("")
                    ForEach(makes, id: \.self) { Text($0).tag($0) }
                }
                TextField("Model (e.g. Camry)", text: $model)
                    .textInputAutocapitalization(.words)
            }
            Section("Your state (for repair prices)") {
                Picker("State", selection: $state) {
                    ForEach(states, id: \.self) { s in
                        Text(s.isEmpty ? "Prefer not to say" : s).tag(s)
                    }
                }
            }
            Section {
                Button {
                    let v = Vehicle(year: year, make: make, model: model)
                    if !app.vehicles.contains(where: { $0.display == v.display }) {
                        app.vehicles.append(v)
                    }
                    if !state.isEmpty { app.usState = state }
                    onDone(v)
                } label: {
                    Text("Analyze the noise")
                        .font(.headline).frame(maxWidth: .infinity)
                }
                .listRowBackground(Color.orange)
                .foregroundStyle(.black)
                .disabled(year.isEmpty || make.isEmpty || model.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear { state = app.usState }
        .navigationTitle("Your car")
    }
}
