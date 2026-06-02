//
//  SpeechRecognitionViewController.swift
//  VoiceSearchDemo
//
//  Created by siddhant on 15/06/21.
//

import UIKit
import Speech
import Lottie

class SpeechRecognitionViewController: UIViewController {
    
    @IBOutlet weak var animatingImage: UIImageView!
    @IBOutlet weak var messageLbl: UILabel!
    @IBOutlet weak var detectedText: UILabel!
    @IBOutlet weak var searchBtn: UIButton!
    
    private var audioEngine: AVAudioEngine!
    private var inputNode: AVAudioInputNode!
    private var audioSession: AVAudioSession!
    
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    
    weak var delegate: SuggestionDataHandlerDelegate!
    private var loattieAnimation: LottieAnimationView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        searchBtn.setTitle("search".localized, for: .normal)
        searchBtn.backgroundColor = Colors.ACCENT_COLOR
        searchBtn.setTitleColor(UIColor.white, for: .normal)
        searchBtn.layer.cornerRadius = 5
        searchBtn.layer.masksToBounds = true
        searchBtn.setTitleColor(Colors.PRIMARY_COLOR, for: .normal)
        searchBtn.isHidden = true
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.navigationBar.isHidden = false
        self.tabBarController?.tabBar.isHidden = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.tabBarController?.tabBar.isHidden = false
        if SFSpeechRecognizer.authorizationStatus() == .authorized {
            stopRecording()
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        checkPermissions()
    }
    
    @IBAction func searchBtnAction(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
        delegate.suggestedData(data: detectedText.text!)
    }
    
    // MARK: - Speech recognition
    private func startRecording() {
        // Ensure recognizer is available
        guard let recognizer = SFSpeechRecognizer(), recognizer.isAvailable else {
            handleError(withMessage: "Speech recognizer not available.".localized)
            return
        }
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        recognitionRequest?.shouldReportPartialResults = true
        
        // Start recognition task
        recognizer.recognitionTask(with: recognitionRequest!) { result, error in
            if let error = error {
                self.handleError(withMessage: error.localizedDescription)
                return
            }
            
            guard let result = result else { return }
            DispatchQueue.main.async {
                self.messageLbl.text = "Listening...".localized
                self.detectedText.text = result.bestTranscription.formattedString
            }
            
            if result.isFinal {
                DispatchQueue.main.async {
                    self.messageLbl.text = "Recognition Complete".localized
                }
            }
        }
        
        audioEngine = AVAudioEngine()
        
        do {
            // Configure audio session
            audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .spokenAudio, options: .duckOthers)
            try audioSession.setPreferredSampleRate(44100.0)
            try audioSession.setPreferredInputNumberOfChannels(1)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            
            // Install tap on input node
            inputNode = audioEngine.inputNode
            let recordingFormat = inputNode.outputFormat(forBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
                self.recognitionRequest?.append(buffer)
            }
            
            audioEngine.prepare()
            try audioEngine.start()
            
            DispatchQueue.main.async {
                self.applyLottie()
                self.messageLbl.text = "Speak Now".localized
                self.searchBtn.isEnabled = true
                self.searchBtn.setTitle("search".localized, for: .normal)
            }
        } catch {
            handleError(withMessage: "Audio session setup failed: \(error.localizedDescription)")
        }
    }


    // Stop recording and cleanup
//    private func stopRecording() {
//        audioEngine.stop()
//        inputNode?.removeTap(onBus: 0)
//        audioSession = nil
//        recognitionRequest?.endAudio()
//        recognitionRequest = nil
//    }


    
    private func stopRecording() {
        // End the recognition request.
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        
        // Stop recording.
        if audioEngine != nil {
            audioEngine.stop()
        }
        if inputNode != nil {
            inputNode.removeTap(onBus: 0) // Call after audio engine is stopped as it modifies the graph.
        }
        
        // Stop our session.
        try? audioSession.setActive(false)
        audioSession = nil
    }
    
    //MARK:- Lottie
    private func applyLottie() {
        self.loattieAnimation = LottieAnimationView(name: "Boat_Loader")
        self.loattieAnimation!.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        self.loattieAnimation!.contentMode = .scaleAspectFill
        self.loattieAnimation!.frame = self.animatingImage.bounds
        self.animatingImage.addSubview(self.loattieAnimation!)
        self.playLoattieAnimation()
        
    }
    
    private func playLoattieAnimation() {
        self.loattieAnimation?.play(completion: { (_) in
            self.playLoattieAnimation()
        })
    }
    
    // MARK: - Privacy
    private func checkPermissions() {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            DispatchQueue.main.async {
                self.searchBtn.isHidden = false
                switch authStatus {
                case .authorized:
                    self.startRecording()
                // .denied, .restricted, .notDetermined
                default: self.handlePermissionFailed()
                }
            }
        }
    }
    
    private func handlePermissionFailed() {
        // Present an alert asking the user to change their settings.
        let ac = UIAlertController(title: "This app must have access to speech recognition to work.".localized,
                                   message: "Please consider updating your settings.".localized,
                                   preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "Open settings".localized, style: .default) { _ in
            let url = URL(string: UIApplication.openSettingsURLString)!
            UIApplication.shared.open(url)
        })
        ac.addAction(UIAlertAction(title: "close".localized, style: .cancel) { _ in
            self.navigationController?.popViewController(animated: true)
        })
        present(ac, animated: true)
        
        searchBtn.isHidden = true
        messageLbl.text = "Speech recognizer not available.".localized
        
    }
    
    private func handleError(withMessage message: String) {
        // Present an alert.
        let ac = UIAlertController(title: "An error occured".localized, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "oK".localized, style: .default))
        present(ac, animated: true)
        
        // Disable record button.
        searchBtn.setTitle("Not available".localized, for: .normal)
        searchBtn.isEnabled = false
    }
}
