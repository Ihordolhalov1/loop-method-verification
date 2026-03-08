import SwiftUI

struct ContentView: View {
    @State private var ordered: Bool = true               // true = ordered, false = shuffled
    @State private var simulationCountString: String = "10"  // number of simulations
    @State private var successCount: Int = 0
    @State private var probability: Double = 0.0
    @State private var simulationNumber: Int = 0

    var body: some View {
        VStack(spacing: 20) {
            
            // Toggle для выбора порядка заключённых
            Toggle(isOn: $ordered) {
                Text("Ordered Prisoners")
                    .font(.headline)
            }
            .padding(.horizontal)
            
            // Поле ввода для количества симуляций
            HStack {
                Text("Number of Simulations:")
                TextField("Enter number", text: $simulationCountString)
                    .keyboardType(.numberPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 100)
            }
            .padding(.horizontal)
            
            // Кнопка запуска симуляции
            Button(action: {
                guard let count = Int(simulationCountString), count > 0 else { return }
                successCount = 0
                simulationNumber = 0
                probability = 0.0
                
                // Запускаем симуляции в фоновом потоке
                DispatchQueue.global(qos: .userInitiated).async {
                    for i in 1...count {
                        simulationNumber = i
                        print("------------SIMULATION NUMBER \(simulationNumber) STARTED------------")

                        let result = RunSimulation(ordered: ordered)
                        if result { successCount += 1 }
                        
                        // обновляем probability
                        probability = Double(successCount) / Double(i)
                    }
                }
                
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "play.fill")
                        .font(.title2)
                    
                    Text("Run Simulation")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.vertical, 14)
                .padding(.horizontal, 30)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [.blue, .green]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
                .shadow(color: .blue.opacity(0.4), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            
            Text("Simulations run: \(simulationNumber)")
            Text("Successful simulations: \(successCount)")
            Text(String(format: "Probability of success: %.4f", probability))
            
        }
        .padding()
    }
}

// Твои функции остаются такими же, просто не меняем
func CreateBoxes() -> [Int] {
    let arr: [Int] = Array(1...100).shuffled()
    for i in 1...100 { print("box \(i) = \(arr[i-1])") }
    return arr
}

func CreateLoop(PrisonerNumber: Int, boxes: [Int]) -> Bool {
    var currentIndex = PrisonerNumber - 1
    var chain = ""
    print("Prisoner's number: \(PrisonerNumber)")
    
    for i in 1...50 {
        let value = boxes[currentIndex]
        chain += chain.isEmpty ? "\(value)" : " -> \(value)"
        if value == PrisonerNumber {
            print("Success! Found on step \(i)")
            print("Chain: \(chain)\n")
            return true
        }
        currentIndex = value - 1
    }
    
    print("UNSUCCESSFUL!")
    print("Chain: \(chain)\n")
    return false
}

func RunSimulation(ordered: Bool) -> Bool {
    let Prisoners: [Int] = ordered ? Array(1...100) : Array(1...100).shuffled()
    let boxes = CreateBoxes()
    
    for prisoner in Prisoners {
        if !CreateLoop(PrisonerNumber: prisoner, boxes: boxes) {
            print("Prisoner \(prisoner) did not successfully complete the loop.")
            return false
        }
    }
    
    print("SIMULATION SUCCESSFUL ✅")
    return true
}

#Preview {
    ContentView()
}
