import SwiftUI

struct RecordView: View {
    @ObservedObject var recorder: RecorderService
    @Binding var context: NoiseContext
    var onFinished: (URL) -> Void

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            // Context picker — when does the noise happen?
            VStack(alignment: .leading, spacing: 8) {
                Text("When does the noise happen?")
                    .font(.subheadline).foregroundStyle(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(NoiseContext.allCases) { ctx in
                            Button {
                                context = ctx
                            } label: {
                                Label(ctx.label, systemImage: ctx.icon)
                                    .font(.footnote.weight(.medium))
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(
                                        context == ctx ? Color.orange : Color(.secondarySystemBackground),
                                        in: Capsule()
                                    )
                                    .foregroundStyle(context == ctx ? .black : .primary)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)

            // Big record button / live state
            switch recorder.state {
            case .idle, .failed, .denied:
                Button {
                    recorder.requestPermissionAndRecord()
                } label: {
                    ZStack {
                        Circle().fill(Color.orange).frame(width: 180, height: 180)
                        VStack(spacing: 6) {
                            Image(systemName: "mic.fill").font(.system(size: 44))
                            Text("Record").font(.headline)
                        }
                        .foregroundStyle(.black)
                    }
                }
                if case .denied = recorder.state {
                    Text("Microphone access is off. Enable it in Settings > RevvyAI.")
                        .font(.footnote).foregroundStyle(.red)
                        .multilineTextAlignment(.center).padding(.horizontal, 32)
                }
                if case .failed(let msg) = recorder.state {
                    Text(msg).font(.footnote).foregroundStyle(.red)
                }
                Text("Hold the phone close to the noise.\nEngine running, 10 seconds.")
                    .font(.footnote).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

            case .recording(let secondsLeft):
                VStack(spacing: 18) {
                    LevelBars(level: recorder.level)
                        .frame(height: 64).padding(.horizontal, 48)
                    Text("\(secondsLeft)s")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Button("Cancel") { recorder.cancel() }
                        .foregroundStyle(.secondary)
                }

            case .done(let url):
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 56)).foregroundStyle(.green)
                    Text("Got it. Let's identify your car.")
                        .font(.headline)
                    Button {
                        onFinished(url)
                    } label: {
                        Text("Continue")
                            .font(.headline).frame(maxWidth: .infinity).padding()
                            .background(.orange, in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.black)
                    }
                    Button("Re-record") { recorder.cancel() }
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 24)
            }

            Spacer()
        }
    }
}

/// Simple animated level bars driven by the recorder's metering.
struct LevelBars: View {
    var level: Float
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<24, id: \.self) { i in
                let f = CGFloat(level) * CGFloat.random(in: 0.6...1.0)
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.orange)
                    .frame(height: max(6, 60 * f * (i % 3 == 0 ? 1 : 0.7)))
            }
        }
        .animation(.linear(duration: 0.1), value: level)
    }
}
