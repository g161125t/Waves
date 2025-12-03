//
//  AudioListView.swift
//  Waves
//
//  Created by Adam Miziev on 03/12/2025.
//

import SwiftUI
import SwiftData
internal import UniformTypeIdentifiers

struct AudioList: View {
  @Environment(\.modelContext) private var modelContext
  @Query private var audioFiles: [AudioFileModel]
  
  @State private var check = false
  
  private let audioFileService = AudioFileService.shared
  
  var body: some View {
    NavigationStack {
      List(audioFiles) { audioFile in
        Text(audioFile.fileName)
      }
      .navigationTitle("Waves")
      .toolbar {
        ToolbarItem {
          Button {
            check = true
          } label: {
            Image(systemName: "plus")
          }
        }
      }
      .fileImporter(
        isPresented: $check,
        allowedContentTypes: [.audio],
        allowsMultipleSelection: true) { result in
          switch result {
          case .success(let files):
            files.forEach { fileURL in
              guard fileURL.startAccessingSecurityScopedResource() else {
                print("Failed to access security-scoped resource: \(fileURL.lastPathComponent)")
                return
              }
              
              defer {
                fileURL.stopAccessingSecurityScopedResource()
              }
              
              Task {
                let destinationURL = try audioFileService.importFile(from: fileURL)
                let audioAttributes = try audioFileService.extractAudioFileAttributes(from: destinationURL!)
                let audioMetadata = try await audioFileService.extractAudioMetadata(from: destinationURL!)
                
                let audioFile = AudioFileModel(
                  title: audioMetadata.title,
                  artist: audioMetadata.artist,
                  album: audioMetadata.album,
                  artwork: audioMetadata.artwork,
                  duration: audioMetadata.duration,
                  fileName: audioAttributes.fileName,
                  fileExtension: audioAttributes.fileExtension,
                  fileSize: audioAttributes.fileSize,
                  fileCreatedDate: audioAttributes.fileCreatedDate
                )
                
                modelContext.insert(audioFile)
              }
            }
          case .failure(let error):
            print(error)
          }
        }
    }
  }
}

#Preview {
  AudioList()
    .modelContainer(for: AudioFileModel.self, inMemory: true)
}
