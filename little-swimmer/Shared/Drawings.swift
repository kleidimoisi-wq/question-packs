import SwiftUI

/// Which drawing belongs to which exercise and lesson.
let exerciseDrawings: [String: String] = [
    "1.1": "walk",
    "1.2": "bubbles",
    "1.3": "fingers",
    "1.4": "squat",
    "1.5": "rings",
    "1.6": "boat",
    "2.1": "bubbles",
    "2.2": "frontfloat_help",
    "2.3": "standfront",
    "2.4": "backfloat_help",
    "2.5": "standback",
    "2.6": "star",
    "2.7": "boat",
    "3.1": "fingers",
    "3.2": "mushroom",
    "3.3": "frontfloat",
    "3.4": "backfloat",
    "3.5": "shapes",
    "3.6": "backfloat_help",
    "4.1": "jumpup",
    "4.2": "arrowstand",
    "4.3": "glide",
    "4.4": "wallpush",
    "4.5": "tunnel",
    "4.6": "backfloat",
    "5.1": "edgesit",
    "5.2": "wallkick",
    "5.3": "board",
    "5.4": "wallpush",
    "5.5": "rocket",
    "5.6": "boat",
    "6.1": "rocket",
    "6.2": "backfloat_help",
    "6.3": "backboard",
    "6.4": "backkick",
    "6.5": "otter",
    "6.6": "backfloat_help",
    "7.1": "shapes",
    "7.2": "rollhelp",
    "7.3": "roll",
    "7.4": "rollback",
    "7.5": "roll",
    "7.6": "backfloat",
    "8.1": "rocket",
    "8.2": "armsstand",
    "8.3": "armshold",
    "8.4": "swim",
    "8.5": "ferry",
    "8.6": "backfloat",
    "9.1": "rhythm",
    "9.2": "breathwall",
    "9.3": "boardbreath",
    "9.4": "swimroll",
    "9.5": "swim",
    "9.6": "boat",
    "10.1": "star",
    "10.2": "carry",
    "10.3": "monkey",
    "10.4": "backfloat_deep",
    "10.5": "roll",
    "10.6": "lift",
    "10.7": "climb",
    "11.1": "roll",
    "11.2": "jump",
    "11.3": "jumpcome",
    "11.4": "turnwall",
    "11.5": "alltogether",
    "11.6": "jumpshapes",
    "11.7": "climb",
    "12.1": "shapes",
    "12.2": "swimroll",
    "12.3": "swim",
    "12.4": "swimwall",
    "12.5": "partyjump",
    "12.6": "diploma"
]

let lessonDrawings: [Int: String] = [
    1: "rings",
    2: "backfloat_help",
    3: "star",
    4: "glide",
    5: "board",
    6: "otter",
    7: "rollhelp",
    8: "swim",
    9: "breathwall",
    10: "monkey",
    11: "jump",
    12: "diploma"
]

struct Drawing: View {
    let name: String?
    var radius: CGFloat = 14

    var body: some View {
        if let name {
            Image("Drawing-" + name)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: radius))
        }
    }
}
