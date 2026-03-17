import SwiftUI

struct EmailResultView: View {
    let email: GeneratedEmail
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false
    @State private var showingShareSheet = false

    private var fullEmailText: String {
        "Subject: \(email.subject)\n\n\(email.body)"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Subject
                    VStack(alignment: .leading, spacing: 6) {
                        Text("SUBJECT")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                        Text(email.subject)
                            .font(.headline)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))

                    Divider()

                    // Body
                    VStack(alignment: .leading, spacing: 6) {
                        Text("BODY")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                        Text(email.body)
                            .font(.body)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .navigationTitle("Generated Email")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        UIPasteboard.general.string = fullEmailText
                        withAnimation { copied = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation { copied = false }
                        }
                    } label: {
                        Label(
                            copied ? "Copied!" : "Copy",
                            systemImage: copied ? "checkmark" : "doc.on.doc"
                        )
                    }
                    .tint(copied ? .green : .accentColor)

                    Button {
                        showingShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(items: [fullEmailText])
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

#Preview {
    EmailResultView(email: GeneratedEmail(
        subject: "Follow-up: Project timeline discussion",
        body: "Hi Sarah,\n\nI hope this email finds you well.\n\nFollowing up on our conversation about the project timeline, I wanted to confirm the key points we discussed:\n\n1. The deadline has been moved to March 30th\n2. We need the design assets by Friday\n3. The team meeting is scheduled for Tuesday at 2 PM\n\nPlease let me know if you have any questions.\n\nBest regards"
    ))
}
