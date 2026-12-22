import SwiftUI

struct SaltDiscoveryInvitation: View {
    @Environment(\.pinch) private var p
    @Environment(UIState.self) private var ui
    @AppStorage("saltDiscovery.invitationDismissed") private var dismissed = false
    var body: some View {
        if !dismissed {
            HStack(spacing: 12) {
                Button { ui.discoveryOpen = true } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "sparkles").font(.title2).foregroundStyle(p.brand)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("The Salt Discovery").font(.headline)
                            Text("Five little discoveries. A fresh perspective.").font(.subheadline).foregroundStyle(p.ink2)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "arrow.up.right").foregroundStyle(p.brand)
                    }.foregroundStyle(p.ink).padding(.vertical, 16)
                }.buttonStyle(.plain).accessibilityIdentifier("discovery.open")
                Button { dismissed = true } label: {
                    Image(systemName: "xmark").frame(width: 44, height: 44)
                }.accessibilityLabel("Dismiss discovery invitation").foregroundStyle(p.ink2)
            }.padding(.leading, 16).background(p.card, in: RoundedRectangle(cornerRadius: 24))
        }
    }
}

struct SaltDiscoveryScreen: View {
    @Environment(\.pinch) private var p
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("saltDiscovery.progress.v1") private var saved = Data()
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected: SaltDiscoveryStep?
    @State private var appeared = false
    private var progress: SaltDiscoveryProgress { .decode(saved) }
    private var motion: Animation? { reduceMotion ? .easeOut(duration: 0.15) : .spring(response: 0.5, dampingFraction: 0.82) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        if !typeSize.isAccessibilitySize {
                            Text("A LITTLE CURIOSITY, A NEW PERSPECTIVE").font(.caption.weight(.bold)).tracking(1.5).foregroundStyle(p.brand)
                        }
                        Text(progress.isComplete ? "Look what you discovered." : "The Salt\nDiscovery").font(typeSize.isAccessibilitySize ? .title2.weight(.bold) : .largeTitle.weight(.bold)).fixedSize(horizontal: false, vertical: true)
                        Text(typeSize.isAccessibilitySize ? "Explore five food-label discoveries." : (progress.isComplete ? "Five discoveries, gathered by you. Keep exploring at your own pace." : "Turn everyday labels into little moments of understanding. Pinch is coming along."))
                            .font(.body).foregroundStyle(p.ink2)
                    }
                    if !typeSize.isAccessibilitySize {
                        DiscoveryScene(completed: progress.completed)
                            .frame(height: 260).accessibilityElement(children: .ignore)
                            .accessibilityLabel("Pinch’s discovery collection. \(progress.completed.count) of five objects collected.")
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        if typeSize.isAccessibilitySize {
                            Text("\(progress.completed.count) of 5 discoveries collected").font(.headline)
                        } else {
                            HStack {
                                Text(progress.isComplete ? "YOUR COLLECTION IS COMPLETE" : "YOUR DISCOVERY COLLECTION").font(.caption.weight(.bold)).tracking(1)
                                Spacer()
                                Text("\(progress.completed.count) / 5").monospacedDigit().font(.headline)
                            }
                        }
                        ProgressView(value: Double(progress.completed.count), total: 5).tint(p.brand)
                            .accessibilityLabel("Discovery progress")
                    }
                    ForEach(SaltDiscoveryStep.allCases) { step in
                        Button { selected = step } label: {
                            HStack(spacing: 16) {
                                Image(systemName: progress.completed.contains(step) ? "checkmark" : step.symbol)
                                    .font(.title3.weight(.semibold)).frame(width: 50, height: 50)
                                    .background(p.brandSoft, in: RoundedRectangle(cornerRadius: 17)).foregroundStyle(p.brand)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(step.title).font(.headline)
                                    Text(progress.completed.contains(step) ? "Collected · explore again" : subtitle(step)).font(.subheadline).foregroundStyle(p.ink2)
                                }
                                Spacer(minLength: 4)
                                Image(systemName: "chevron.right").font(.caption.weight(.bold))
                            }.foregroundStyle(p.ink).padding(18).background(p.card, in: RoundedRectangle(cornerRadius: 25))
                        }.buttonStyle(DiscoveryPressStyle()).accessibilityIdentifier("discovery.\(step.id)")
                    }
                    Text("A self-paced discovery collection. Your inputs stay on this device and do not change your food log or sodium goal.")
                        .font(.footnote).foregroundStyle(p.ink2).padding(.bottom, 20)
                }.padding(24).foregroundStyle(p.ink)
                    .opacity(appeared ? 1 : 0).offset(y: appeared || reduceMotion ? 0 : 14)
            }.background(p.bg).navigationTitle("Discover").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
                }
                .onAppear { withAnimation(motion) { appeared = true } }
                .sheet(item: $selected) { step in
                    SaltDiscoveryActivity(step: step, saved: $saved).environment(\.pinch, p)
                }
                .animation(motion, value: progress.completed.count)
        }.tint(p.brand)
    }
    private func subtitle(_ step: SaltDiscoveryStep) -> String {
        switch step {
        case .label: "Find the story behind a serving"
        case .crystal: "See salt become sodium"
        case .compare: "Make the portions match"
        case .meal: "See the pieces become a whole"
        case .reflection: "Something worth remembering"
        }
    }
}

private struct DiscoveryScene: View {
    @Environment(\.pinch) private var p
    let completed: Set<SaltDiscoveryStep>
    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: 132)
            ZStack {
                Circle().fill(p.brandSoft).frame(width: 210, height: 210).position(center)
                Circle().stroke(p.brand.opacity(0.18), style: StrokeStyle(lineWidth: 1.5, dash: [3, 7]))
                    .frame(width: 244, height: 244).position(center)
                PinchMascot(variant: completed.count == 5 ? .allSet : .welcome, width: 118, energy: .subtle).position(center)
                ForEach(Array(SaltDiscoveryStep.allCases.enumerated()), id: \.element.id) { index, step in
                    let angle = Double(index) * 2 * .pi / 5 - .pi / 2
                    Image(systemName: step.symbol).font(.title2.weight(.semibold))
                        .foregroundStyle(completed.contains(step) ? p.onBrand : p.brand)
                        .frame(width: 56, height: 56)
                        .background(completed.contains(step) ? p.brand : p.card, in: RoundedRectangle(cornerRadius: 19))
                        .rotationEffect(.degrees(completed.contains(step) ? 0 : Double(index % 2 == 0 ? -8 : 8)))
                        .scaleEffect(completed.contains(step) ? 1.08 : 0.93)
                        .position(x: center.x + cos(angle) * 115, y: center.y + sin(angle) * 110)
                }
            }
        }
    }
}

private struct DiscoveryPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

private struct SaltDiscoveryActivity: View {
    @Environment(\.pinch) private var p
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let step: SaltDiscoveryStep
    @Binding var saved: Data
    @State private var celebrated = false
    @FocusState private var focused: Int?
    private var progress: SaltDiscoveryProgress { .decode(saved) }
    private var labels: [String] {
        switch step {
        case .label: ["Sodium per serving (mg)", "Whole servings (1–100)"]
        case .crystal: ["Salt on the label (g)"]
        case .compare: ["First portion — sodium (mg)", "Equivalent second portion — sodium (mg)"]
        case .meal: ["First item — sodium (mg)", "Second item — sodium (mg)", "Third item — sodium (mg)"]
        case .reflection: []
        }
    }
    private func key(_ index: Int) -> String { "\(step.id).\(index)" }
    private func field(_ index: Int) -> Binding<String> {
        Binding(get: { progress.drafts[key(index)] ?? "" }, set: { value in
            var update = progress; update.drafts[key(index)] = value; saved = update.encoded; celebrated = false
        })
    }
    private var result: SaltDiscoveryResult? {
        SaltDiscoveryMath.result(step: step, inputs: labels.indices.map { progress.drafts[key($0)] ?? "" })
    }
    private var ready: Bool { step == .reflection || result != nil }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Image(systemName: celebrated ? "checkmark.seal.fill" : step.symbol)
                        .font(.system(size: 44, weight: .medium)).foregroundStyle(p.brand)
                        .contentTransition(.symbolEffect(.replace))
                    Text(step.title).font(.largeTitle.bold())
                    Text(instruction).foregroundStyle(p.ink2)
                    ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(label).font(.subheadline.weight(.semibold))
                            TextField("Enter a value", text: field(index))
                                .keyboardType(step == .label && index == 1 ? .numberPad : .decimalPad)
                                .focused($focused, equals: index).padding(16).background(p.card, in: RoundedRectangle(cornerRadius: 16))
                                .accessibilityLabel(label).accessibilityIdentifier("discovery.input.\(index)")
                        }
                    }
                    if step == .reflection {
                        TextField("What surprised you? (optional)", text: field(0), axis: .vertical)
                            .focused($focused, equals: 0).lineLimit(3...6).padding(18).background(p.card, in: RoundedRectangle(cornerRadius: 20))
                            .accessibilityIdentifier("discovery.reflection")
                    }
                    if let result {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(step == .compare ? "THE DIFFERENCE" : "SODIUM IN YOUR PORTION").font(.caption.bold()).tracking(1)
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text(result.milligrams, format: .number).font(.largeTitle.bold()).contentTransition(.numericText())
                                Text("mg").font(.title3).foregroundStyle(p.ink2)
                            }
                            Text(result.explanation).font(.body).foregroundStyle(p.ink2)
                        }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
                            .background(p.brandSoft, in: RoundedRectangle(cornerRadius: 24))
                    } else if step != .reflection {
                        Text("Enter valid nonnegative values to reveal your discovery. For servings, use a whole number from 1 to 100.")
                            .font(.footnote).foregroundStyle(p.ink2)
                    }
                    if celebrated {
                        HStack(spacing: 12) {
                            Image(systemName: "sparkles")
                            Text(progress.isComplete ? "Your collection is complete. Beautifully discovered." : "A little discovery, now part of your collection.")
                        }.font(.headline).foregroundStyle(p.brand).transition(.opacity)
                        Button("Back to my collection") { dismiss() }.buttonStyle(.borderedProminent)
                            .accessibilityIdentifier("discovery.back")
                    } else {
                        Button {
                            focused = nil
                            var update = progress; update.complete(step)
                            withAnimation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.8)) {
                                saved = update.encoded; celebrated = true
                            }
                        } label: {
                            HStack { Text("Collect this discovery"); Spacer(); Image(systemName: "sparkles") }
                                .font(.headline).padding(18).foregroundStyle(p.onBrand)
                                .background(ready ? p.brand : p.ink3, in: RoundedRectangle(cornerRadius: 20))
                        }.buttonStyle(DiscoveryPressStyle()).disabled(!ready)
                            .accessibilityIdentifier("discovery.collect")
                    }
                    Text("For understanding food labels, not medical advice. Your discoveries do not change your daily log.")
                        .font(.footnote).foregroundStyle(p.ink2)
                }.padding(24).foregroundStyle(p.ink)
            }.background(p.bg).navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) { Button("Close") { dismiss() } }
                    ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { focused = nil } }
                }
                .sensoryFeedback(.success, trigger: celebrated) { _, new in new }
                .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: result?.milligrams)
        }.tint(p.brand)
    }
    private var instruction: String {
        switch step {
        case .label: "Pick a food label. Enter its sodium per serving and how many whole servings are in your portion."
        case .crystal: "Does your label show salt instead of sodium? Enter salt in grams and watch the units become clear."
        case .compare: "Use two food labels. Match the portions first, then enter the sodium for each matched portion."
        case .meal: "Choose three parts of a meal and enter the sodium in the portions you would eat."
        case .reflection: "A number you noticed. A portion you understood. Keep one small discovery for your future self. You can also leave this blank."
        }
    }
}
