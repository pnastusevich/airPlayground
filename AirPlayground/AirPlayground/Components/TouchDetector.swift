

import SwiftUI
import UIKit

struct TouchDetector: UIViewRepresentable {
    var onTouchStart: () -> Void
    var onTouchEnd: () -> Void
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        
        let longPress = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleLongPress(_:)))
        longPress.minimumPressDuration = 0
        view.addGestureRecognizer(longPress)
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.onTouchStart = onTouchStart
        context.coordinator.onTouchEnd = onTouchEnd
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onTouchStart: onTouchStart, onTouchEnd: onTouchEnd)
    }
    
    class Coordinator: NSObject {
        var onTouchStart: () -> Void
        var onTouchEnd: () -> Void
        
        init(onTouchStart: @escaping () -> Void, onTouchEnd: @escaping () -> Void) {
            self.onTouchStart = onTouchStart
            self.onTouchEnd = onTouchEnd
        }
        
        @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
            switch gesture.state {
            case .began, .changed:
                onTouchStart()
            case .ended, .cancelled, .failed:
                onTouchEnd()
            default:
                break
            }
        }
    }
}

