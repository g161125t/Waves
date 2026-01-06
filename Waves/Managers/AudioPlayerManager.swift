//
//  AudioPlayerManager.swift
//  Waves
//
//  Created by Adam Miziev on 03/12/2025.
//

import AVFAudio
import MediaPlayer


@Observable
final class AudioPlayerManager: NSObject, AVAudioPlayerDelegate {
  // MARK: - Properties
  var audioPlayer: AVAudioPlayer?
  var currentAudioFile: AudioFileModel?
  var currentTime: TimeInterval = 0
  var duration: TimeInterval = 0
  var isPlaying = false
  
  private var playlist: [AudioFileModel] = []
  private var shuffledIndices: [Int] = []
  private var currentIndex = 0
  
  var isRepeatEnabled = true
  var isShuffleEnabled = false
  
  private let audioSession = AVAudioSession.sharedInstance()
  
  // MARK: - Initializer
  override init() {
    super.init()
    setupInterruptionHandling()
    setupRemoteControls()
  }
  
  // MARK: - Deinitializer
  deinit {
    NotificationCenter.default.removeObserver(self)
    // Check handleInterruption with not touching audioPlayer
    audioPlayer = nil
    isPlaying = false
    deactivateAudioSession()
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
  }
  
  // MARK: - Playlist
  func setPlaylist(_ audioFiles: [AudioFileModel], startAt index: Int = 0) {
    playlist = audioFiles
    currentIndex = index
    
    if isShuffleEnabled {
      generateShuffledIndices()
    }
    
    if !playlist.isEmpty {
      loadAudio(from: playlist[currentIndex])
    }
  }
  
  private func generateShuffledIndices() {
    shuffledIndices = Array(0..<playlist.count).shuffled()
    
    if let currentShiffleIndex = shuffledIndices.firstIndex(of: currentIndex) {
      shuffledIndices.swapAt(0, currentShiffleIndex)
    }
  }
  
  private func loadAudio(from audioFile: AudioFileModel) {
    //let audioURL = getAudioURL(for: audioFile.fileName)

    let audioURL = audioFile.isFileShared ? getAudioURLFromShareExtension(for: audioFile.fileName) : getAudioURL(for: audioFile.fileName)
    activateAudioSession()
    
    do {
      audioPlayer = try AVAudioPlayer(contentsOf: audioURL)
      audioPlayer?.delegate = self
      audioPlayer?.prepareToPlay()
      
      currentAudioFile = audioFile
      currentTime = 0
      duration = audioFile.duration
      
      updatePlayingInfo()
      play()
    } catch {
#if DEBUG
      print("Failed to play audio file: \(error.localizedDescription)")
#endif
    }
  }
  
  // Change name, I don't like it:
  func getAudioURL(for fileName: String) -> URL {
    let documentsDirectory = FileManager.default.urls(
      for: .documentDirectory,
      in: .userDomainMask
    ).first
    
    let audioURL = documentsDirectory!.appending(path: fileName)
    return audioURL
  }
  
  func getAudioURLFromShareExtension(for fileName: String) -> URL {
    let appGroupId = "group.com.MZA.Waves"
    
    let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupId)
    
    let audioURL = groupURL!.appending(path: fileName)
    
    return audioURL
  }
  
  func updateProgress() {
    guard let player = audioPlayer else { return }
    currentTime = player.currentTime
  }
  
  // MARK: - Player Controls
  func play() {
    guard let player = audioPlayer else { return }
    
    player.play()
    isPlaying = true
    updatePlayingInfo()
  }
  
  func pause() {
    guard let player = audioPlayer else { return }
    
    player.pause()
    isPlaying = false
    updatePlayingInfo()
  }
  
  func playNext() {
    guard !playlist.isEmpty else { return }
    
    if isShuffleEnabled {
      let shufflePosition = shuffledIndices.firstIndex(of: currentIndex) ?? 0
      let nextPosition = shufflePosition + 1 < playlist.count ? shufflePosition + 1 : 0
      currentIndex = shuffledIndices[nextPosition]
    } else {
      currentIndex = currentIndex + 1 < playlist.count ? currentIndex + 1 : 0
    }
    
    loadAudio(from: playlist[currentIndex])
  }
  
  func playPrevious() {
    guard !playlist.isEmpty else { return }
    
    if currentTime > 3 {
      seek(to: 0)
      return
    }
    
    if isShuffleEnabled {
      let shufflePosition = shuffledIndices.firstIndex(of: currentIndex) ?? 0
      let previousPosition = shufflePosition > 0 ? shufflePosition - 1 : playlist.count - 1
      currentIndex = shuffledIndices[previousPosition]
    } else {
      currentIndex = currentIndex > 0 ? currentIndex - 1 : playlist.count - 1
      loadAudio(from: playlist[currentIndex])
    }
  }
  
  func seek(to time: TimeInterval) {
    audioPlayer?.currentTime = time
    currentTime = time
    updatePlayingInfo()
  }
  
  func toggleShuffle() {
    isShuffleEnabled.toggle()
    
    if isShuffleEnabled {
      generateShuffledIndices()
    }
  }
  
  func toggleRepeat() {
    isRepeatEnabled.toggle()
  }
  
  // MARK: - Remote Command Center
  private func setupRemoteControls() {
    let commandCenter = MPRemoteCommandCenter.shared()
    
    
    // Play command
    commandCenter.playCommand.isEnabled = true
    commandCenter.playCommand.addTarget { [weak self] _ in
      self?.play()
      return .success
    }
    
    // Pause command
    commandCenter.pauseCommand.isEnabled = true
    commandCenter.pauseCommand.addTarget { [weak self] _ in
      self?.pause()
      return .success
    }
    
    // Next track command
    commandCenter.nextTrackCommand.isEnabled = true
    commandCenter.nextTrackCommand.addTarget { [weak self] _ in
      self?.playNext()
      return .success
    }
    
    // Previous track command
    commandCenter.previousTrackCommand.isEnabled = true
    commandCenter.previousTrackCommand.addTarget { [weak self] _ in
      self?.playPrevious()
      return .success
    }
    
    // Seek command
    commandCenter.changePlaybackPositionCommand.isEnabled = true
    commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
      guard let event = event as? MPChangePlaybackPositionCommandEvent else {
        return .commandFailed
      }
      
      self?.seek(to: event.positionTime)
      return .success
    }
    
  }
  
  // MARK: - Now Playing Info
  private func updatePlayingInfo() {
    guard let audioFile = currentAudioFile else { return }
    
    var nowPlayingInfo = [String: Any]()
    nowPlayingInfo[MPMediaItemPropertyTitle] = audioFile.title
    nowPlayingInfo[MPMediaItemPropertyArtist] = audioFile.artist
    nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = audioFile.album
    
    nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = duration
    // nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentTime
    nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = audioPlayer?.currentTime
    nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? 1.0 : 0.0
    
    if let artworkData = audioFile.artwork, let image = UIImage(data: artworkData) {
      let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
      nowPlayingInfo[MPMediaItemPropertyArtwork] = artwork
    } else if let defaultImage = UIImage(named: "143") {
      let artwork = MPMediaItemArtwork(boundsSize: defaultImage.size) { _ in defaultImage }
      nowPlayingInfo[MPMediaItemPropertyArtwork] = artwork
    }
    
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
  }
  
  // MARK: - Audio Did Finish Playing
  func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
    guard flag else {
      isPlaying = false
      return
    }
    
    seek(to: 0)
    
    if isRepeatEnabled {
      play()
    } else {
      pause()
    }
  }
  
  func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: (any Error)?) {
    audioPlayer = nil
    isPlaying = false
    if let error = error {
#if DEBUG
      print("Audio decode error: \(error.localizedDescription)")
#endif
    }
  }
  
  // MARK: - Audio Sessions
  private func activateAudioSession() {
    do {
      try audioSession.setCategory(.playback, mode: .default, options: [])
      try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    } catch {
#if DEBUG
      print("Failed to activate audio session: \(error.localizedDescription)")
#endif
    }
  }
  
  private func deactivateAudioSession() {
    do {
      try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
    } catch {
#if DEBUG
      print("Failed to deactivate audio session: \(error.localizedDescription)")
#endif
    }
  }
  
  // MARK: - Interruption Handling
  private func setupInterruptionHandling() {
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleInterruption),
      name: AVAudioSession.interruptionNotification,
      object: audioSession
    )
    
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleRouteChange),
      name: AVAudioSession.routeChangeNotification,
      object: audioSession
    )
  }
  
  @objc private func handleInterruption(notification: Notification) {
    guard let userInfo = notification.userInfo,
          let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
          let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }
    
    switch type {
    case .began:
      pause()
    case .ended:
      guard let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt else { return }
      
      let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
      if options.contains(.shouldResume) {
        play()
      }
    default:
      break
    }
  }
  
  @objc private func handleRouteChange(notification: Notification) {
    guard let userInfo = notification.userInfo,
          let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
          let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else { return }
    
    switch reason {
    case .oldDeviceUnavailable:
      pause()
    default:
      break
    }
  }
}
