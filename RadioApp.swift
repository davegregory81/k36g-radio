import CoreBluetooth
import SwiftUI

final class Radio: NSObject, ObservableObject, CBPeripheralManagerDelegate {
  @Published private(set) var ready = false
  @Published private(set) var busy = false
  @Published private(set) var status = "Checking Bluetooth…"
  private var manager: CBPeripheralManager!
  private var work: DispatchWorkItem?
  private var runID = UUID()
  private var started: TimeInterval = 0
  private var pending = false
  private var active: Burst?
  private var current = 0
  private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }

  override init() {
    super.init()
    manager = CBPeripheralManager(delegate: self, queue: .main)
  }

  func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
    ready = peripheral.state == .poweredOn
    if !ready {
      cancel()
    }
    switch peripheral.state {
    case .poweredOn: if !busy { status = "Bluetooth ready" }
    case .poweredOff: status = "Turn on Bluetooth in Settings."
    case .unauthorized: status = "Allow Bluetooth in Settings → Privacy & Security."
    case .unsupported: status = "Bluetooth advertising unavailable."
    default: status = "Waiting for Bluetooth…"
    }
  }

  func cancel(_ message: String = "Stopped") {
    runID = UUID()
    work?.cancel()
    work = nil
    if manager.state == .poweredOn && (pending || manager.isAdvertising || busy) {
      manager.stopAdvertising()
    }
    pending = false
    active = nil
    busy = false
    status = message
  }
  func run(_ burst: Burst) {
    guard ready, !busy, UIApplication.shared.applicationState == .active else { return }
    runID = UUID()
    busy = true
    active = burst
    current = 0
    started = now
    transmit()
  }
  private func schedule(_ seconds: Double, _ action: @escaping () -> Void) {
    work?.cancel()
    let token = runID
    let item = DispatchWorkItem { [weak self] in
      guard let self, self.runID == token, self.busy else { return }
      guard UIApplication.shared.applicationState == .active else {
        self.cancel()
        return
      }
      action()
    }
    work = item
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: item)
  }
  private func transmit() {
    guard let burst = active, manager.state == .poweredOn else {
      cancel()
      return
    }
    let words = burst.frames[current].words.map { CBUUID(string: $0) }
    status = "Sending \(burst.label)…"
    pending = true
    manager.startAdvertising([CBAdvertisementDataSolicitedServiceUUIDsKey: words])
    schedule(2.0) { [weak self] in self?.cancel("No iOS response. Check the wall before retrying.")
    }
  }
  func peripheralManagerDidStartAdvertising(_ peripheral: CBPeripheralManager, error: Error?) {
    guard pending, busy, let burst = active else { return }
    pending = false
    if let error {
      cancel("\(burst.label) failed · \(error.localizedDescription)")
      return
    }
    let last = current + 1 == burst.frames.count
    let remaining = Double(burst.deadline(after: current)) / 1000 - (now - started)
    guard remaining > -0.15 else {
      cancel("Send interrupted. Check the wall before retrying.")
      return
    }
    schedule(max(0.005, remaining)) { [weak self] in
      guard let self else { return }
      self.manager.stopAdvertising()
      if !last {
        self.current += 1
        self.transmit()
      } else if burst == .manual {
        self.cancel("Mode command sent · Check self-leveling on the tool.")
      } else {
        self.cancel("\(burst.label) sent · Check the wall.")
      }
    }
  }
}

extension Burst {
  fileprivate var label: String {
    switch self {
    case .liveH: return "Horizontal"
    case .liveV: return "Vertical"
    default: return rawValue
    }
  }
}

struct RemotePanel: View {
  @StateObject private var radio = Radio()
  @Environment(\.scenePhase) private var phase
  @State private var confirmingManualMode = false
  @State private var tab = 0

  private func handleTap(_ action: Burst) {
    guard phase == .active, tab == 0, radio.ready, !radio.busy, !confirmingManualMode else {
      return
    }
    switch action {
    case .liveH, .liveV:
      radio.run(action)
    case .manual:
      confirmingManualMode = true
    }
  }

  private func control(_ action: Burst, _ symbol: String, _ hint: String) -> some View {
    Button {
      handleTap(action)
    } label: {
      HStack(spacing: 16) {
        Image(systemName: symbol).font(.title2.bold()).frame(width: 48, height: 48)
          .foregroundStyle(action == .manual ? Color.yellow : laserGreen)
          .background(graphite, in: RoundedRectangle(cornerRadius: 12))
        VStack(alignment: .leading, spacing: 3) {
          Text(action.label).font(.title3.bold())
          Text(hint).font(.subheadline).foregroundStyle(.secondary)
        }
        Spacer()
        if action == .manual {
          Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(.secondary)
        }
      }.padding(14).background(.white.opacity(0.085), in: RoundedRectangle(cornerRadius: 17))
    }.buttonStyle(.plain).disabled(!radio.ready || radio.busy)
  }

  private var panel: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 14) {
        HStack {
          Text("KEZERS   /   K36G").font(.headline.monospaced()).tracking(1)
          Spacer()
          Image(systemName: "antenna.radiowaves.left.and.right")
            .foregroundStyle(radio.ready ? laserGreen : Color.yellow)
            .accessibilityLabel(radio.ready ? "Bluetooth ready" : "Bluetooth unavailable")
        }
        VStack(alignment: .leading, spacing: 8) {
          Text("PLANE GUIDE").font(.caption.monospaced().bold()).foregroundStyle(.secondary)
          PlaneKey()
        }.padding().background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 18))
        HStack {
          Text(radio.status).font(.headline).foregroundStyle(
            radio.ready ? laserGreen : Color.yellow
          )
          .accessibilityAddTraits(.updatesFrequently)
          Spacer()
          if radio.busy {
            Button("Stop", role: .destructive) { radio.cancel("Stopped · Check the wall") }
              .buttonStyle(.bordered)
          }
        }.frame(minHeight: 44)
        control(.liveH, "arrow.left.and.right", "H   ·   Toggle the horizontal line")
        control(.liveV, "arrow.up.and.down", "V   ·   Cycle the vertical lines")
        control(.manual, "angle", "Toggle slope mode · Check self-leveling")
        Label(
          "Line buttons send immediately. Keep beam paths clear and check the lines on the wall.",
          systemImage: "eye"
        )
        .font(.callout).foregroundStyle(.secondary)
      }.padding(20)
    }
  }
  var body: some View {
    TabView(selection: $tab) {
      panel.background(graphite).tabItem {
        Label("Remote", systemImage: "dot.radiowaves.left.and.right")
      }.tag(0)
      FieldGuide().background(graphite).tabItem { Label("Guide", systemImage: "book") }.tag(1)
    }.preferredColorScheme(.dark).tint(laserGreen)
      .confirmationDialog(
        "Toggle manual mode?", isPresented: $confirmingManualMode, titleVisibility: .visible
      ) {
        Button("Toggle manual mode") {
          if phase == .active && tab == 0 { radio.run(.manual) }
        }
        Button("Cancel", role: .cancel) {}
      } message: {
        Text(
          "This switches between manual and self-leveling modes. The phone cannot read the current mode. Manual mode disables self-leveling. A steady line can be tilted. Wait ten seconds and verify before marking. A beam may turn on. Place the tool below eye height, clear all beam paths and leave other compatible levels off. Watch the wall only."
        )
      }
      .onChange(of: phase) { _, newValue in
        if newValue != .active { stopActions() }
      }
      .onChange(of: tab) { _, _ in stopActions() }
  }
  private func stopActions() {
    confirmingManualMode = false
    if radio.busy { radio.cancel("Interrupted · Check the wall") }
  }
}

@main
struct K36GRadioApp: App {
  var body: some Scene { WindowGroup { RemotePanel() } }
}
