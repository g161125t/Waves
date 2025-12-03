//
//  AudioFileService.swift
//  Waves
//
//  Created by Adam Miziev on 03/12/2025.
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
  
  func importFile(from url: URL) throws -> URL? {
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
  
  func extractAudioFileAttributes(from url: URL) throws -> AudioFileAttributes {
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
  
  func extractAudioMetadata(from url: URL) async throws -> AudioMetadata {
    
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
  
  func makeAudioFile(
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
