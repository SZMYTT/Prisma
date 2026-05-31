import SwiftUI

struct ChatView: View {
    @EnvironmentObject var api: APIClient

    @State private var messages: [ChatMessage] = []
    @State private var input: String = ""
    @State private var isThinking = false
    @FocusState private var inputFocused: Bool

    private let systemGreeting = ChatMessage(
        role: .assistant,
        text: "Hi! I'm your AI health coach. Ask me anything about your sleep, training, nutrition, or readiness trends."
    )

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            BubbleView(message: systemGreeting)

                            ForEach(messages) { msg in
                                BubbleView(message: msg).id(msg.id)
                            }

                            if isThinking {
                                TypingIndicator()
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _ in
                        withAnimation { proxy.scrollTo(messages.last?.id) }
                    }
                }

                Divider()

                HStack(spacing: 10) {
                    TextField("Ask your coach…", text: $input, axis: .vertical)
                        .lineLimit(1...4)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 20))
                        .focused($inputFocused)
                        .onSubmit { Task { await send() } }

                    Button {
                        Task { await send() }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                            .foregroundStyle(input.trimmingCharacters(in: .whitespaces).isEmpty ? .gray : .green)
                    }
                    .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty || isThinking)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(.bar)
            }
            .navigationTitle("AI Coach")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func send() async {
        let msg = input.trimmingCharacters(in: .whitespaces)
        guard !msg.isEmpty else { return }
        input = ""
        messages.append(ChatMessage(role: .user, text: msg))
        isThinking = true

        do {
            let resp = try await api.chatWithAI(message: msg)
            messages.append(ChatMessage(role: .assistant, text: resp.reply))
        } catch {
            messages.append(ChatMessage(role: .assistant,
                                         text: "Sorry, I couldn't reach the server. Make sure Tailscale is connected."))
        }
        isThinking = false
    }
}

// MARK: - Message types

struct ChatMessage: Identifiable {
    let id = UUID()
    enum Role { case user, assistant }
    let role: Role
    let text: String
}

struct BubbleView: View {
    let message: ChatMessage

    var isUser: Bool { message.role == .user }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 50) }

            Text(message.text)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isUser ? Color.green : Color(.systemGray5))
                .foregroundStyle(isUser ? .white : .primary)
                .clipShape(ChatBubbleShape(isUser: isUser))
                .font(.callout)

            if !isUser { Spacer(minLength: 50) }
        }
    }
}

struct ChatBubbleShape: Shape {
    let isUser: Bool

    func path(in rect: CGRect) -> Path {
        let r: CGFloat = 16
        var path = Path()
        if isUser {
            path.move(to: CGPoint(x: rect.minX + r, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r),
                              control: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
            path.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY),
                              control: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r),
                              control: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
            path.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY),
                              control: CGPoint(x: rect.minX, y: rect.minY))
        } else {
            path = Path(roundedRect: rect, cornerRadius: r)
        }
        path.closeSubpath()
        return path
    }
}

struct TypingIndicator: View {
    @State private var animOffset: [Double] = [0, 0, 0]
    private let timer = Timer.publish(every: 0.3, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(Color(.systemGray3))
                    .frame(width: 8, height: 8)
                    .offset(y: animOffset[i])
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(Color(.systemGray5), in: RoundedRectangle(cornerRadius: 16))
        .onReceive(timer) { _ in
            withAnimation(.easeInOut(duration: 0.3)) {
                animOffset = animOffset.enumerated().map { i, _ in
                    i == (Int(Date().timeIntervalSinceReferenceDate * 3) % 3) ? -4 : 0
                }
            }
        }
    }
}
