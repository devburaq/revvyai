import SwiftUI

/// Shown when the first analysis comes back with confidence < 0.6.
/// Never a dead end: answers feed a re-analysis of the SAME recording.
struct FollowUpView: View {
    let questions: [String]
    var onSubmit: ([String: Bool]) -> Void

    @State private var answers: [String: Bool] = [:]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Two quick questions")
                    .font(.title3.bold())
                Text("Your recording has a few possible matches. These narrow it down — no extra credit used.")
                    .font(.footnote).foregroundStyle(.secondary)
            }

            ForEach(questions, id: \.self) { q in
                VStack(alignment: .leading, spacing: 8) {
                    Text(q).font(.subheadline.weight(.medium))
                    HStack(spacing: 10) {
                        choiceButton(q, value: true, label: "Yes")
                        choiceButton(q, value: false, label: "No")
                    }
                }
                .padding(12)
                .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
            }

            Button {
                onSubmit(answers)
            } label: {
                Text("Refine my diagnosis")
                    .font(.headline).frame(maxWidth: .infinity).padding()
                    .background(.orange, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.black)
            }
            .disabled(answers.count < questions.count)

            Spacer()
        }
        .padding(20)
    }

    private func choiceButton(_ q: String, value: Bool, label: String) -> some View {
        Button {
            answers[q] = value
        } label: {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity).padding(.vertical, 10)
                .background(
                    answers[q] == value ? Color.orange : Color(.secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 10)
                )
                .foregroundStyle(answers[q] == value ? .black : .primary)
        }
    }
}
