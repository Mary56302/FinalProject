
import SwiftUI
import Combine

struct ContentView: View {
    
    // Pet and Study Variables
    
    @State private var petName = "Kipper"
    
    @State private var isSleeping = false
    @State private var isRunning = false
    
    @State private var remainingSeconds = 0
    @State private var totalStudySeconds = 0
    
    @State private var treats = 0
    @State private var hunger = 60
    
    // Reward milestones
    @State private var earned30MinReward = false
    @State private var earned1HourReward = false
    @State private var earned2HourReward = false
    
    // Counters
    @State private var hungerTickCount = 0
    
    private let clock = Timer.publish(
        every: 1,
        on: .main,
        in: .common
    ).autoconnect()
    
    // Main View
    
    var body: some View {
        ZStack {
            
            Color(red: 0.97, green: 0.95, blue: 0.89)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 17) {
                    
                    // App title and pet name
                    HStack {
                        
                        VStack(alignment: .leading, spacing: 5) {
                            
                            Text("Study Buddy")
                                .font(.system(size: 30, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.31, green: 0.37, blue: 0.29))
                            
                        }
                        
                        Spacer()
                        
                    }
                    
                    // Cat and Background
                    
                    ZStack(alignment: .bottom) {
                        
                        // Sky
                        Color(red: 0.72, green: 0.84, blue: 0.90)
                        
                        // Sun
                        Circle()
                            .fill(Color(red: 1.0, green: 0.84, blue: 0.48))
                            .frame(width: 65, height: 65)
                            .overlay {
                                Image(systemName: "sun.max.fill")
                                    .font(.system(size: 82))
                                    .foregroundColor(.orange.opacity(0.75))
                            }
                            .offset(x: 135, y: -175)
                        
                        // Hills
                        Ellipse()
                            .fill(Color(red: 0.64, green: 0.75, blue: 0.57))
                            .frame(width: 340, height: 120)
                            .offset(x: -50, y: 40)
                        
                        Ellipse()
                            .fill(Color(red: 0.48, green: 0.65, blue: 0.45))
                            .frame(width: 370, height: 100)
                            .offset(x: 100, y: 55)
                        
                        // Grass
                        Rectangle()
                            .fill(Color(red: 0.48, green: 0.65, blue: 0.45))
                            .frame(height: 35)
                        
                        // Cat
                        if isSleeping {
                            SleepingCatIllustration()
                                .offset(y: -10)
                        } else {
                            CatIllustration()
                                .offset(y: -15)
                        }
                    }
                    .frame(height: 270)
                    .clipShape(RoundedRectangle(cornerRadius: 25))
                    
                    // Hunger Bar
                    
                    VStack(alignment: .leading, spacing: 8) {
                        
                        HStack {
                            Text("\(petName.isEmpty ? "Your cat" : petName)'s Hunger")
                                .font(.subheadline)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            Text("\(hunger)%")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(Color(red: 0.35, green: 0.40, blue: 0.32))
                        
                        ProgressView(value: Double(hunger), total: 100)
                            .tint(Color(red: 0.75, green: 0.58, blue: 0.42))
                            .scaleEffect(x: 1, y: 2, anchor: .center)
                    }
                    
                    // Treats and Pet Buttons
                    
                    HStack(spacing: 12) {
                        
                        // Treat counter
                        HStack(spacing: 7) {
                            
                            TreatBagShape()
                                .fill(Color(red: 0.85, green: 0.72, blue: 0.53))
                                .overlay {
                                    TreatBagShape()
                                        .stroke(
                                            Color(red: 0.55, green: 0.40, blue: 0.28),
                                            lineWidth: 2
                                        )
                                }
                                .frame(width: 32, height: 38)
                            
                            Text("\(treats)")
                                .font(.title3)
                                .fontWeight(.bold)
                            
                            Text("treats")
                                .font(.subheadline)
                        }
                        .foregroundColor(Color(red: 0.35, green: 0.40, blue: 0.32))
                        
                        Spacer()
                        
                        // Feed button
                        Button {
                            feedCat()
                        } label: {
                            Text("Feed")
                                .fontWeight(.semibold)
                                .frame(width: 85, height: 43)
                                .background(Color(red: 0.75, green: 0.58, blue: 0.42))
                                .foregroundColor(.white)
                        }
                        .disabled(treats == 0 || hunger == 0)
                        .opacity(treats == 0 || hunger == 0 ? 0.5 : 1)
                        
                        // Sleep button
                        Button {
                            isSleeping.toggle()
                        } label: {
                            Text(isSleeping ? "Wake Up" : "Sleep")
                                .fontWeight(.semibold)
                                .frame(width: 85, height: 43)
                                .background(Color(red: 0.42, green: 0.54, blue: 0.39))
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Study Timer
                    
                    VStack(spacing: 12) {
                        
                        Text("STUDY TIME")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(2)
                            .foregroundColor(.secondary)
                        
                        Text(timeString)
                            .font(.system(size: 55, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .foregroundColor(Color(red: 0.29, green: 0.35, blue: 0.28))
                        
                        // Study button
                        Button {
                            isRunning.toggle()
                        } label: {
                            Label(
                                isRunning ? "Pause Studying" : "Start Studying",
                                systemImage: isRunning ? "pause.fill" : "play.fill"
                            )
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(red: 0.42, green: 0.54, blue: 0.39))
                            .foregroundColor(.white)
                        }
                    }
                    
                    // Reward Information

                    VStack(spacing: 8) {

                        Text("Study to earn treats")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.35, green: 0.40, blue: 0.32))

                        Text("30 min  +1 treat     •     1 hr  +3 treats     •     2 hrs  +5 treats")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        Text(statusMessage)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color(red: 0.42, green: 0.54, blue: 0.39))
                            .multilineTextAlignment(.center)
                            .padding(.top, 5)
                    }
                    
                    Spacer(minLength: 10)
                }
                .padding(24)
            }
        }
        .onReceive(clock) { _ in
            updateTimer()
        }
    }
    
    // Timer Display
    
    var timeString: String {
        
        let hours = totalStudySeconds / 3600
        let minutes = (totalStudySeconds % 3600) / 60
        let seconds = totalStudySeconds % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    // Status Message
    
    var statusMessage: String {
        
        if isSleeping {
            return "\(petName) is sleeping. Sweet dreams!"
        } else if hunger >= 80 {
            return "\(petName) is getting hungry!"
        } else if isRunning {
            return "Keep studying! You're earning treats."
        } else if hunger == 0 {
            return "\(petName) is full and happy!"
        } else {
            return "\(petName) is hanging out. Ready to study?"
        }
    }
    
    // Timer Functions
    
    func updateTimer() {
        
        // Study timer counts up
        if isRunning {
            
            totalStudySeconds += 1
            
            checkRewards()
        }
        
        // Hunger increases while the cat is awake
        if !isSleeping {
            
            hungerTickCount += 1
            
            // Hunger increases by 1% every 5 minutes
            if hungerTickCount >= 300 {
                hunger = min(100, hunger + 1)
                hungerTickCount = 0
            }
        }
    }
    
    // Study Rewards
    
    func checkRewards() {
        
        // 30-minute reward
        if totalStudySeconds >= 30 * 60 && !earned30MinReward {
            
            treats += 1
            earned30MinReward = true
        }
        
        // 1-hour reward
        if totalStudySeconds >= 60 * 60 && !earned1HourReward {
            
            treats += 3
            earned1HourReward = true
        }
        
        // 2-hour reward
        if totalStudySeconds >= 120 * 60 && !earned2HourReward {
            
            treats += 5
            earned2HourReward = true
        }
    }
    
    // Feed Cat
    
    func feedCat() {
        
        if treats > 0 && hunger > 0 {
            
            treats -= 1
            
            // One treat reduces hunger by 25%
            hunger = max(0, hunger - 25)
        }
    }
    
    // Reset Timer
    
    func resetTimer() {
        
        isRunning = false
        totalStudySeconds = 0
        
        // Reset study rewards for the new session
        earned30MinReward = false
        earned1HourReward = false
        earned2HourReward = false
    }
}


// Reward Card

struct RewardCard: View {
    
    var time: String
    var treats: String
    var isEarned: Bool
    
    var body: some View {
        
        VStack(spacing: 6) {
            
            Text(time)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(.secondary)
            
            Text(treats)
                .font(.system(size: 23, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.42, green: 0.54, blue: 0.39))
            
            Text("treats")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
            
            if isEarned {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(Color(red: 0.42, green: 0.54, blue: 0.39))
            } else {
                Image(systemName: "circle")
                    .foregroundColor(.gray.opacity(0.5))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            isEarned
            ? Color(red: 0.88, green: 0.92, blue: 0.83)
            : Color.white.opacity(0.65)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}


// Treat Bag Shape

struct TreatBagShape: Shape {
    
    func path(in rect: CGRect) -> Path {
        
        var path = Path()
        
        path.move(to: CGPoint(x: rect.width * 0.15, y: rect.height * 0.20))
        path.addLine(to: CGPoint(x: rect.width * 0.85, y: rect.height * 0.20))
        path.addLine(to: CGPoint(x: rect.width * 0.95, y: rect.height * 0.90))
        path.addLine(to: CGPoint(x: rect.width * 0.05, y: rect.height * 0.90))
        path.closeSubpath()
        
        return path
    }
}


// Awake Cat Illustration

struct CatIllustration: View {
    
    let furColor = Color(red: 0.88, green: 0.62, blue: 0.38)
    let noseColor = Color(red: 0.91, green: 0.55, blue: 0.53)
    
    var body: some View {
        
        ZStack {
            
            // Tail
            CatTail()
                .stroke(
                    furColor,
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .frame(width: 75, height: 60)
                .offset(x: -85, y: 15)
            
            // Back legs
            HStack(spacing: 55) {
                
                Capsule().fill(furColor)
                    .frame(width: 15, height: 42)
                
                Capsule().fill(furColor)
                    .frame(width: 15, height: 42)
            }
            .offset(x: -10, y: 65)
            
            // Body
            Ellipse()
                .fill(furColor)
                .frame(width: 135, height: 85)
                .offset(x: -10, y: 25)
            
            // Front legs
            HStack(spacing: 45) {
                
                Capsule().fill(furColor)
                    .frame(width: 15, height: 38)
                
                Capsule().fill(furColor)
                    .frame(width: 15, height: 45)
            }
            .offset(x: 15, y: 65)
            
            // Head and ears
            ZStack {
                
                // Ears
                HStack(spacing: 17) {
                    
                    Triangle()
                        .fill(furColor)
                        .frame(width: 34, height: 38)
                    
                    Triangle()
                        .fill(furColor)
                        .frame(width: 34, height: 38)
                }
                .offset(y: -40)
                
                // Face
                Circle()
                    .fill(furColor)
                    .frame(width: 85, height: 85)
                
                // Eyes
                HStack(spacing: 22) {
                    
                    Circle()
                        .fill(Color.brown)
                        .frame(width: 7, height: 7)
                    
                    Circle()
                        .fill(Color.brown)
                        .frame(width: 7, height: 7)
                }
                .offset(y: -8)
                
                // Nose
                Circle()
                    .fill(noseColor)
                    .frame(width: 9, height: 7)
                    .offset(y: 8)
            }
            .offset(x: 52, y: -15)
        }
        .frame(width: 250, height: 180)
    }
}


// Sleeping Cat Illustration

struct SleepingCatIllustration: View {
    
    let furColor = Color(red: 0.88, green: 0.62, blue: 0.38)
    let noseColor = Color(red: 0.91, green: 0.55, blue: 0.53)
    
    var body: some View {
        
        ZStack {
            
            // Curled tail
            Circle()
                .trim(from: 0.1, to: 0.9)
                .stroke(
                    furColor,
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .frame(width: 65, height: 65)
                .rotationEffect(.degrees(20))
                .offset(x: -65, y: 25)
            
            // Sleeping body
            Ellipse()
                .fill(furColor)
                .frame(width: 150, height: 80)
                .offset(x: -5, y: 30)
            
            // Paws
            HStack(spacing: 12) {
                
                Capsule()
                    .fill(furColor)
                    .frame(width: 30, height: 16)
                
                Capsule()
                    .fill(furColor)
                    .frame(width: 30, height: 16)
            }
            .offset(x: 15, y: 65)
            
            // Sleeping head
            ZStack {
                
                // Ears
                HStack(spacing: 17) {
                    
                    Triangle()
                        .fill(furColor)
                        .frame(width: 30, height: 34)
                    
                    Triangle()
                        .fill(furColor)
                        .frame(width: 30, height: 34)
                }
                .offset(y: -30)
                
                // Head
                Circle()
                    .fill(furColor)
                    .frame(width: 78, height: 78)
                
                // Closed eyes
                HStack(spacing: 18) {
                    
                    Text("⌣")
                    Text("⌣")
                }
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.brown)
                .offset(y: -2)
                
                // Nose
                Circle()
                    .fill(noseColor)
                    .frame(width: 8, height: 7)
                    .offset(y: 12)
            }
            .offset(x: 65, y: 15)
            
            // Sleep symbols
            Text("Z z")
                .font(.system(size: 25, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .offset(x: 105, y: -65)
        }
        .frame(width: 250, height: 180)
    }
}


// Custom Shapes

struct Triangle: Shape {
    
    func path(in rect: CGRect) -> Path {
        
        var path = Path()
        
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        
        return path
    }
}


struct CatTail: Shape {
    
    func path(in rect: CGRect) -> Path {
        
        var path = Path()
        
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY))
        
        path.addCurve(
            to: CGPoint(x: rect.minX + 10, y: rect.midY),
            control1: CGPoint(x: rect.maxX - 15, y: rect.minY),
            control2: CGPoint(x: rect.minX - 10, y: rect.minY)
        )
        
        path.addCurve(
            to: CGPoint(x: rect.minX + 35, y: rect.minY + 5),
            control1: CGPoint(x: rect.minX + 35, y: rect.maxY),
            control2: CGPoint(x: rect.minX + 40, y: rect.minY - 10)
        )
        
        return path
    }
}


#Preview {
    ContentView()
}

