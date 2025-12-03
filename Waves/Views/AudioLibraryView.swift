//
//  AudioLibraryView.swift
//  Waves
//
//  Created by Adam Miziev on 03/12/2025.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct AudioLibraryView: View {
  // MARK: - Properties
  @Environment(\.modelContext) private var modelContext
  @Query private var audioFiles: [AudioFileModel]
  
  @State private var playerManager = AudioPlayerManager()
  @State private var showFileImporter = false
  
  private let audioFileService = AudioFileService.shared
  
  // MARK: - Body
  var body: some View {
    NavigationStack {
      List(Array(audioFiles.enumerated()), id: \.element.id) { index, audioFile in
        Button {
          playerManager.setPlaylist(audioFiles, startAt: index)
        } label: {
          Text(audioFile.fileName)
        }
      }
      // MARK: - Navigation Title
      .navigationTitle("Waves")
      // MARK: - Tool Bar
      .toolbar {
        ToolbarItem {
          Button {
            showFileImporter = true
          } label: {
            Image(systemName: "plus")
          }
        }
      }
      // MARK: - File Importer
      .fileImporter(
        isPresented: $showFileImporter,
        allowedContentTypes: [.audio],
        allowsMultipleSelection: true
      ) { result in
        switch result {
        case .success(let files):
          files.forEach { fileURL in
            Task {
              do {
                try await importAndSaveAudioFile(from: fileURL)
              } catch {
                print("Error importing file.")
              }
            }
          }
        case .failure(let error):
          print(error)
        }
      }
    }
  }
  
  // MARK: - Methods
  private func importAndSaveAudioFile(from fileURL: URL) async throws {
    guard fileURL.startAccessingSecurityScopedResource() else {
      print("Failed to access security-scoped resource: \(fileURL.lastPathComponent)")
      return
    }
    
    defer {
      fileURL.stopAccessingSecurityScopedResource()
    }
    
    let url = try audioFileService.importFile(from: fileURL)
    guard let destinationURL = url else { return }
    let audioAttributes = try audioFileService.extractAudioFileAttributes(from: destinationURL)
    let audioMetadata = try await audioFileService.extractAudioMetadata(from: destinationURL)
    
    let audioFile = audioFileService.makeAudioFile(audioMetadata, audioAttributes)
    
    modelContext.insert(audioFile)
  }
}

#Preview {
  AudioLibraryView()
    .modelContainer(for: AudioFileModel.self, inMemory: true)
}
