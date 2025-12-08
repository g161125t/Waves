//
//  AudioRowView.swift
//  Waves
//
//  Created by Adam Miziev on 04/12/2025.
//

import SwiftUI

struct AudioRowView: View {
  // MARK: - Properties
  var audio: AudioFileModel
  var isPlaying: Bool
  
  // MARK: - Body
  var body: some View {
    HStack {
      // Artwork
      AudioArtworkRowView(artworkData: audio.artwork, isPlaying: isPlaying)
      
      // Description
      VStack(alignment: .leading, spacing: 4) {
        Text(audio.title)
          .font(.headline)
        HStack {
          Text(audio.artist)
          Spacer()
          Text(formatDuration(audio.duration))
        }
        .font(.subheadline)
      }
    }
  }
  
  // MARK: - Methods
  private func formatDuration(_ duration: TimeInterval) -> String {
    let minutes = Int(duration) / 60
    let seconds = Int(duration) % 60
    return String(format: "%02d:%02d", minutes, seconds)
  }
}

//#Preview {
//  AudioItemRowView()
//}


