import SwiftUI

let laserGreen = Color(red: 0.68, green: 1, blue: 0.26)
let graphite = Color(red: 0.052, green: 0.066, blue: 0.075)

struct PlaneKey: View {
  var body: some View {
    Canvas { ctx, size in
      let scale = min(size.width / 320, size.height / 144)
      ctx.translateBy(x: (size.width - 320 * scale) / 2, y: (size.height - 144 * scale) / 2)
      ctx.scaleBy(x: scale, y: scale)
      func plane(_ points: [CGPoint], _ color: Color, _ label: String, _ point: CGPoint) {
        var p = Path()
        p.addLines(points)
        p.closeSubpath()
        ctx.fill(p, with: .color(color.opacity(0.09)))
        ctx.stroke(p, with: .color(color.opacity(0.9)), lineWidth: 1.6)
        ctx.draw(
          Text(label).font(.system(size: 13, weight: .bold, design: .monospaced)).foregroundColor(
            color), at: point)
      }
      plane(
        [.init(x: 80, y: 9), .init(x: 240, y: 63), .init(x: 240, y: 135), .init(x: 80, y: 81)],
        .white, "V1", .init(x: 60, y: 13))
      plane(
        [.init(x: 240, y: 9), .init(x: 80, y: 63), .init(x: 80, y: 135), .init(x: 240, y: 81)],
        .cyan, "V2", .init(x: 260, y: 13))
      plane(
        [.init(x: 30, y: 72), .init(x: 160, y: 28), .init(x: 290, y: 72), .init(x: 160, y: 116)],
        laserGreen, "H", .init(x: 15, y: 72))
      let body = Path(roundedRect: CGRect(x: 145, y: 57, width: 30, height: 30), cornerRadius: 5)
      ctx.fill(body, with: .color(graphite))
      ctx.stroke(body, with: .color(.teal), lineWidth: 3)
      ctx.fill(Path(CGRect(x: 151, y: 61, width: 18, height: 4)), with: .color(.white))
    }.frame(height: 130).accessibilityHidden(true)
    HStack {
      Text("H  Horizontal").foregroundStyle(laserGreen)
      Spacer()
      Text("V1  Front")
      Spacer()
      Text("V2  Side").foregroundStyle(.cyan)
    }.font(.footnote.bold())
  }
}

private struct Lesson {
  let location, title, art, first, second, check: String
  init(
    _ location: String, _ title: String, _ art: String, _ first: String, _ second: String,
    _ check: String
  ) {
    self.location = location
    self.title = title
    self.art = art
    self.first = first
    self.second = second
    self.check = check
  }
}

private let lessons = [
  Lesson(
    "On the level", "Set up safely", "exclamationmark.triangle",
    "Place the K36G on a firm indoor surface below eye height. Clear all beam paths of people, pets and mirrors.",
    "Check every direction, including above and below the tool. Leave other nearby laser levels off.",
    "Class 2 laser. Never stare into a beam or view it through optical instruments."),
  Lesson(
    "On the level", "Start self-leveling", "lock.open",
    "Find the black slider under the white KEZERS name. Slide it to unlock the pendulum.",
    "Wait for the lines to settle. If flashing continues, move the level to a flatter base.",
    "The leveling range is ±3°. Check that manual mode is off before marking."),
  Lesson(
    "On your phone", "Choose a plane", "planes",
    "Allow Bluetooth. Keep the remote open near the level. Choose Horizontal to toggle H or Vertical to cycle V.",
    "Each tap sends immediately. Keep beam paths clear, watch the wall and wait for the send to finish before tapping again.",
    "The diagram is a key. The phone cannot tell which lines are on."),
  Lesson(
    "On the level", "Use the top buttons", "buttons",
    "Tap H on the left to toggle the horizontal line. Tap V on the right to cycle vertical lines.",
    "Hold H to brighten the lines or hold V to dim them. Release when the lines are easy to see.",
    "Use short taps to change planes. A long press adjusts brightness."),
  Lesson(
    "On the level", "Use a receiver", "pulse",
    "Tap the center button once to enable pulse mode. The projected lines may look fainter.",
    "Use a compatible laser receiver to locate the line. Tap the center button again to exit.",
    "Keep the press short. A three-second hold changes manual mode."),
  Lesson(
    "On the level", "Project a slope", "slope",
    "Hold the center button between H and V for three seconds. On a slope, flashing and beeping stop. Hold again to exit and restore the warnings.",
    "On your phone, tap Remote → Manual mode and confirm once. Wait ten seconds. Repeat to switch back. This replaces holding OUT in the original app.",
    "Manual mode disables self-leveling. A steady line can be tilted. Verify self-leveling before marking."
  ),
  Lesson(
    "Handheld remote", "Read the symbols", "remote",
    "Tap H/+ for horizontal or V/− for vertical. Hold the upper button to brighten or the middle one to dim.",
    "Tap the bottom button for pulse. Hold it for three seconds to change manual mode.",
    "These are the manual’s instructions. The handheld needs a working battery."),
  Lesson(
    "On your phone", "If nothing happens", "antenna.radiowaves.left.and.right",
    "Check the level’s power and battery. Move closer and close the original app.",
    "Check Settings → Privacy & Security → Bluetooth. Return to this app and verify the lines before trying again.",
    "A repeated tap may undo a change. Check the wall before sending again."),
  Lesson(
    "On the level", "Pack up", "lock",
    "Slide the side switch to the locked position. Check the walls to make sure all lines have gone out.",
    "Keep the pendulum locked during transport. Protect the windows from impacts and moisture.",
    "Closing the phone app does not turn off the laser."),
]

struct FieldGuide: View {
  @AppStorage("card") private var saved = 0
  private var index: Int { min(max(0, saved), lessons.count - 1) }
  @ViewBuilder private func art(_ code: String) -> some View {
    if code == "planes" {
      PlaneKey()
    } else if ["buttons", "pulse", "slope"].contains(code) {
      HStack(spacing: 20) {
        Text("H").frame(width: 54, height: 54).background(.white, in: Circle())
        Image(systemName: "waveform").frame(width: 54, height: 54)
          .background(code == "buttons" ? Color.white : laserGreen, in: Circle())
        Text("V").frame(width: 54, height: 54).background(.white, in: Circle())
      }.font(.title.bold()).foregroundStyle(.black).padding(14).background(
        .teal, in: RoundedRectangle(cornerRadius: 20))
    } else if code == "remote" {
      VStack(spacing: 4) {
        Text("H/+")
        Text("V/−")
        HStack(spacing: 3) {
          Image(systemName: "asterisk")
          Text("/")
          Image(systemName: "bolt.fill")
        }
      }.font(.headline.monospaced()).padding().background(
        .white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
    } else {
      Image(systemName: code).font(.system(size: 54, weight: .medium)).foregroundStyle(laserGreen)
    }
  }
  var body: some View {
    let card = lessons[index]
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        Text("K36G    /    \(index+1) OF \(lessons.count)    •    \(card.location.uppercased())")
          .font(.caption.monospaced().bold()).foregroundStyle(laserGreen)
        Text(card.title).font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
        VStack { art(card.art) }.frame(maxWidth: .infinity, minHeight: 144)
          .padding().background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
        ForEach([card.first, card.second].indices, id: \.self) { i in
          HStack(alignment: .top, spacing: 14) {
            Text("0\(i+1)").font(.headline.monospaced()).foregroundStyle(laserGreen)
            Text(i == 0 ? card.first : card.second).lineSpacing(3)
          }
        }
        Label(card.check, systemImage: "exclamationmark.circle").font(.callout.weight(.medium))
          .foregroundStyle(.yellow).padding().frame(maxWidth: .infinity, alignment: .leading)
          .background(.yellow.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
      }.padding(20)
    }.id(index)
      .safeAreaInset(edge: .bottom) {
        HStack {
          Button("Back") { saved = index - 1 }.disabled(index == 0).buttonStyle(.bordered)
          Spacer()
          Menu("Topics") {
            ForEach(lessons.indices, id: \.self) { i in Button(lessons[i].title) { saved = i } }
          }
          Spacer()
          Button(index == lessons.count - 1 ? "First" : "Next") {
            saved = (index + 1) % lessons.count
          }
          .buttonStyle(.borderedProminent).foregroundStyle(.black)
        }.controlSize(.large).padding().background(graphite)
      }
  }
}
