import CoreBluetooth
import Foundation

// Convert values locally without initializing a Bluetooth manager.
@main
struct CheckFrames {
  static func main() {
    let expected: [Burst: (count: Int, end: Int)] = [
      .liveH: (9, 2300), .liveV: (5, 2300), .manual: (21, 6605),
    ]
    precondition(Set(Burst.allCases) == Set(expected.keys))
    for command in Burst.allCases {
      let frames = command.frames
      let spec = expected[command]!
      precondition(frames.count == spec.count && frames.first?.at == 0)
      for (index, frame) in frames.enumerated() {
        let end = index + 1 == frames.count ? spec.end : frames[index + 1].at
        precondition(frame.at < end && command.deadline(after: index) == end)
        precondition(frame.words.count == (command == .manual && index == 17 ? 6 : 7))
        precondition(frame.words.last == "0000")
        for word in frame.words {
          precondition(word.count == 4 && word.allSatisfy(\.isHexDigit))
          precondition(CBUUID(string: word).uuidString == word)
        }
      }
      print("PASS", command.rawValue, frames.count, "lists,", spec.end, "ms")
    }
    let mode = Burst.manual.frames
    precondition(mode[3].words == mode[14].words)
  }
}
