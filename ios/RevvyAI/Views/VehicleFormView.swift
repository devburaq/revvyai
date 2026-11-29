import SwiftUI

/// Make → popular models. "Other" is always appended in the UI, and any make
/// not listed here falls back to a free-text model field.
enum VehicleCatalog {
    static let models: [String: [String]] = [
        "Acura": ["ILX", "Integra", "MDX", "RDX", "TLX", "TSX"],
        "Alfa Romeo": ["Giulia", "Giulietta", "MiTo", "Stelvio", "Tonale"],
        "Audi": ["A1", "A3", "A4", "A5", "A6", "A7", "A8", "Q2", "Q3", "Q5", "Q7", "Q8", "TT", "e-tron"],
        "BMW": ["1 Series", "2 Series", "3 Series", "4 Series", "5 Series", "7 Series", "X1", "X2", "X3", "X4", "X5", "X6", "X7", "i4", "iX"],
        "Buick": ["Enclave", "Encore", "Envision", "LaCrosse", "Regal"],
        "Cadillac": ["ATS", "CT4", "CT5", "Escalade", "SRX", "XT4", "XT5"],
        "Chevrolet": ["Aveo", "Blazer", "Camaro", "Colorado", "Corvette", "Cruze", "Equinox", "Impala", "Malibu", "Silverado", "Spark", "Suburban", "Tahoe", "Traverse", "Trax"],
        "Chrysler": ["200", "300", "Pacifica", "Town & Country", "Voyager"],
        "Citroën": ["Berlingo", "C-Elysée", "C1", "C3", "C3 Aircross", "C4", "C4 Cactus", "C5", "C5 Aircross", "DS3"],
        "Cupra": ["Ateca", "Born", "Formentor", "Leon"],
        "Dacia": ["Dokker", "Duster", "Jogger", "Lodgy", "Logan", "Sandero", "Spring"],
        "Dodge": ["Challenger", "Charger", "Dart", "Durango", "Grand Caravan", "Journey", "Ram 1500"],
        "Fiat": ["500", "500L", "500X", "Doblo", "Egea", "Fiorino", "Linea", "Panda", "Punto", "Tipo"],
        "Ford": ["Bronco", "C-Max", "EcoSport", "Edge", "Escape", "Expedition", "Explorer", "F-150", "Fiesta", "Focus", "Fusion", "Kuga", "Mondeo", "Mustang", "Puma", "Ranger", "Tourneo Courier", "Transit"],
        "GMC": ["Acadia", "Canyon", "Sierra", "Terrain", "Yukon"],
        "Genesis": ["G70", "G80", "G90", "GV70", "GV80"],
        "Honda": ["Accord", "CR-V", "City", "Civic", "Fit", "HR-V", "Jazz", "Odyssey", "Pilot", "Ridgeline"],
        "Hyundai": ["Accent", "Bayon", "Elantra", "Getz", "i10", "i20", "i30", "Ioniq 5", "Kona", "Palisade", "Santa Fe", "Sonata", "Tucson", "Venue"],
        "Infiniti": ["Q50", "Q60", "QX50", "QX60", "QX80"],
        "Jaguar": ["E-Pace", "F-Pace", "F-Type", "XE", "XF"],
        "Jeep": ["Cherokee", "Compass", "Gladiator", "Grand Cherokee", "Renegade", "Wrangler"],
        "Kia": ["Carnival", "Ceed", "Cerato", "EV6", "Forte", "K5", "Niro", "Optima", "Picanto", "Rio", "Seltos", "Sorento", "Soul", "Sportage", "Stonic", "Telluride"],
        "Lada": ["Granta", "Niva", "Samara", "Vesta"],
        "Land Rover": ["Defender", "Discovery", "Discovery Sport", "Freelander", "Range Rover", "Range Rover Evoque", "Range Rover Sport"],
        "Lexus": ["CT", "ES", "GX", "IS", "LS", "NX", "RX", "UX"],
        "Lincoln": ["Aviator", "Corsair", "MKZ", "Nautilus", "Navigator"],
        "MG": ["3", "4", "5", "HS", "ZS"],
        "Mazda": ["2", "3", "6", "CX-3", "CX-30", "CX-5", "CX-9", "MX-5"],
        "Mercedes-Benz": ["A-Class", "B-Class", "C-Class", "CLA", "E-Class", "G-Class", "GLA", "GLB", "GLC", "GLE", "GLS", "S-Class", "Sprinter", "Vito"],
        "Mini": ["Clubman", "Cooper", "Countryman"],
        "Mitsubishi": ["ASX", "Eclipse Cross", "L200", "Lancer", "Outlander", "Pajero"],
        "Nissan": ["Altima", "Frontier", "Juke", "Leaf", "Maxima", "Micra", "Murano", "Navara", "Note", "Pathfinder", "Qashqai", "Rogue", "Sentra", "Titan", "Versa", "X-Trail"],
        "Opel": ["Adam", "Astra", "Combo", "Corsa", "Crossland", "Grandland", "Insignia", "Meriva", "Mokka", "Vectra", "Zafira"],
        "Peugeot": ["106", "2008", "206", "207", "208", "3008", "301", "307", "308", "407", "5008", "508", "Partner", "Rifter"],
        "Porsche": ["911", "Boxster", "Cayenne", "Cayman", "Macan", "Panamera", "Taycan"],
        "Ram": ["1500", "2500", "3500", "ProMaster"],
        "Renault": ["Captur", "Clio", "Duster", "Espace", "Fluence", "Kadjar", "Kangoo", "Koleos", "Laguna", "Megane", "Scenic", "Symbol", "Talisman", "Taliant", "Twingo"],
        "Saab": ["9-3", "9-5"],
        "Seat": ["Alhambra", "Arona", "Ateca", "Ibiza", "Leon", "Toledo"],
        "Skoda": ["Fabia", "Kamiq", "Karoq", "Kodiaq", "Octavia", "Rapid", "Scala", "Superb", "Yeti"],
        "Smart": ["ForFour", "ForTwo"],
        "SsangYong": ["Korando", "Musso", "Rexton", "Tivoli", "Torres"],
        "Subaru": ["Ascent", "Crosstrek", "Forester", "Impreza", "Legacy", "Outback", "WRX"],
        "Suzuki": ["Baleno", "Grand Vitara", "Jimny", "S-Cross", "Swift", "SX4", "Vitara"],
        "Tesla": ["Model 3", "Model S", "Model X", "Model Y", "Cybertruck"],
        "Toyota": ["4Runner", "Auris", "Avalon", "C-HR", "Camry", "Corolla", "Corolla Cross", "Highlander", "Hilux", "Land Cruiser", "Prius", "RAV4", "Sienna", "Supra", "Tacoma", "Tundra", "Yaris"],
        "Volkswagen": ["Amarok", "Arteon", "Atlas", "Beetle", "Bora", "Caddy", "Golf", "ID.4", "Jetta", "Passat", "Polo", "Scirocco", "T-Cross", "T-Roc", "Taigo", "Tiguan", "Touareg", "Touran", "Transporter"],
        "Volvo": ["C40", "S60", "S90", "V40", "V60", "V90", "XC40", "XC60", "XC90"],
    ]

    static let makes: [String] = models.keys.sorted() + ["Other"]
}

struct VehicleFormView: View {
    @EnvironmentObject var app: AppState
    var onDone: (Vehicle) -> Void

    @State private var year = ""
    @State private var make = ""
    @State private var model = ""
    @State private var customModel = ""
    @State private var state = ""

    private let years: [String] = (1980...2027).reversed().map(String.init)
    private let states = ["","AL","AK","AZ","AR","CA","CO","CT","DE","FL","GA","HI","ID","IL","IN",
                          "IA","KS","KY","LA","ME","MD","MA","MI","MN","MS","MO","MT","NE","NV",
                          "NH","NJ","NM","NY","NC","ND","OH","OK","OR","PA","RI","SC","SD","TN",
                          "TX","UT","VT","VA","WA","WV","WI","WY"]

    private var modelsForMake: [String] { VehicleCatalog.models[make] ?? [] }
    private var usesCustomModel: Bool { modelsForMake.isEmpty || model == "Other" }
    private var finalModel: String {
        usesCustomModel ? customModel.trimmingCharacters(in: .whitespaces) : model
    }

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
                    ForEach(VehicleCatalog.makes, id: \.self) { Text($0).tag($0) }
                }
                .onChange(of: make) { _, _ in model = ""; customModel = "" }

                if !modelsForMake.isEmpty {
                    Picker("Model", selection: $model) {
                        Text("Select").tag("")
                        ForEach(modelsForMake, id: \.self) { Text($0).tag($0) }
                        Text("Other").tag("Other")
                    }
                }
                if usesCustomModel && !make.isEmpty {
                    TextField(modelsForMake.isEmpty ? "Model (e.g. Astra)" : "Type your model", text: $customModel)
                        .textInputAutocapitalization(.words)
                }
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
                    let v = Vehicle(year: year, make: make, model: finalModel)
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
                .disabled(year.isEmpty || make.isEmpty || finalModel.isEmpty)
            }
        }
        .onAppear { state = app.usState }
        .navigationTitle("Your car")
    }
}
