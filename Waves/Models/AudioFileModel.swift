//
//  AudioFileModel.swift
//  Waves
//
//  Created by Adam Miziev on 03/12/2025.
//

import Foundation
import SwiftData

@Model
final class AudioFileModel {
  // ID3/Metadata
  var title: String?
  var artist: String?
  var album: String?
  var artwork: Data?
  
  // File Info
  var duration: TimeInterval
  var fileName: String
  var fileExtension: String
  var fileSize: Int64
  var fileCreatedDate: Date
  
  // Initializer
  init(
    title: String? = nil,
    artist: String? = nil,
    album: String? = nil,
    artwork: Data? = nil,
    duration: TimeInterval,
    fileName: String,
    fileExtension: String,
    fileSize: Int64,
    fileCreatedDate: Date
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
  }
}
