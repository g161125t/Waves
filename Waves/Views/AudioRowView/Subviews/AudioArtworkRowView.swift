//
//  AudioArtworkRowView.swift
//  Waves
//
//  Created by Adam Miziev on 07/12/2025.
//

import SwiftUI

struct AudioArtworkRowView: View {
  // MARK: - Properties
  var artworkData: Data?
  var isPlaying: Bool

  // MARK: - Body
  var body: some View {
    Group {
      if let artwork = artworkData, let image = UIImage(data: artwork) {
        Image(uiImage: image)
          .resizable()
      } else {
        Image("143")
          .resizable()
      }
    }
    .aspectRatio(contentMode: .fit)
    .overlay{
      if isPlaying {
        WaveformView()
      }
    }
    .frame(width: 50, height: 50)
    .clipShape(.rect(cornerRadius: 8))
  }
}

#Preview {
  AudioArtworkRowView(artworkData: Data(), isPlaying: true)
}
