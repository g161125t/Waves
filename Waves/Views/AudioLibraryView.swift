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
  @Query(sort: \AudioFileModel.title) private var audioFiles: [AudioFileModel]
  
  @State private var playerManager = AudioPlayerManager()
  @State private var showFileImporter = false
  
  // MARK: - Body
  var body: some View {
    NavigationStack {
      List {
        ForEach(Array(audioFiles.enumerated()), id: \.element.id)  { index, audioFile in
          Button {
            playerManager.setPlaylist(audioFiles, startAt: index)
          } label: {
            AudioRowView(
              audio: audioFile,
              isPlaying: playerManager.isPlaying && playerManager.currentAudioFile?.id == audioFile.id
            )
          }
        }
        .onDelete(perform: deleteItems)
        // List Section Separator
        .listSectionSeparator(.hidden, edges: .top)
        .listSectionSeparator(.hidden, edges: .bottom)
      }
      // List Style
      .listStyle(.plain)
      // MARK: - Navigation Title
      .navigationTitle("Waves")
      // MARK: - Tool Bar
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button {
            // If true is enough?
            showFileImporter.toggle()
          } label: {
            Image(systemName: "plus")
          }
        }
        ToolbarItem(placement: .topBarTrailing) {
          EditButton()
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
#if DEBUG
          print(error)
#endif
        }
      }
    }
  }
  
  // MARK: - Methods
  private func deleteItems(offsets: IndexSet) {
    withAnimation {
      for index in offsets {
        modelContext.delete(audioFiles[index])
        deleteAudioFile(audioFiles[index])
      }
    }
  }
  
  private func deleteAudioFile(_ audio: AudioFileModel) {
    let fileManager = FileManager.default
    do {
      try fileManager.removeItem(at: playerManager.getAudioURL(for: audio.fileName))
    } catch {
#if DEBUG
      print("Error deleting audio file: \(error)")
#endif
    }
  }
  
  private func importAndSaveAudioFile(from fileURL: URL) async throws {
    let audioFileService = AudioFileService.shared
    guard fileURL.startAccessingSecurityScopedResource() else {
#if DEBUG
      print("Failed to access security-scoped resource: \(fileURL.lastPathComponent)")
#endif
      return
    }
    
    defer {
      fileURL.stopAccessingSecurityScopedResource()
    }
    
    let audioFile = try await audioFileService.makeAudioFile(from: fileURL)
    
    guard let audio = audioFile else { return }
    
    modelContext.insert(audio)
    try modelContext.save()
  }
}

#Preview {
  AudioLibraryView()
}
