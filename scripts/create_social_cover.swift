import AppKit
import Foundation

let args = CommandLine.arguments
if args.count != 4 {
    fputs("Uso: swift scripts/create_social_cover.swift FONDO TÍTULO DESTINO.png\n", stderr)
    exit(1)
}
let input = URL(fileURLWithPath: args[1])
let output = URL(fileURLWithPath: args[3])
guard let background = NSImage(contentsOf: input), let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1200, pixelsHigh: 630, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0), let context = NSGraphicsContext(bitmapImageRep: bitmap) else {
    fputs("No se pudo cargar el fondo.\n", stderr); exit(1)
}
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = context
background.draw(in: NSRect(x: 0, y: 0, width: 1200, height: 630))
let style = NSMutableParagraphStyle()
style.lineBreakMode = .byWordWrapping
let title = args[2] as NSString
var fontSize: CGFloat = 72
var attributes: [NSAttributedString.Key: Any] = [:]
let maxSize = NSSize(width: 1010, height: 330)
repeat {
    attributes = [.font: NSFont.systemFont(ofSize: fontSize, weight: .bold), .foregroundColor: NSColor.white, .paragraphStyle: style]
    let bounds = title.boundingRect(with: NSSize(width: maxSize.width, height: 2000), options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: attributes)
    if bounds.height <= maxSize.height { break }
    fontSize -= 2
} while fontSize >= 30
title.draw(in: NSRect(x: 95, y: 190, width: maxSize.width, height: maxSize.height), withAttributes: attributes)
let brand = "sebaleoperez · BLOG" as NSString
brand.draw(at: NSPoint(x: 98, y: 115), withAttributes: [.font: NSFont.systemFont(ofSize: 25, weight: .semibold), .foregroundColor: NSColor(calibratedRed: 0.67, green: 0.75, blue: 1, alpha: 1)])
NSGraphicsContext.restoreGraphicsState()
guard let data = bitmap.representation(using: .png, properties: [:]) else { exit(1) }
try data.write(to: output)
print("Portada creada en \(output.path)")
