#if os(iOS)
import AVFoundation
import Foundation

/// One output of the current audio route.
public struct AudioRouteOutput: Equatable {
    public var portType: AVAudioSession.Port
    /// The name the system gives the output, such as the name of a pair of headphones.
    public var name: String

    public init(portType: AVAudioSession.Port, name: String) {
        self.portType = portType
        self.name = name
    }
}
#endif
