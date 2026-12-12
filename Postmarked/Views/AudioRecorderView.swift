import SwiftUI

struct AudioRecorderView: View {
    @Binding var audioPath: String
    @ObservedObject var audioService: AudioService

    var body: some View {
        if !audioPath.isEmpty {
            HStack {
                Button {
                    if audioService.isPlaying {
                        audioService.stopPlayback()
                    } else {
                        audioService.startPlayback(path: audioPath)
                    }
                } label: {
                    Label(
                        audioService.isPlaying ? "Stop preview" : "Play recording",
                        systemImage: audioService.isPlaying ? "stop.circle.fill" : "play.circle.fill"
                    )
                }
                .buttonStyle(.borderless)

                Spacer()

                Button("Remove recording", systemImage: "trash", role: .destructive) {
                    audioService.stopPlayback()
                    LetterAudioFiles.remove(audioPath)
                    audioPath = ""
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
            }
        } else if audioService.isRecording {
            HStack {
                Text(Duration.seconds(Int(audioService.recordingDuration)).formatted(.time(pattern: .minuteSecond)))
                    .monospacedDigit()

                Spacer()

                Button("Stop recording", systemImage: "stop.circle.fill", role: .destructive) {
                    if let path = audioService.finishRecording() {
                        audioPath = path
                    }
                }
                .buttonStyle(.borderless)
            }
        } else if audioService.isRequestingRecording {
            ProgressView("Waiting for microphone access")
        } else {
            Button("Record voice message", systemImage: "mic") {
                audioService.requestRecording()
            }
        }
    }
}
