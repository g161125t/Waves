//
//  ShareViewController.swift
//  ShareExtension
//
//  Created by Adam Miziev on 09/12/2025.
//

import UIKit
import SwiftUI
import SwiftData
import Social
internal import UniformTypeIdentifiers

class ShareViewController: SLComposeServiceViewController {
  override func viewDidLoad() {
    super.viewDidLoad()
    
    
    guard
      let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem,
      let itemProvider = extensionItem.attachments else {
      return
    }
    
    let hostingView = UIHostingController(rootView: ShareView(itemProviders: itemProvider, extensionContext: extensionContext))
    hostingView.view.frame = view.frame
    view.addSubview(hostingView.view)
  }
}

fileprivate struct ShareView: View {
  var itemProviders: [NSItemProvider]
  var extensionContext: NSExtensionContext?
  
  var body: some View {
    VStack(spacing: 15) {
      Text("Waves")
        .font(.title3.bold())
        .frame(maxWidth: .infinity)
        .overlay(alignment: .leading) {
          Button("Cancel", action: close)
            .buttonStyle(.borderedProminent)
        }
        .overlay(alignment: .trailing) {
          Button("Save")   {
            let audioFileService = AudioFileService.shared
            let audioType = UTType.audio.identifier
            for provider in itemProviders {
              if provider.hasItemConformingToTypeIdentifier(audioType) {
                provider.loadItem(forTypeIdentifier: audioType) { (providedAudio, error) in
                  if let error {
                    self.close()
                    print(error.localizedDescription)
                    return
                  }
                  Task {
                    let context = try ModelContext(.init(for: AudioFileModel.self))
                    // What should i do to get url of audioFile here?
                    if let url = providedAudio as? URL {
                      
                      do {
                        let audioFile = try await audioFileService.saveToAppGroup(from: url)
                        guard let audio = audioFile else {
                          return
                        }
                        
                        context.insert(audio)
                        
                        try context.save()
                        
                      } catch {
                        print("YEP")
                      }
                      
                      
                      await close()
                    } else {
                      print("The provided item was not a URL.")
                      await self.close()
                    }
                  }
                }
                
              } else {
                close()
                return
              }
            }
          }
        }
      Spacer(minLength: 0)
    }
    .padding(15)
  }
  
  private func close() {
    extensionContext?.completeRequest(returningItems: [])
  }
}


