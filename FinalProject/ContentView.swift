
import Combine
import SwiftUI

// **App Models

// PHASE 2 ENHANCEMENT: Expanded the original single-cat app to support
// four selectable pets: a cat, dog, sheep, and horse.
// Each pet has its own default name, treat, and standing and sleeping illustrations.

enum PetType: String, CaseIterable, Identifiable {
    case cat
    case dog
    case sheep
    case horse

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cat: return "Cat"
        case .dog: return "Dog"
        case .sheep: return "Sheep"
        case .horse: return "Horse"
        }
    }

    var defaultName: String {
        switch self {
        case .cat: return "Gilbert"
        case .dog: return "Kipper"
        case .sheep: return "Daisy"
        case .horse: return "Maple"
        }
    }

    var treatName: String {
        switch self {
        case .cat: return "Fish"
        case .dog: return "Dog Treat"
        case .sheep: return "Apples"
        case .horse: return "Carrots"
        }
    }

    // PHASE 2 ENHANCEMENT: Used SF Symbols to display a treat
    // that corresponds with the currently selected pet.
    var treatSymbol: String {
        switch self {
        case .cat: return "fish.fill"
        case .dog: return "dog.circle.fill"
        case .sheep: return "apple.logo"
        case .horse: return "carrot.fill"
        }
    }

    var standingImage: String {
        switch self {
        case .cat: return "cat1"
        case .dog: return "dog1"
        case .sheep: return "sheep1"
        case .horse: return "horse1"
        }
    }

    var sleepingImage: String {
        switch self {
        case .cat: return "cat2"
        case .dog: return "dog2"
        case .sheep: return "sheep2"
        case .horse: return "horse2"
        }
    }
}

// PHASE 2 ENHANCEMENT: Added three selectable background scenes.
// Each scene is connected to a custom image asset that can be changed
// through the Pets & Scenes screen.
// Background Illustrations by Public domain vectors on Unsplash
enum SceneType: String, CaseIterable, Identifiable {
    case daytime = "Daytime"
    case nighttime = "Nighttime"
    case winter = "Snowy Night"

    var id: String { rawValue }

    var backgroundImage: String {
        switch self {
        case .daytime: return "daytime"
        case .nighttime: return "night"
        case .winter: return "snow"
        }
    }
}

// PHASE 2 ENHANCEMENT: Added two navigation options to separate
// the main study screen from pet and scene customization.
enum AppTab {
    case home
    case collection
}

// ** - Main App View

struct ContentView: View {

    // PHASE 2 - AI ASSISTANCE: ChatGPT  helped me implement
    // persistent app data using @AppStorage.
    // I learned that @AppStorage saves values in UserDefaults, allowing
    // information such as pet selections, treats, hunger, and lifetime
    // study time to remain available after the app is closed and reopened.
    //

    @AppStorage("petName") private var petName = "Kipper"
    @AppStorage("selectedPet") private var selectedPetRaw = PetType.cat.rawValue
    @AppStorage("selectedScene") private var selectedSceneRaw = SceneType.daytime.rawValue
    @AppStorage("savedTreats") private var treats = 0
    @AppStorage("hungerunger") private var hunger = 60
    @AppStorage("lifetimeStudySeconds") private var lifetimeStudySeconds = 0

    // Session time and reward milestones reset when a new session begins.
    // The lifetime total and saved pet information remain persistent.
    @State private var sessionStudySeconds = 0
    @State private var isRunning = false
    @State private var isSleeping = false
    @State private var hungerTickCount = 0
    @State private var earned30MinReward = false
    @State private var earned1HourReward = false
    @State private var earned2HourReward = false
    @State private var selectedTab: AppTab = .home
    @State private var isAnimating = false

    private let clock = Timer.publish(
        every: 1,
        on: .main,
        in: .common
    ).autoconnect()

    private var selectedPet: PetType {
        PetType(rawValue: selectedPetRaw) ?? .cat
    }

    private var selectedScene: SceneType {
        SceneType(rawValue: selectedSceneRaw) ?? .daytime
    }

    var body: some View {
        ZStack {
            Color(red: 0.97, green: 0.95, blue: 0.89)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case .home:
                        homeScreen
                    case .collection:
                        collectionScreen
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                bottomNavigation
            }
        }
        .onReceive(clock) { _ in
            updateTimer()
        }
    }

    // ** Home Screen

    // PHASE 2 ENHANCEMENT: Redesigned the original Phase 1 home screen
    // to accommodate multiple pets, backgrounds, and additional
    // customization features while keeping the study timer and pet-care
    // functionality from the original app.

    private var homeScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 19) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Study Buddy")
                            .font(.system(size: 29, weight: .bold, design: .rounded))
                            .foregroundColor(inkColor)
                    }

                    Spacer()
                }

                // PHASE 2 ENHANCEMENT: Displays the selected background
                // and the corresponding standing/sleeping pet illustration.
                PixelSceneView(scene: selectedScene)
                    .frame(height: 260)
                    .overlay {
                        ZStack {
                            PetSpriteView(
                                pet: selectedPet,
                                sleeping: isSleeping,
                                animated: isAnimating
                            )
                            .frame(width: 190, height: 165)
                            .offset(y: 100)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                // PHASE 1 FEATURE: Retained the original hunger percentage
                // and ProgressView. The hunger value continues to update
                // over time and can be changed by feeding the pet.

                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text("\(displayPetName)'s hunger")
                            .font(.system(size: 14, weight: .bold, design: .rounded))

                        Spacer()

                        Text("\(hunger)%")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .monospacedDigit()
                    }
                    .foregroundColor(inkColor)

                    ProgressView(value: Double(hunger), total: 100)
                        .tint(earthColor)
                        .scaleEffect(x: 1, y: 2.2, anchor: .center)
                }

                // PHASE 2 EXPANSION:
                // Retained the original feeding and sleeping controls.
                // Expanded the treat counter so its icon and label change
                // depending on the selected pet.

                HStack(spacing: 12) {
                    TreatCounter(pet: selectedPet, count: treats)

                    Spacer()

                    Button(action: feedPet) {
                        Text("Feed")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .frame(width: 82, height: 42)
                            .background(earthColor)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 7))
                    }
                    .disabled(treats == 0 || hunger == 0)
                    .opacity(treats == 0 || hunger == 0 ? 0.45 : 1)

                    Button {
                        isSleeping.toggle()
                    } label: {
                        Text(isSleeping ? "Wake up" : "Sleep")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .frame(width: 88, height: 42)
                            .background(leafColor)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 7))
                    }
                }

                // PHASE 2 ENHANCEMENT:
                // Retained the original count-up study timer and
                // start/pause functionality.
                // Added a reset button and lifetime study tracking.

                VStack(spacing: 11) {
                    Text("STUDY TIME")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .tracking(2.2)
                        .foregroundColor(softInk)

                    Text(timeString(sessionStudySeconds))
                        .font(.system(size: 48, weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(inkColor)

                    HStack(spacing: 10) {
                        Button {
                            isRunning.toggle()
                        } label: {
                            Label(
                                isRunning ? "Pause" : "Start studying",
                                systemImage: isRunning ? "pause.fill" : "play.fill"
                            )
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .frame(height: 47)
                            .background(leafColor)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 7))
                        }

                        Button(action: resetSession) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 16, weight: .bold))
                                .frame(width: 48, height: 47)
                                .background(Color.white.opacity(0.8))
                                .foregroundColor(inkColor)
                                .clipShape(RoundedRectangle(cornerRadius: 7))
                        }
                        .accessibilityLabel("Reset study session")
                    }

                    Text(statusMessage)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(leafColor)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 2)

                // PHASE 2 ENHANCEMENT: Redesigned the original reward
                // information section with a clearer text hierarchy
                // and individual reward rows. The original 30-minute,
                // 1-hour, and 2-hour reward milestones remain.

                VStack(alignment: .leading, spacing: 15) {
                    Text("How it works")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(inkColor)

                    VStack(alignment: .leading, spacing: 11) {
                        Text("Study to earn treats")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(inkColor)

                        rewardRow(
                            time: "30 minutes",
                            reward: "+1 treat"
                        )

                        rewardRow(
                            time: "1 hour",
                            reward: "+3 additional treats"
                        )

                        rewardRow(
                            time: "2 hours",
                            reward: "+5 additional treats"
                        )
                    }

                    Rectangle()
                        .fill(inkColor.opacity(0.12))
                        .frame(height: 1)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Keep your pet happy")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(inkColor)

                        Text("Use earned treats to feed your pet and keep its hunger up. Your pet's hunger decreases over time, so remember to check in!")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(softInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Text("Total time studying: \(timeString(lifetimeStudySeconds))")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(softInk)
                        .padding(.top, 3)
                }
                .padding(.top, 4)
                .padding(.bottom, 18)
            }
            .padding(.horizontal, 22)
            .padding(.top, 20)
        }
    }

    // ** Pets and Scenes Screen

    // PHASE 2 ENHANCEMENT: Created a separate customization screen.
    // Users can select from four pets, change their pet's name, and choose
    // from three background scenes. These options update the home screen.

    private var collectionScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Pets & Scenes")
                        .font(.system(size: 29, weight: .bold, design: .rounded))
                        .foregroundColor(inkColor)

                    Text("Choose a study companion and their world.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(softInk)
                }

                Text("YOUR PET")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(2)
                    .foregroundColor(softInk)

                // Displays the four available pets in a two-column grid.
                // Selecting a pet updates the selected pet and its default name.

                LazyVGrid(
                    columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                    ],
                    spacing: 12
                ) {
                    ForEach(PetType.allCases) { pet in
                        Button {
                            selectedPetRaw = pet.rawValue
                            petName = pet.defaultName
                        } label: {
                            VStack(spacing: 7) {
                                PetSpriteView(
                                    pet: pet,
                                    sleeping: false,
                                    animated: false
                                )
                                .frame(height: 150)
                                .scaleEffect(1.3)
                                .frame(maxWidth: .infinity)

                                Text(pet.rawValue)
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(inkColor)

                                Text("Treat: \(pet.treatName)")
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundColor(softInk)
                            }
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(
                                selectedPet == pet
                                    ? Color(red: 0.88, green: 0.91, blue: 0.82)
                                    : Color.white.opacity(0.55)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(
                                        selectedPet == pet ? leafColor : Color.clear,
                                        lineWidth: 2
                                    )
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }

                // PHASE 2 ENHANCEMENT: Added a TextField so users can
                // personalize their pet's name instead of only using
                // the default name.
                VStack(alignment: .leading, spacing: 7) {
                    Text("Pet name")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(inkColor)

                    HStack(spacing: 10) {
                        TextField("Enter pet name", text: $petName)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(inkColor)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()

                        Image(systemName: "pencil")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(softInk)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 11)
                    .background(Color.white.opacity(0.65))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(inkColor.opacity(0.12), lineWidth: 1)
                    }
                }
                .padding(.vertical, 4)

                Rectangle()
                    .fill(inkColor.opacity(0.12))
                    .frame(height: 1)

                Text("CHOOSE A SCENE")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(2)
                    .foregroundColor(softInk)

                // PHASE 2 ENHANCEMENT: Added selectable background
                // illustrations. The selected scene is saved and displayed
                // on the home screen.

                VStack(spacing: 12) {
                    ForEach(SceneType.allCases) { scene in
                        Button {
                            selectedSceneRaw = scene.rawValue
                        } label: {
                            HStack(spacing: 13) {
                                PixelSceneView(scene: scene)
                                    .frame(width: 112, height: 76)
                                    .clipShape(RoundedRectangle(cornerRadius: 5))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(scene.rawValue)
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                        .foregroundColor(inkColor)
                                }

                                Spacer()

                                Image(
                                    systemName: selectedScene == scene
                                        ? "checkmark.circle.fill"
                                        : "circle"
                                )
                                .font(.system(size: 20))
                                .foregroundColor(
                                    selectedScene == scene
                                        ? leafColor
                                        : softInk.opacity(0.5)
                                )
                            }
                            .padding(9)
                            .background(
                                selectedScene == scene
                                    ? Color(red: 0.88, green: 0.91, blue: 0.82)
                                    : Color.white.opacity(0.45)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.bottom, 22)
            }
            .padding(.horizontal, 22)
            .padding(.top, 20)
        }
    }

    // ** Bottom Navigation

    // PHASE 2 - added custom two-tab navigation.

    private var bottomNavigation: some View {
        HStack(spacing: 0) {
            tabButton(title: "Home", symbol: "house.fill", tab: .home)
            tabButton(title: "Pets & Scenes", symbol: "pawprint.fill", tab: .collection)
        }
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(Color(red: 0.94, green: 0.91, blue: 0.83))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(inkColor.opacity(0.12))
                .frame(height: 1)
        }
    }

    private func tabButton(
        title: String,
        symbol: String,
        tab: AppTab
    ) -> some View {
        Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .semibold))

                Text(title)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
            }
            .foregroundColor(selectedTab == tab ? leafColor : softInk)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Timer and Pet Functions

    // PHASE 1 FEATURE / PHASE 2 ENHANCEMENT:
    // Retained the original timer and hunger functionality.
    // Added lifetime study tracking so the app can keep a cumulative
    // total of study time across multiple sessions and app launches.
    //
    // AI ASSISTANCE: ChatGPT helped implement the lifetime
    // study-time calculation and connect it to @AppStorage.
    // I learned that the session timer and lifetime timer can be
    // incremented together while storing their values separately.

    private func updateTimer() {
        if isRunning {
            sessionStudySeconds += 1
            lifetimeStudySeconds += 1
            checkRewards()
        }

        // The original hunger system increases hunger by
        // 1% every 300 seconds while the pet is awake.
        // carried over from the phase 1 app.

        if !isSleeping {
            hungerTickCount += 1

            if hungerTickCount >= 300 {
                hunger = min(100, hunger + 1)
                hungerTickCount = 0
            }
        }

        // PHASE 2 - AI ASSISTANCE: ChatGPT helped connect the
        // pet's awake and sleeping states to its animation behavior.
        // The animation is enabled while the pet is awake and disabled
        // when the pet is sleeping.

        if !isSleeping && !isAnimating {
            withAnimation(
                .easeInOut(duration: 1.8).repeatForever(autoreverses: true)
            ) {
                isAnimating = true
            }
        }

        if isSleeping {
            isAnimating = false
        }
    }

    // Retained the original reward milestone system.
    // The app awards treats after 30 minutes, 1 hour, and 2 hours of
    // studying. Boolean values prevent each reward from being earned
    // more than once during a session.

    private func checkRewards() {
        if sessionStudySeconds >= 30 * 60 && !earned30MinReward {
            treats += 1
            earned30MinReward = true
        }

        if sessionStudySeconds >= 60 * 60 && !earned1HourReward {
            treats += 3
            earned1HourReward = true
        }

        if sessionStudySeconds >= 120 * 60 && !earned2HourReward {
            treats += 5
            earned2HourReward = true
        }
    }

    // Retained the original feeding functionality.
    // Each treat lowers hunger by 25%, and the guard statement prevents
    // feeding when the pet has no treats or is already at zero hunger.

    private func feedPet() {
        guard treats > 0, hunger > 0 else { return }

        treats -= 1
        hunger = max(0, hunger - 25)
    }

    // PHASE 2 - AI ASSISTANCE: ChatGPT helped adapt the original
    // Phase 1 timer reset into a session-only reset.
    // The current session and reward milestones are cleared, while
    // lifetime study time, saved treats, and hunger remain unchanged.
    // I learned how separating session state from persistent app data
    // allows the user to reset a session without losing overall progress.

    private func resetSession() {
        isRunning = false
        sessionStudySeconds = 0
        earned30MinReward = false
        earned1HourReward = false
        earned2HourReward = false
    }

    // ** Display Helpers

    // PHASE 2 ENHANCEMENT: Displays the user's custom pet name.
    // If the name field is empty, the pet's default name is used.

    private var displayPetName: String {
        petName.isEmpty ? selectedPet.defaultName : petName
    }

    // PHASE 1 FEATURE: Retained the original time-formatting function.
    // Converts seconds into a readable minutes-and-seconds or
    // hours-minutes-and-seconds display.

    private func timeString(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let remaining = seconds % 60

        if hours > 0 {
            return String(
                format: "%02d:%02d:%02d",
                hours,
                minutes,
                remaining
            )
        }

        return String(format: "%02d:%02d", minutes, remaining)
    }

    // PHASE 2 EXPANSION: Retained the original
    // status messages and adapted them to work with multiple pets
    // and their customizable names.

    private var statusMessage: String {
        if isSleeping {
            return "\(displayPetName) is sleeping. Sweet dreams!"
        } else if hunger == 0 {
            return "\(displayPetName) is full and happy!"
        } else if hunger >= 80 {
            return "\(displayPetName) is getting hungry!"
        } else if isRunning {
            return "Keep studying! You're earning \(selectedPet.treatName)."
        } else {
            return "\(displayPetName) is hanging out. Ready to study?"
        }
    }

    // PHASE 2 ENHANCEMENT: Created a reusable function for displaying
    // study reward milestones. Each row accepts a time and reward amount,
    // allowing the same layout to be used for all three milestones.

    private func rewardRow(
        time: String,
        reward: String
    ) -> some View {
        HStack(spacing: 8) {
            Text(time)
                .foregroundColor(softInk)

            Spacer()

            Text(reward)
                .fontWeight(.semibold)
                .foregroundColor(leafColor)
        }
        .font(.system(size: 13, weight: .medium, design: .rounded))
    }

    // MARK: App Colors

    private var inkColor: Color {
        Color(red: 0.27, green: 0.32, blue: 0.27)
    }

    private var softInk: Color {
        Color(red: 0.48, green: 0.49, blue: 0.43)
    }

    private var leafColor: Color {
        Color(red: 0.39, green: 0.52, blue: 0.36)
    }

    private var earthColor: Color {
        Color(red: 0.72, green: 0.53, blue: 0.37)
    }
}

// ** - Illustrated Pet Graphics

// PHASE 2 - AI IMAGE GENERATION: Generated the four custom animal
// illustrations using ChatGPT.
// I chose this approach because I could not find four animals in a
// consistent visual style with both standing and sleeping versions.
// I selected the animals and incorporated the illustrations into
// the app's Assets folder.
//
// PHASE 2 - AI ASSISTANCE: ChatGPT helped implement the
// SwiftUI animation that makes the animals walk back and forth.
// I learned how @State tracks the animal's position and direction,
// while animation modifiers move and flip the illustration.

struct PetSpriteView: View {
    let pet: PetType
    let sleeping: Bool
    let animated: Bool

    // Tracks the animal's walking state, facing direction, and horizontal position.
    @State private var isWalking = false
    @State private var facingRight = true
    @State private var walkingOffset: CGFloat = 0

    var body: some View {
        Image(sleeping ? pet.sleepingImage : pet.standingImage)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Flips the illustration horizontally so the animal faces the
            // direction it is traveling. Sleeping illustrations remain unchanged.
            // Right = flipped; left = original illustration.
            .scaleEffect(
                x: sleeping ? 1 : (facingRight ? -1 : 1),
                y: 1
            )

            // Moves the animal forward from its current position.
            .offset(
                x: walkingOffset,
                y: isWalking ? -2 : 0
            )
            .animation(
                .easeInOut(duration: 1.5),
                value: walkingOffset
            )
            .animation(
                .easeInOut(duration: 0.3),
                value: facingRight
            )
            .accessibilityLabel(
                sleeping
                    ? "Sleeping \(pet.rawValue.lowercased())"
                    : pet.rawValue
            )

            // PHASE 2 - AI-ASSISTED ANIMATION LOGIC:
            // Uses randomized idle and walking intervals to create more natural movement.
            // The animal pauses, turns around, walks a short distance, and pauses again.
            // Task.sleep creates the pauses, while withAnimation moves the illustration.
            // The task stops when animation is disabled or the animal is sleeping.
            .task(id: "\(pet.rawValue)-\(animated)-\(sleeping)") {
                guard animated && !sleeping else {
                    isWalking = false
                    return
                }

                while !Task.isCancelled {
                    // Stay idle for a random interval.
                    let idleTime = Double.random(in: 2.0...5.0)

                    try? await Task.sleep(
                        nanoseconds: UInt64(idleTime * 1_000_000_000)
                    )

                    guard !Task.isCancelled, animated, !sleeping else {
                        break
                    }

                    // Turn around while standing still.
                    facingRight.toggle()

                    // Choose a short walking distance.
                    let distance = CGFloat.random(in: 12...24)

                    var nextPosition = walkingOffset
                        + (facingRight ? distance : -distance)

                    // Turn around if approaching either edge.
                    if nextPosition > 35 || nextPosition < -35 {
                        facingRight.toggle()

                        nextPosition = walkingOffset
                            + (facingRight ? distance : -distance)
                    }

                    // Walk forward in the direction the animal faces.
                    isWalking = true

                    withAnimation(.easeInOut(duration: 1.5)) {
                        walkingOffset = nextPosition
                    }

                    let walkingTime = Double.random(in: 1.0...2.0)

                    try? await Task.sleep(
                        nanoseconds: UInt64(walkingTime * 1_000_000_000)
                    )

                    guard !Task.isCancelled else {
                        break
                    }

                    // Stop and return to idle.
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isWalking = false
                    }
                }

                isWalking = false
            }
    }
}

// ** - Treat Counter

// PHASE 2 ENHANCEMENT: Created a reusable treat counter that displays
// the correct icon, treat name, and amount for the selected pet.
// This replaces the original single treat-bag graphic from Phase 1.

struct TreatCounter: View {
    let pet: PetType
    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: pet.treatSymbol)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(Color(red: 0.68, green: 0.48, blue: 0.31))

            VStack(alignment: .leading, spacing: 1) {
                Text("\(count)")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.27, green: 0.32, blue: 0.27))

                Text(pet.treatName)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.48, green: 0.49, blue: 0.43))
            }
        }
    }
}

// ** - Scene Backgrounds

// PHASE 2 ENHANCEMENT: Incorporated custom background illustrations
// into the app and connected them to the selectable scene options.
// GeometryReader adjusts the background image to fit its available space.
//
// Background illustration attribution:
// Background Illustrations by Public domain vectors on Unsplash:
// Artist: https://unsplash.com/@publicdomainvectors/illustrations

struct PixelSceneView: View {
    let scene: SceneType

    var body: some View {
        GeometryReader { geometry in
            Image(scene.backgroundImage)
                .resizable()
                .scaledToFill()
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height,
                    alignment: scene == .nighttime ? .bottom : .center
                ) // CHANGED: Shows more of the nighttime image's foreground.
                .clipped()
                .accessibilityLabel(scene.rawValue)
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}

