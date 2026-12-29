import Foundation

// K36G commands use ordered 16-bit UUID lists. Times are offsets in milliseconds.
// The manual sequence intentionally includes a shorter list and a repeated list.

struct Frame: Equatable {
  let at: Int
  let words: [String]
  init(_ at: Int, _ text: String) {
    self.at = at
    words = text.components(separatedBy: ",")
  }
}

enum Burst: String, CaseIterable {
  case liveH = "Horizontal"
  case liveV = "Vertical"
  case manual = "Manual mode"

  var frames: [Frame] {
    switch self {
    case .liveH:
      return [
        Frame(0, "A8DC,5693,67DA,B4C2,6697,00FD,0000"),
        Frame(82, "A8DC,5693,67DA,B4C2,80E4,0064,0000"),
        Frame(93, "B9ED,C0DB,9FAD,F221,3100,0053,0000"),
        Frame(124, "A8DC,5693,67DA,B4C2,B2FD,00AF,0000"),
        Frame(162, "B9ED,C0DB,9FAD,F221,7E27,0073,0000"),
        Frame(191, "A8DC,5693,67DA,B4C2,92ED,007F,0000"),
        Frame(306, "B9ED,C0DB,9FAD,F221,AD49,0076,0000"),
        Frame(571, "A8DC,5693,67DA,B4C2,37B8,00EF,0000"),
        Frame(1488, "B9ED,C0DB,9FAD,F221,1415,006B,0000"),
      ]
    case .liveV:
      return [
        Frame(0, "A8DC,5693,67DA,B4C2,AEF2,00A0,0000"),
        Frame(577, "B9ED,C0DB,9FAD,F221,D575,00CA,0000"),
        Frame(892, "A8DC,5693,67DA,B4C2,E9D7,00C0,0000"),
        Frame(1197, "A8DC,5693,67DA,B4C2,4F84,00D3,0000"),
        Frame(1500, "B9ED,C0DB,9FAD,F221,F963,000C,0000"),
      ]
    case .manual:
      return [
        Frame(0, "B9ED,C0DB,9FAD,F221,FB72,003B,0000"),
        Frame(301, "B9ED,C0DB,9FAD,F221,CE68,0036,0000"),
        Frame(1183, "A8DC,5693,67DA,B4C2,37A8,00DF,0000"),
        Frame(1201, "B9ED,C0DB,9FAD,F221,462C,0062,0000"),
        Frame(1482, "A8DC,5693,67DA,B4C2,2EA4,00D2,0000"),
        Frame(1502, "B9ED,C0DB,9FAD,F221,7D31,007E,0000"),
        Frame(1797, "B9ED,C0DB,9FAD,F221,5027,0019,0000"),
        Frame(2103, "B9ED,C0DB,9FAD,F221,291B,00A4,0000"),
        Frame(2376, "A8DC,5693,67DA,B4C2,F2CA,00BC,0000"),
        Frame(2677, "A8DC,5693,67DA,B4C2,3FAC,00EB,0000"),
        Frame(2987, "A8DC,5693,67DA,B4C2,3CAD,00E9,0000"),
        Frame(3296, "B9ED,C0DB,9FAD,F221,5823,006D,0000"),
        Frame(3575, "A8DC,5693,67DA,B4C2,529A,00EC,0000"),
        Frame(3596, "B9ED,C0DB,9FAD,F221,C36E,003F,0000"),
        Frame(3900, "B9ED,C0DB,9FAD,F221,462C,0062,0000"),
        Frame(4498, "B9ED,C0DB,9FAD,F221,6E38,0046,0000"),
        Frame(5075, "B9ED,C0DB,9FAD,F221,5E30,001E,0000"),
        Frame(5382, "B9ED,C0DB,9FAD,F221,E16F,0000"),
        Frame(5411, "A8DC,5693,67DA,B4C2,4481,00C5,0000"),
        Frame(5674, "B9ED,C0DB,9FAD,F221,EB6A,0013,0000"),
        Frame(5983, "B9ED,C0DB,9FAD,F221,632E,005F,0000"),
      ]
    }
  }
  func deadline(after index: Int) -> Int {
    let end = self == .manual ? 6605 : 2300
    return index + 1 == frames.count ? end : frames[index + 1].at
  }
}
