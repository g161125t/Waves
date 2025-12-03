//
//  ContentView.swift
//  Waves
//
//  Created by Adam Miziev on 03/12/2025.
//

import SwiftUI
import SwiftData

struct ContentView: View {
  @Environment(\.modelContext) private var modelContext
  @Query private var audioFiles: [AudioFileModel]
  
  var body: some View {
    NavigationStack {
      List {
        ForEach(audioFiles) { audioFile in
          NavigationLink {
            Text("Item at")
          } label: {
            Text("Hello!")
          }
        }
        //.onDelete(perform: deleteItems)
      }
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          EditButton()
        }
        //        ToolbarItem {
        //          Button(action: addItem) {
        //            Label("Add Item", systemImage: "plus")
        //          }
        //        }
      }
    }
  }
  
  //  private func addItem() {
  //    withAnimation {
  //      let newItem = Item(timestamp: Date())
  //      modelContext.insert(newItem)
  //    }
  //  }
  //
  //  private func deleteItems(offsets: IndexSet) {
  //    withAnimation {
  //      for index in offsets {
  //        modelContext.delete(items[index])
  //      }
  //    }
  //  }
}

#Preview {
  ContentView()
    .modelContainer(for: AudioFileModel.self, inMemory: true)
}
