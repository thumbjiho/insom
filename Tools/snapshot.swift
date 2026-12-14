// 개발용: 켜짐·꺼짐 화면을 PNG로 저장. 사용법은 build.sh 의 snapshot 참고.
import SwiftUI

@main
struct Snapshot {
    @MainActor static func main() {
        let dir = CommandLine.arguments[1]
        let blocker = SleepBlocker()
        for name in ["on", "off"] {
            if name == "off" { blocker.turnOff() }
            let r = ImageRenderer(content: ContentView(blocker: blocker).environment(\.colorScheme, .dark))
            r.scale = 2
            let rep = NSBitmapImageRep(cgImage: r.cgImage!)
            try! rep.representation(using: .png, properties: [:])!
                .write(to: URL(fileURLWithPath: "\(dir)/\(name).png"))
        }
    }
}
