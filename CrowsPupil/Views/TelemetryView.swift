import SwiftUI

@Observable
@MainActor
final class TelemetryViewModel {
    private(set) var telemetry: FlightTelemetry = .disconnected
    private let source: any TelemetrySource

    init(source: any TelemetrySource) {
        self.source = source
    }

    func start() {
        source.start { [weak self] reading in
            Task { @MainActor in
                self?.telemetry = reading
            }
        }
    }

    func stop() {
        source.stop()
    }
}

struct TelemetryView: View {
    @State private var model: TelemetryViewModel
    @State private var pulseOpacity: Double = 1

    init(source: any TelemetrySource) {
        _model = State(initialValue: TelemetryViewModel(source: source))
    }

    private var t: FlightTelemetry { model.telemetry }
    private var batteryFraction: Double { Double(t.batteryPercent) / 100 }
    private var isBatteryCritical: Bool { t.batteryPercent > 0 && t.batteryPercent <= 15 }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            hudFrame

            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 8)
                HStack(alignment: .center, spacing: 0) {
                    metricColumn
                    Rectangle().fill(Theme.hairline).frame(width: 1)
                    centerReadout
                    Rectangle().fill(Theme.hairline).frame(width: 1)
                    signalColumn
                }
                .frame(maxHeight: 220)
                Spacer(minLength: 8)
                bottomBar
            }
            .padding(.horizontal, 4)
        }
        .preferredColorScheme(.dark)
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }

    // MARK: - HUD corner brackets — a pro-monitor convention, purely visual framing

    private var hudFrame: some View {
        GeometryReader { geo in
            let len: CGFloat = 18
            let inset: CGFloat = 10
            Path { path in
                let corners = [
                    CGPoint(x: inset, y: inset),
                    CGPoint(x: geo.size.width - inset, y: inset),
                    CGPoint(x: inset, y: geo.size.height - inset),
                    CGPoint(x: geo.size.width - inset, y: geo.size.height - inset)
                ]
                for (i, corner) in corners.enumerated() {
                    let dx: CGFloat = i % 2 == 0 ? len : -len
                    let dy: CGFloat = i < 2 ? len : -len
                    path.move(to: CGPoint(x: corner.x, y: corner.y + dy))
                    path.addLine(to: corner)
                    path.addLine(to: CGPoint(x: corner.x + dx, y: corner.y))
                }
            }
            .stroke(Theme.hairline, lineWidth: 1)
        }
        .allowsHitTesting(false)
    }

    // MARK: - Top bar: connection + recording state

    private var topBar: some View {
        HStack {
            HStack(spacing: 8) {
                Circle()
                    .fill(t.isConnected ? Theme.good : Theme.critical)
                    .frame(width: 9, height: 9)
                Text(t.isConnected ? "LINK" : "NO LINK")
                    .font(Theme.label())
                    .foregroundStyle(Theme.dim)
            }

            Spacer()

            Text("CROWSPUPIL")
                .font(Theme.label(10))
                .tracking(2)
                .foregroundStyle(Theme.hairline)

            Spacer()

            if t.isRecording {
                HStack(spacing: 6) {
                    Circle().fill(Theme.recording).frame(width: 9, height: 9)
                    Text("REC \(timecode(t.recordTimecodeSeconds))")
                        .font(Theme.numeral(15))
                        .foregroundStyle(Theme.recording)
                }
            } else {
                Color.clear.frame(width: 1, height: 1)
            }
        }
        .padding(.horizontal, 26)
        .padding(.top, 14)
    }

    // MARK: - Left column: battery (with a real fill bar) + GPS

    private var metricColumn: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 6) {
                Text("BATT").font(Theme.label()).foregroundStyle(Theme.dim)
                Text("\(t.batteryPercent)%")
                    .font(Theme.numeral(30))
                    .foregroundStyle(Color.level(batteryFraction))
                    .opacity(isBatteryCritical ? pulseOpacity : 1)
                    .animation(isBatteryCritical ? .easeInOut(duration: 0.6).repeatForever(autoreverses: true) : .default, value: isBatteryCritical)
                batteryBar
            }
            metricBlock(label: "GPS", value: "\(t.gpsSatelliteCount)", color: t.gpsSatelliteCount >= 8 ? Theme.good : Theme.warn)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 30)
    }

    private var batteryBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2).fill(Theme.hairline)
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.level(batteryFraction))
                    .frame(width: max(2, geo.size.width * batteryFraction))
            }
        }
        .frame(width: 70, height: 6)
    }

    // MARK: - Center: altitude + distance, the two numbers a pilot glances at most

    private var centerReadout: some View {
        VStack(spacing: 16) {
            readout(label: "ALT", value: String(format: "%.0f m", t.altitudeMeters))
            readout(label: "DIST", value: String(format: "%.0f m", t.distanceFromHomeMeters))
            readout(label: "FLIGHT TIME", value: timecode(t.flightTimeSeconds))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Right column: signal bars

    private var signalColumn: some View {
        VStack(alignment: .trailing, spacing: 8) {
            Text("SIGNAL").font(Theme.label()).foregroundStyle(Theme.dim)
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(0..<4, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(i < t.signalBars ? Theme.accent : Theme.hairline)
                        .frame(width: 10, height: CGFloat(12 + i * 8))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.trailing, 30)
    }

    private var bottomBar: some View {
        Text("MONITOR ONLY — FLIGHT CONTROL STAYS ON YOUR RC")
            .font(Theme.label(10))
            .tracking(1)
            .foregroundStyle(Theme.dim)
            .padding(.bottom, 14)
    }

    // MARK: - Reusable pieces

    private func metricBlock(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(Theme.label()).foregroundStyle(Theme.dim)
            Text(value).font(Theme.numeral(26)).foregroundStyle(color)
        }
    }

    private func readout(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(label).font(Theme.label()).foregroundStyle(Theme.dim)
            Text(value).font(Theme.numeral(36)).foregroundStyle(Theme.text)
        }
    }

    private func timecode(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

#Preview {
    TelemetryView(source: MockTelemetrySource())
}
