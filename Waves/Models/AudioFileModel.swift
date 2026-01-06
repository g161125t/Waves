//
//  AudioFileModel.swift
//  Waves
//
//  Created by Adam Miziev on 09/12/2025.
//

import Foundation
import SwiftData

@Model
final class AudioFileModel {
  // ID3/Metadata
  var title: String
  var artist: String
  var album: String
  var artwork: Data?
  
  // File Info
  var duration: TimeInterval
  var fileName: String
  var fileExtension: String
  var fileSize: Int64
  var fileCreatedDate: Date
  var isFileShared: Bool
  
  // Initializer
  init(
    title: String,
    artist: String,
    album: String,
    artwork: Data? = nil,
    duration: TimeInterval,
    fileName: String,
    fileExtension: String,
    fileSize: Int64,
    fileCreatedDate: Date,
    isFileShared: Bool = false
  ) {
    self.title = title
    self.artist = artist
    self.album = album
    self.artwork = artwork
    self.duration = duration
    self.fileName = fileName
    self.fileExtension = fileExtension
    self.fileSize = fileSize
    self.fileCreatedDate = fileCreatedDate
    self.isFileShared = isFileShared
  }
}
