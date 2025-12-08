//
//  WaveformView.swift
//  Waves
//
//  Created by Adam Miziev on 07/12/2025.
//

import SwiftUI

struct WaveformView: View {
  // MARK: - Body
  var body: some View {
    ZStack {
      Rectangle()
        .fill(Color.black.opacity(0.3))
      Image(systemName: "waveform")
        .foregroundStyle(.white)
        .font(.title2)
        .symbolEffect(.variableColor.iterative)
        .shadow(radius: 1)
    }
  }
}

#Preview {
  WaveformView()
}
