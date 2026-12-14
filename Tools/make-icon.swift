// 1024px 앱 아이콘 PNG 생성: 진한 회색 판 + 빨간 원
import AppKit

let size: CGFloat = 1024
let out = CommandLine.arguments[1]

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

// macOS 아이콘 그리드: 824px 본체, 가장자리 100px 여백
let body = NSRect(x: 100, y: 100, width: 824, height: 824)
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
shadow.shadowBlurRadius = 20
shadow.shadowOffset = NSSize(width: 0, height: -8)
NSGraphicsContext.current!.saveGraphicsState()
shadow.set()
// 위가 살짝 밝은 그라데이션
NSGradient(starting: NSColor(white: 0.18, alpha: 1), ending: NSColor(white: 0.12, alpha: 1))!
    .draw(in: NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185), angle: -90)
NSGraphicsContext.current!.restoreGraphicsState()

let d: CGFloat = 440
let circle = NSRect(x: (size - d) / 2, y: (size - d) / 2, width: d, height: d)
NSColor(red: 0.92, green: 0.20, blue: 0.20, alpha: 1).setFill()
NSBezierPath(ovalIn: circle).fill()

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
