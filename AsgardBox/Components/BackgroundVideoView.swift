import SwiftUI
import AVKit

struct BackgroundVideoView: UIViewControllerRepresentable {
    let videoName: String
    let videoType: String

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.showsPlaybackControls = false
        controller.videoGravity = .resizeAspectFill

        if let path = Bundle.main.path(forResource: videoName, ofType: videoType) {
            let url = URL(fileURLWithPath: path)
            let asset = AVAsset(url: url)
            let item = AVPlayerItem(asset: asset)
            
            let player = AVQueuePlayer()
            let looper = AVPlayerLooper(player: player, templateItem: item)
            
            controller.player = player
            player.play()
            
            // Guardar el looper para que no se libere de la memoria
            context.coordinator.looper = looper
        }

        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        var looper: AVPlayerLooper?
    }
}
