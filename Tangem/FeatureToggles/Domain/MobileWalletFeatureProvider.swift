//
//  MobileWalletFeatureProvider.swift
//  Tangem
//
//  Created by [REDACTED_AUTHOR]
//  Copyright © 2025 Tangem AG. All rights reserved.
//

import Foundation
import SwiftUI
import TangemLocalization
import struct TangemUIUtils.AlertBinder

struct MobileWalletFeatureProvider {
    private let targetMajor = 16
    private let targetMinor = 4

    var isAvailable: Bool {
        true
    }

    private var targetVersion: OperatingSystemVersion {
        OperatingSystemVersion(majorVersion: targetMajor, minorVersion: targetMinor, patchVersion: 0)
    }

    func makeRestrictionAlert() -> AlertBinder {
        let targetVersionString = "iOS \(targetMajor).\(targetMinor)"
        let title = Localization.mobileWalletRequiresMinOsWarningTitle(targetVersionString)
        let message = Localization.mobileWalletRequiresMinOsWarningBody(targetVersionString)
        return AlertBuilder.makeAlertWithDefaultPrimaryButton(
            title: title,
            message: message,
            buttonText: Localization.commonGotIt
        )
    }
}
