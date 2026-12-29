//
//  JailbreakWarningUtil.swift
//  TangemApp
//
//  Created by [REDACTED_AUTHOR]
//  Copyright © 2025 Tangem AG. All rights reserved.
//

import TangemFoundation

struct JailbreakWarningUtil {
    private let rtcUtil = RTCUtil()

    func shouldShowWarning() -> Bool {
        false
    }

    func setWarningShown() {
        AppSettings.shared.jailbreakWarningWasShown = true
    }
}
