import SwiftUI
import UIKit

public struct NoSuggestionSecureField: UIViewRepresentable {
    @Binding var text: String
    var placeholder: String
    
    public init(text: Binding<String>, placeholder: String) {
        self._text = text
        self.placeholder = placeholder
    }
    
    public func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.isSecureTextEntry = true
        textField.placeholder = placeholder
        textField.textContentType = nil
        textField.autocorrectionType = .no
        textField.autocapitalizationType = .none
        textField.delegate = context.coordinator
        textField.backgroundColor = UIColor.systemGray6
        textField.layer.cornerRadius = 8
        
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 15, height: textField.frame.height))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        
        textField.contentVerticalAlignment = .center
        
        textField.heightAnchor.constraint(greaterThanOrEqualToConstant: 50).isActive = true
        
        DispatchQueue.main.async {
            if let _ = textField.window {
                textField.becomeFirstResponder()
                textField.resignFirstResponder()
            }
        }
        
        return textField
    }
    
    public func updateUIView(_ uiView: UITextField, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
        
        if uiView.delegate !== context.coordinator {
            uiView.delegate = context.coordinator
        }
    }
    
    public func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }
    
    public class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String
        
        public init(text: Binding<String>) {
            self._text = text
        }
        
        public func textFieldDidChangeSelection(_ textField: UITextField) {
            let newText = textField.text ?? ""
            if text != newText {
                text = newText
            }
        }
        
        public func textFieldDidEndEditing(_ textField: UITextField) {
            _ = textField.text
        }
    }
} 
