import Foundation
import Speech
import AVFoundation
import Observation

/// 사장님 음성 입력 (한국어). 고령 농가·바쁜 주방에서 타이핑 없이 지시를 남기기 위함.
@Observable
final class SpeechInput {
    var isRecording = false
    var error: String?

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "ko-KR"))
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?

    func toggle(onText: @escaping (String) -> Void) {
        if isRecording { stop(); return }
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                guard status == .authorized else {
                    self.error = "음성 인식 권한이 필요해요. 설정에서 허용해 주세요."
                    return
                }
                self.start(onText: onText)
            }
        }
    }

    private func start(onText: @escaping (String) -> Void) {
        error = nil
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            let req = SFSpeechAudioBufferRecognitionRequest()
            req.shouldReportPartialResults = true
            request = req
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.channelCount > 0 else {
                error = "마이크를 찾을 수 없어요. 실제 기기에서 사용해 주세요."
                return
            }
            input.removeTap(onBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buf, _ in req.append(buf) }
            engine.prepare()
            try engine.start()
            isRecording = true
            task = recognizer?.recognitionTask(with: req) { result, err in
                if let result {
                    DispatchQueue.main.async { onText(result.bestTranscription.formattedString) }
                }
                if err != nil || (result?.isFinal ?? false) {
                    DispatchQueue.main.async { self.stop() }
                }
            }
        } catch {
            self.error = "마이크를 시작하지 못했어요."
            stop()
        }
    }

    func stop() {
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        isRecording = false
    }
}
