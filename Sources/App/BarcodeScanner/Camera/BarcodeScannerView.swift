import Shared
import SwiftUI

struct BarcodeScannerView: View {
    static let cameraSquareSize: CGFloat = 320
    #if os(macOS)
    /// Presented on a Mac, the scanner takes its size from its content instead of from a screen it
    /// covers, and everything in it but the instructions stretches to fit. This leaves room for the
    /// camera square below them.
    private static let minimumSize = CGSize(width: 480, height: 640)
    #endif

    @Environment(\.dismiss) private var dismiss
    @Environment(\.layoutDirection) private var layoutDirection
    @StateObject private var viewModel: BarcodeScannerViewModel
    // Use single data model so both camera previews use same camera stream
    let cameraDataModel = BarcodeScannerDataModel()
    private let flashlightIcon = MaterialDesignIcons.flashlightIcon.image(
        ofSize: .init(width: 24, height: 24),
        color: .white
    )

    private let title: String
    private let description: String
    private let alternativeOptionLabel: String?

    init(
        title: String,
        description: String,
        alternativeOptionLabel: String? = nil,
        viewModel: @escaping @autoclosure () -> BarcodeScannerViewModel
    ) {
        self.title = title
        self.description = description
        self.alternativeOptionLabel = alternativeOptionLabel
        self._viewModel = .init(wrappedValue: viewModel())
    }

    init(
        title: String,
        description: String,
        alternativeOptionLabel: String? = nil,
        incomingMessageId: Int
    ) {
        self.init(
            title: title,
            description: description,
            alternativeOptionLabel: alternativeOptionLabel,
            viewModel: BarcodeScannerViewModel(incomingMessageId: incomingMessageId)
        )
    }

    var body: some View {
        // The bar is the system's, which puts it down the side of the screen on an iPhone Duo.
        NavigationStack {
            GeometryReader { proxy in
                topInformation
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .background {
                        ZStack {
                            cameraBackground(safeArea: proxy.safeAreaInsets)
                            cameraSquare(safeArea: proxy.safeAreaInsets)
                        }
                        .ignoresSafeArea()
                    }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    CloseButton {
                        viewModel.aborted(.canceled)
                        dismiss()
                    }
                    .tint(.white)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        #if os(macOS)
        .frame(minWidth: Self.minimumSize.width, minHeight: Self.minimumSize.height)
        #endif
        .onAppear {
            cameraDataModel.delegate = viewModel
        }
        .onDisappear {
            cameraDataModel.turnOffFlashlight()
        }
    }

    private var topInformation: some View {
        VStack(spacing: 8) {
            Group {
                Text(title)
                    .padding(.top)
                    .font(DesignSystem.Font.title2.bold())
                Text(description)
                    .font(DesignSystem.Font.subheadline)
            }
            .foregroundColor(.white)

            if let alternativeOptionLabel {
                Button {
                    viewModel.aborted(.alternativeOptions)
                    dismiss()
                } label: {
                    Text(alternativeOptionLabel)
                        .font(.subheadline)
                        .foregroundColor(.accentColor)
                }
                .padding(.top)
            }
        }
        .padding()
    }

    /// The square is in the middle of the screen from top to bottom, and in the middle of what the bars
    /// leave free from side to side: an iPhone Duo has them on one side only.
    private func scanArea(in viewSize: CGSize, safeArea: EdgeInsets) -> BarcodeScannerScanArea {
        let left = layoutDirection == .rightToLeft ? safeArea.trailing : safeArea.leading
        let side = Self.cameraSquareSize
        return BarcodeScannerScanArea(viewSize: viewSize, square: CGRect(
            x: left + (viewSize.width - safeArea.leading - safeArea.trailing - side) / 2,
            y: (viewSize.height - side) / 2,
            width: side,
            height: side
        ))
    }

    private func cameraBackground(safeArea: EdgeInsets) -> some View {
        GeometryReader { proxy in
            BarcodeScannerCameraView(
                scanArea: scanArea(in: proxy.size, safeArea: safeArea),
                model: cameraDataModel
            )
            .ignoresSafeArea()
            .frame(maxWidth: .infinity)
            .frame(maxHeight: .infinity)
            .overlay {
                Color.black.opacity(0.8)
            }
        }
    }

    /// What is on the square, put where the square is.
    private func onSquare(safeArea: EdgeInsets, @ViewBuilder content: () -> some View) -> some View {
        content()
            .frame(width: Self.cameraSquareSize, height: Self.cameraSquareSize)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.leading, safeArea.leading)
            .padding(.trailing, safeArea.trailing)
    }

    private func cameraSquare(safeArea: EdgeInsets) -> some View {
        BarcodeScannerCameraView(model: cameraDataModel, shouldStartCamera: false)
            .ignoresSafeArea()
            .frame(maxWidth: .infinity)
            .frame(maxHeight: .infinity)
            .mask {
                onSquare(safeArea: safeArea) {
                    RoundedRectangle(cornerSize: CGSize(width: 20, height: 20))
                }
            }
            .shadow(color: .haPrimary.opacity(0.8), radius: 10, x: 0, y: 0)
            .overlay {
                onSquare(safeArea: safeArea) {
                    Button(action: {
                        cameraDataModel.toggleFlashlight()
                    }, label: {
                        Image(uiImage: flashlightIcon)
                            .padding()
                            .background(Color(uiColor: .init(hex: "#384956")))
                            .mask(Circle())
                            .padding([.trailing, .bottom], DesignSystem.Spaces.two)
                    })
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                }
            }
    }
}

#Preview {
    BarcodeScannerView(title: "Scan QR-code", description: "Find the code on your device", incomingMessageId: 1)
}

final class BarcodeScannerHostingController: PlatformHostingController<BarcodeScannerView> {
    #if !os(macOS)
    // TODO: Modernization - Consider adopting `prefersInterfaceOrientationLocked` (iOS 26+)
    // as the modern replacement for orientation locking via `supportedInterfaceOrientations`.
    /// Follows the camera's rotation. A `BarcodeScannerRotationObserver`, which iOS 16 does not have.
    private var rotationObserver: AnyObject?

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        [.portrait]
    }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        updateCameraVideoOrientation()
    }

    override func viewWillTransition(
        to size: CGSize,
        with coordinator: any UIViewControllerTransitionCoordinator
    ) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: nil) { [weak self] _ in
            self?.updateCameraVideoOrientation()
        }
    }

    private func updateCameraVideoOrientation() {
        guard !Current.isMac else { return }
        let camera = rootView.cameraDataModel.camera
        if #available(iOS 17, macOS 14, *), view.window != nil {
            let apply = camera.updateVideoRotationAngle
            let device = camera.captureDevice
            rotationObserver = BarcodeScannerRotationObserver.following(device, shownIn: view.layer, apply: apply)
        }
        guard rotationObserver == nil else { return }
        camera.updateVideoOrientation(
            for: view.window?.windowScene?.effectiveGeometry.interfaceOrientation ?? .unknown
        )
    }
    #endif
}
