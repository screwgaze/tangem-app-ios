//
//  WelcomeViewModel.swift
//  Tangem
//
//  Created by [REDACTED_AUTHOR]
//  Copyright © 2026 Tangem AG. All rights reserved.
//

import Combine
import Foundation

final class WelcomeViewModel: ObservableObject {
    @Injected(\.welcomeEntryReasonProvider)
    private var entryReasonProvider: WelcomeEntryReasonProviding

    @Injected(\.welcomeAnalyticsProvider)
    private var analytics: WelcomeAnalyticsProvider

    /// Active welcome headline scene (kept on `.store` without hardware promo video cycling).
    @Published private(set) var scene: WelcomeScene? = .store

    @Published private(set) var isProcessing = false

    let videoBackground: VideoBackground

    private weak var coordinator: WelcomeRoutable?

    init(
        coordinator: WelcomeRoutable,
        videoProvider: WelcomeBackgroundVideoProviding
    ) {
        self.coordinator = coordinator

        videoBackground = .shared(
            LoopingVideoBackgroundViewModel(provider: WelcomeLoopingVideoProvider(urlProvider: videoProvider))
        )
    }

    func onFirstAppear() {
        if let entryReason = entryReasonProvider.consumeEntryReason() {
            analytics.logIntroductionProcessScreenOpened(entryReason: entryReason)
        }
    }

    func onCreateWalletTap() {
        analytics.logCreateWalletButton()
        coordinator?.openCreateWallet()
    }

    func onExistingWalletTap() {
        analytics.logIHaveWalletButton()
        coordinator?.openExistingWallet()
    }

    func onBuyTangemTap() {
        coordinator?.openBuyTangem()
    }

    func onLegalLinkTap(_ url: URL) {
        let document = WelcomeLegalDocument(url: url)
        analytics.logLegalOpened(document: document.analyticsValue)
        coordinator?.openLegal(document: document)
    }

    func set(isProcessing: Bool) {
        self.isProcessing = isProcessing
    }
}

// MARK: - VideoBackground

extension WelcomeViewModel {
    enum VideoBackground {
        case shared(LoopingVideoBackgroundViewModel)

        var playbackTime: AnyPublisher<TimeInterval, Never> {
            switch self {
            case .shared(let viewModel): viewModel.playbackTime
            }
        }
    }
}
