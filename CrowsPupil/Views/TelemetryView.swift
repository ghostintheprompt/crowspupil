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
    @Environment(\.scenePhase) private var scenePhase

    init(source: any TelemetrySource) {
        _model = State(initialValue: TelemetryViewModel(source: source))
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 0)
                HStack(spacing: 0) {
                    metricColumn
                    Divider().background(Theme.hairline)
                    centerReadout
                    Divider().background(Theme.hairline)
                    signalColumn
                }
                Spacer(minLength: 0)
                bottomBar
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }

    // MARK: - Top bar: connection + recording state

    private var topBar: some View {
        HStack {
            HStack(spacing: 8) {
                Circle()
                    .fill(model.telemetry.isConnected ? Theme.good : Theme.critical)
                    .frame(width: 10, height: 10)
                Text(model.telemetry.isConnected ? "LINK" : "NO LINK")
                    .font(Theme.label())
                    .foregroundStyle(Theme.dim)
            }

            Spacer()

            if model.telemetry.isRecording {
                HStack(spacing: 6) {
                    Circle().fill(Theme.recording).frame(width: 10, height: 10)
                    Text("REC \(timecode(model.telemetry.recordTimecodeSeconds))")
                        .font(Theme.numeral(16))
                        .foregroundStyle(Theme.recording)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    // MARK: - Left column: battery + GPS

    private var metricColumn: some View {
        VStack(alignment: .leading, spacing: 24) {
            metricBlock(
                label: "BATT",
                value: "\(model.telemetry.batteryPercent)%",
                color: .level(Double(model.telemetry.batteryPercent) / 100)
            )
            metricBlock(
                label: "GPS",
                value: "\(model.telemetry.gpsSatelliteCount)",
                color: model.telemetry.gpsSatelliteCount >= 8 ? Theme.good : Theme.warn
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 20)
    }

    // MARK: - Center: altitude + distance, the two numbers a pilot glances at most

    private var centerReadout: some View {
        VStack(spacing: 18) {
            readout(label: "ALT", value: String(format: "%.0f m", model.telemetry.altitudeMeters))
            readout(label: "DIST", value: String(format: "%.0f m", model.telemetry.distanceFromHomeMeters))
            readout(label: "FLIGHT TIME", value: timecode(model.telemetry.flightTimeSeconds))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Right column: signal bars

    private var signalColumn: some View {
        VStack(alignment: .trailing, spacing: 10) {
            Text("SIGNAL").font(Theme.label()).foregroundStyle(Theme.dim)
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(0..<4) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(i < model.telemetry.signalBars ? Theme.accent : Theme.hairline)
                        .frame(width: 10, height: CGFloat(12 + i * 8))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.trailing, 20)
    }

    private var bottomBar: some View {
        Text("CROWSPUPIL // MONITOR ONLY — FLIGHT CONTROL STAYS ON YOUR RC")
            .font(Theme.label(10))
            .foregroundStyle(Theme.dim)
            .padding(.bottom, 10)
    }

    // MARK: - Reusable pieces

    private func metricBlock(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(Theme.label()).foregroundStyle(Theme.dim)
            Text(value).font(Theme.numeral(30)).foregroundStyle(color)
        }
    }

    private func readout(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(label).font(Theme.label()).foregroundStyle(Theme.dim)
            Text(value).font(Theme.numeral(38)).foregroundStyle(Theme.text)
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
