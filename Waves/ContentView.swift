//
//  ContentView.swift
//  Waves
//
//  Created by Adam Miziev on 08/12/2025.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
      TabView {
//        Tab("Player", systemImage: "play") {
//          AudioLibraryView()
//        }
        Text("First")
          .tag(1)
      }
    }
}

#Preview {
    ContentView()
}
