import Foundation
import SwiftUI
import UniformTypeIdentifiers

class ShareExtensionViewModel: ObservableObject {
    @Published var extractedContent: String = ""
    @Published var isProcessing: String = "جاهز لتحليل المحتوى المشترك..."
    
    func handleSharedItems(extensionContext: NSExtensionContext?) {
        guard let context = extensionContext,
              let inputItems = context.inputItems as? [NSExtensionItem] else { return }
        
        for item in inputItems {
            guard let attachments = item.attachments else { continue }
            
            for provider in attachments {
                if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                    provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { [weak self] (url, error) in
                        DispatchQueue.main.async {
                            if let sharedURL = url as? URL {
                                self?.extractedContent = "رابط مستلم: \(sharedURL.absoluteString)"
                                self?.isProcessing = "جاري تحليل الرابط عبر ذكاء NYRA..."
                            }
                        }
                    }
                }
                else if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                    provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { [weak self] (text, error) in
                        DispatchQueue.main.async {
                            if let sharedText = text as? String {
                                self?.extractedContent = sharedText
                                self?.isProcessing = "جاري تلخيص النص المستلم بذكاء..."
                            }
                        }
                    }
                }
            }
        }
    }
}
