
import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "figure.run")
                    .font(.system(size: 75))
                    .foregroundStyle(.yellow)

                Text("KMHS MUSTANGS")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Cross Country Race Timer")
                    .foregroundStyle(.secondary)

                Spacer()

                NavigationLink {
                    RaceTimingView()
                } label: {
                    menuButton("Race Timing", icon: "stopwatch")
                }

                NavigationLink {
                    PlaceholderView(title: "Coach Dashboard")
                } label: {
                    menuButton("Coach Dashboard", icon: "chart.bar")
                }

                NavigationLink {
                    PlaceholderView(title: "Spectator View")
                } label: {
                    menuButton("Spectator View", icon: "eye")
                }

                Spacer()
            }
            .padding(24)
            .navigationTitle("KMHS Race Timer")
        }
    }

    func menuButton(_ title: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 30)

            Text(title)
            Spacer()
            Image(systemName: "chevron.right")
        }
        .font(.title3)
        .fontWeight(.semibold)
        .foregroundStyle(.white)
        .padding(20)
        .background(Color(red: 0.08, green: 0.19, blue: 0.38))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Demo Race Timing

struct RaceTimingView: View {
    struct Runner: Identifiable {
        let id: Int
        let name: String
    }

    private let runners = [
        Runner(id: 101, name: "Runner One"),
        Runner(id: 102, name: "Runner Two"),
        Runner(id: 103, name: "Runner Three")
    ]

    private let checkpoints = [
        "Mile 1", "Mile 2", "Mile 3", "Finish"
    ]

    @State private var selectedCheckpoint = "Mile 1"
    @State private var startTime: Date?
    @State private var captures: [String: TimeInterval] = [:]
    @State private var history: [String] = []
    @State private var showResetConfirmation = false

    private let navy = Color(
        red: 0.08, green: 0.19, blue: 0.38
    )

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                Text("Varsity Boys 5K")
                    .font(.title2)
                    .fontWeight(.bold)

                Picker("Checkpoint", selection: $selectedCheckpoint) {
                    ForEach(checkpoints, id: \.self) { checkpoint in
                        Text(checkpoint).tag(checkpoint)
                    }
                }
                .pickerStyle(.menu)

                VStack(spacing: 8) {
                    Text("RACE CLOCK")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    TimelineView(.periodic(from: .now, by: 0.1)) { context in
                        Text(formatTime(elapsed(at: context.date)))
                            .font(.system(
                                size: 48,
                                weight: .bold,
                                design: .monospaced
                            ))
                            .monospacedDigit()
                    }

                    Text(selectedCheckpoint.uppercased())
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(.gray.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                if startTime == nil {
                    Button {
                        startTime = Date()
                    } label: {
                        Label("Start Demo Race", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                } else {
                    Button("Reset Demo Race", role: .destructive) {
                        showResetConfirmation = true
                    }
                    .buttonStyle(.bordered)
                }

                HStack {
                    Text("Athletes")
                        .font(.title2)
                        .fontWeight(.bold)

                    Spacer()

                    Text("\(capturedCount)/\(runners.count)")
                        .foregroundStyle(.secondary)
                }

                ForEach(runners) { runner in
                    runnerButton(runner)
                }

                Button {
                    undoLastSplit()
                } label: {
                    Label("Undo Last Split", systemImage: "arrow.uturn.backward")
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.bordered)
                .disabled(history.isEmpty)

                Text("DEMO ONLY — NOT CONNECTED TO SUPABASE")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.top)
            }
            .padding()
        }
        .navigationTitle("Race Timing")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Reset the demo race and delete all demo splits?",
            isPresented: $showResetConfirmation
        ) {
            Button("Reset Demo", role: .destructive) {
                startTime = nil
                captures.removeAll()
                history.removeAll()
            }
        }
    }

    private var capturedCount: Int {
        runners.filter {
            captures[key(for: $0)] != nil
        }.count
    }

    private func key(for runner: Runner) -> String {
        "\(selectedCheckpoint)-\(runner.id)"
    }

    private func elapsed(at date: Date) -> TimeInterval {
        guard let startTime else { return 0 }
        return max(0, date.timeIntervalSince(startTime))
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let tenths = Int(max(0, seconds) * 10)
        let minutes = tenths / 600
        let remainingSeconds = (tenths / 10) % 60

        return String(
            format: "%02d:%02d.%d",
            minutes,
            remainingSeconds,
            tenths % 10
        )
    }

    private func runnerButton(_ runner: Runner) -> some View {
        let key = key(for: runner)
        let recordedTime = captures[key]

        return Button {
            guard startTime != nil, recordedTime == nil else {
                return
            }

            captures[key] = elapsed(at: Date())
            history.append(key)
        } label: {
            HStack(spacing: 15) {
                Text("\(runner.id)")
                    .fontWeight(.bold)
                    .frame(width: 50)

                Text(runner.name)
                    .fontWeight(.medium)

                Spacer()

                if let recordedTime {
                    Image(systemName: "checkmark.circle.fill")
                    Text(formatTime(recordedTime))
                        .font(.caption)
                } else {
                    Image(systemName: "stopwatch.fill")
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .foregroundStyle(.white)
            .background(recordedTime == nil ? navy : .green)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(startTime == nil || recordedTime != nil)
    }

    private func undoLastSplit() {
        guard let lastKey = history.popLast() else { return }
        captures.removeValue(forKey: lastKey)
    }
}

// MARK: - Future Screens

struct PlaceholderView: View {
    let title: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hammer")
                .font(.largeTitle)

            Text(title)
                .font(.title)
                .fontWeight(.bold)

            Text("Coming Soon")
                .foregroundStyle(.secondary)
        }
        .navigationTitle(title)
    }
}

#Preview {
    ContentView()
}
