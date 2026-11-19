import CoreText
@testable import Litext
import Testing

#if canImport(AppKit)
    import AppKit
#endif

#if !os(watchOS)
    @MainActor
    @Suite(.serialized)
    struct LitextHostSelectionTests {
        private func makeLabel() -> TextLabelView {
            let label = TextLabelView(attributedText: NSAttributedString(
                string: "Hello brave world",
                attributes: [.font: PlatformFont.systemFont(ofSize: 16)],
            ))
            label.frame = CGRect(x: 0, y: 0, width: 300, height: 100)
            label.isSelectable = true
            #if canImport(UIKit)
                label.layoutIfNeeded()
            #elseif canImport(AppKit)
                label.layoutSubtreeIfNeeded()
            #endif
            return label
        }

        private func point(in label: TextLabelView) throws -> CGPoint {
            let rect = try #require(label.textLayout.rects(for: NSRange(location: 8, length: 1)).first)
            let converted = label.convertRectFromTextLayout(rect, insetForInteraction: false)
            return CGPoint(x: converted.midX, y: converted.midY)
        }

        @Test func pointSelectionAndClear() throws {
            let label = makeLabel()
            label.selectsTextOnMultipleTaps = false
            #expect(try label.selectWord(at: point(in: label)))
            #expect(label.selectionRange == NSRange(location: 6, length: 5))
            label.clearTextSelection()
            #expect(label.selectionRange == nil)
            label.isSelectable = false
            #expect(try !label.selectWord(at: point(in: label)))
            #expect(label.selectionRange == nil)
        }

        #if canImport(UIKit) && !os(tvOS)
            @Test func menuWithoutWindowPreservesSelection() {
                let label = makeLabel()
                label.selectWord(at: 8)
                label.presentSelectionMenu()
                #expect(label.selectionRange == NSRange(location: 6, length: 5))
                label.clearTextSelection()
                label.presentSelectionMenu()
                #expect(label.selectionRange == nil)
            }
        #endif

        #if canImport(AppKit)
            @Test func multipleClickSelectionCanBeDisabled() throws {
                let window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 300, height: 100),
                                      styleMask: [.titled], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                let label = makeLabel()
                window.contentView?.addSubview(label)
                let location = try label.convert(point(in: label), to: nil)
                for count in [2, 3] {
                    let event = try #require(NSEvent.mouseEvent(
                        with: .leftMouseDown, location: location, modifierFlags: [], timestamp: 0,
                        windowNumber: window.windowNumber, context: nil, eventNumber: 0,
                        clickCount: count, pressure: 1,
                    ))
                    label.selectsTextOnMultipleTaps = true
                    label.mouseDown(with: event)
                    #expect(label.selectionRange?.length == (count == 2 ? 5 : 17))
                    label.clearTextSelection()
                    label.selectsTextOnMultipleTaps = false
                    label.mouseDown(with: event)
                    #expect(label.selectionRange == nil)
                }
            }
        #endif
    }
#endif
