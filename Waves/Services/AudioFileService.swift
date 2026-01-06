//
//  AudioFileService.swift
//  Waves
//
//  Created by Adam Miziev on 09/12/2025.
//

import Foundation
import AVFoundation

struct AudioMetadata {
  let title: String?
  let album: String?
  let artist: String?
  let artwork: Data?
  let duration: TimeInterval
}

struct AudioFileAttributes {
  let fileName: String
  let fileExtension: String
  let fileSize: Int64
  let fileCreatedDate: Date
}

final class AudioFileService {
  static let shared = AudioFileService()
  
  private init () {}
  
  func makeAudioFile(from fileURL: URL) async throws -> AudioFileModel? {
    let url = try copyFile(from: fileURL)
    guard let destinationURL = url else { return nil }
    let audioAttributes = try attributes(forFileAt: destinationURL)
    let audioMetadata = try await metadata(forFileAt: destinationURL)
    
    let audioFile = createAudioFile(audioMetadata, audioAttributes)
    
    return audioFile
  }
  
  func copyFile(from url: URL) throws -> URL? {
    let fileManager = FileManager.default
    
    let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
    
    let destinationURL = documentsDirectory?.appendingPathComponent(url.lastPathComponent)
    guard !fileManager.fileExists(atPath: destinationURL!.path) else {
      print("File already exists: \(url.lastPathComponent)")
      return nil
    }
    
    try fileManager.copyItem(at: url, to: destinationURL!)
    
    return destinationURL
  }
  
  func saveToAppGroup(from sourceURL: URL) async throws -> AudioFileModel? {
    let appGroupId = "group.com.MZA.Waves"
    
    // 1. Get the Shared App Group Directory
    guard let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupId) else {
      print("❌ Error: Could not find App Group container. Check entitlements.")
      return nil
    }
    
    // 2. Define Destination URL (Inside the App Group)
    let destinationURL = groupURL.appendingPathComponent(sourceURL.lastPathComponent)
    
    // 3. Copy the file
    do {
      if FileManager.default.fileExists(atPath: destinationURL.path) {
        try FileManager.default.removeItem(at: destinationURL)
      }
      try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
    } catch {
      print("❌ File copy failed: \(error)")
      throw error
    }
    
    // 4. Get Metadata/Attributes from the NEW Shared URL
    let audioAttributes = try attributes(forFileAt: destinationURL)
    let audioMetadata = try await metadata(forFileAt: destinationURL)
    
    let audioFile = createAudioFile(audioMetadata, audioAttributes)
    audioFile.isFileShared = true
    
    // 5. Create Model
    return audioFile
  }
  
  func attributes(forFileAt url: URL) throws -> AudioFileAttributes {
    let fileManager = FileManager.default
    
    let attributes = try fileManager.attributesOfItem(atPath: url.path)
    
    let fileName = url.lastPathComponent
    let fileExtension = url.pathExtension.uppercased()
    let fileSize = attributes[.size] as? Int64 ?? 0
    let fileCreatedDate = attributes[.creationDate] as? Date ?? Date()
    
    return AudioFileAttributes(
      fileName: fileName,
      fileExtension: fileExtension,
      fileSize: fileSize,
      fileCreatedDate: fileCreatedDate
    )
  }
  
  func metadata(forFileAt url: URL) async throws -> AudioMetadata {
    
    let asset = AVURLAsset(url: url)
    
    var title: String?
    var album: String?
    var artist: String?
    let duration = try await CMTimeGetSeconds(asset.load(.duration))
    var artwork: Data?
    
    let metadataItems = try await asset.load(.metadata)
    for item in metadataItems {
      
      guard let key = item.commonKey?.rawValue, let value = try await item.load(.value) else { continue }
      
      switch key {
      case AVMetadataKey.commonKeyArtist.rawValue:
        artist = value as? String
      case AVMetadataKey.commonKeyTitle.rawValue:
        title = value as? String
      case AVMetadataKey.commonKeyAlbumName.rawValue:
        album = value as? String
      case AVMetadataKey.commonKeyArtwork.rawValue:
        artwork = value as? Data
      default:
        break
      }
    }
    
    return AudioMetadata(
      title: title,
      album: album,
      artist: artist,
      artwork: artwork,
      duration: duration
    )
  }
  
  func createAudioFile(
    _ metadata: AudioMetadata,
    _ attributes: AudioFileAttributes
  ) -> AudioFileModel {
    let audioFile = AudioFileModel(
      title: metadata.title ?? attributes.fileName,
      artist: metadata.artist ?? "Unknown",
      album: metadata.album ?? "Unknown",
      artwork: metadata.artwork,
      duration: metadata.duration,
      fileName: attributes.fileName,
      fileExtension: attributes.fileExtension,
      fileSize: attributes.fileSize,
      fileCreatedDate: attributes.fileCreatedDate
    )
    return audioFile
  }
}
