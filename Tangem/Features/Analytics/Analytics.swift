//
//  Analytics.swift
//  Tangem
//
//  Created by [REDACTED_AUTHOR]
//  Copyright © 2020 Smart Cash AG. All rights reserved.
//

import Foundation
import BlockchainSdk
import TangemSdk
import TangemFoundation
import TangemFirebaseDynamicShim

class Analytics {
    @Injected(\.analyticsContext) private static var analyticsContext: AnalyticsSessionContext
    @Injected(\.openTelemetryWrapper) private static var openTelemetryWrapper: OpenTelemetryWrapper

    private static let firebaseLoggingQueue = DispatchQueue(
        label: "com.tangem.Analytics.firebaseLoggingQueue",
        target: .global(qos: .utility)
    )

    // MARK: - Others

    static func logTopUpIfNeeded(balance: Decimal, for userWalletId: UserWalletId, contextParams: Analytics.ContextParams = .default) {
        let hasPreviousPositiveBalance = analyticsContext.value(forKey: .hasPositiveBalance, scope: .userWallet(userWalletId)) as? Bool

        // Send only first topped up event. Do not send the event to analytics on following topup events.
        if balance > 0, hasPreviousPositiveBalance == false {
            logEventInternal(
                .toppedUp,
                analyticsSystems: .all,
                contextParams: contextParams
            )
            analyticsContext.set(value: true, forKey: .hasPositiveBalance, scope: .userWallet(userWalletId))
        } else if hasPreviousPositiveBalance == nil { // Do not save in a withdrawal case
            // Register the first app launch with balance.
            analyticsContext.set(value: balance > 0, forKey: .hasPositiveBalance, scope: .userWallet(userWalletId))
        }
    }

    static func logScanError(_ error: Error, source: Analytics.ScanErrorsSource, contextParams: Analytics.ContextParams = .default) {
        let error = error.toTangemSdkError()

        Analytics.log(
            event: .scanErrors,
            params: [
                .errorCode: "\(error.code)",
                .errorMessage: error.localizedDescription,
                .source: source.parameterValue.rawValue,
            ],
            contextParams: contextParams
        )
    }

    // MARK: - Common

    static func log(
        _ event: Event,
        params: [ParameterKey: ParameterValue] = [:],
        analyticsSystems: [Analytics.AnalyticsSystem] = .defaultSystems,
        contextParams: Analytics.ContextParams = .default,
        limit: Analytics.EventLimit = .unlimited
    ) {
        log(
            event: event,
            params: params.mapValues { $0.rawValue },
            analyticsSystems: analyticsSystems,
            contextParams: contextParams,
            limit: limit
        )
    }

    static func log(
        event: Event,
        params: [ParameterKey: String],
        analyticsSystems: [Analytics.AnalyticsSystem] = .defaultSystems,
        contextParams: Analytics.ContextParams = .default,
        limit: Analytics.EventLimit = .unlimited,
        otelParamOverrides: [ParameterKey: String] = [:]
    ) {
        assert(event.canBeLoggedDirectly)

        logEventInternal(
            event,
            params: params,
            analyticsSystems: analyticsSystems,
            contextParams: contextParams,
            limit: limit,
            otelParamOverrides: otelParamOverrides
        )
    }

    static func debugLog(eventInfo: any AnalyticsDebugEvent, contextParams: Analytics.ContextParams = .default) {
        logInternal(
            eventInfo.title,
            params: eventInfo.analyticsParams,
            contextParams: contextParams,
            analyticsSystems: [.crashlytics]
        )
    }

    // MARK: - Private

    fileprivate static func log(error: Error, params: [ParameterKey: String] = [:]) {
        // Telemetry and third-party crash reporting disabled for personal wallet build.
    }

    private static func assertCanSend(event: Event, limit: EventLimit) -> Bool {
        false
    }

    private static func logEventInternal(
        _ event: Event,
        params: [ParameterKey: String] = [:],
        analyticsSystems: [Analytics.AnalyticsSystem] = .defaultSystems,
        contextParams: Analytics.ContextParams,
        limit: Analytics.EventLimit = .unlimited,
        otelParamOverrides: [ParameterKey: String] = [:]
    ) {
        // Analytics disabled for personal wallet build.
    }

    private static func logInternal(
        _ event: String,
        params: [String: Any] = [:],
        contextParams: Analytics.ContextParams,
        analyticsSystems: [Analytics.AnalyticsSystem],
        otelParamOverrides: [ParameterKey: String] = [:]
    ) {
        // Analytics disabled for personal wallet build.
    }

    private static func logFirebaseInternal(_ event: String, params: [String: Any]) {
        // Firebase Analytics disabled for personal wallet build.
    }
}

// MARK: - Private

private extension Dictionary where Key == Analytics.ParameterKey, Value == String {
    var dictionaryParams: [String: Any] {
        var convertedParams = [String: Any]()
        forEach { convertedParams[$0.key.rawValue] = $0.value }
        return convertedParams
    }
}

private extension Analytics.Event {
    var canBeLoggedDirectly: Bool {
        switch self {
        case .toppedUp,
             .purchased:
            return false
        default:
            return true
        }
    }
}

// MARK: - Error extension

extension Analytics {
    static func error(error: Error) {
        self.error(error: error, params: [Analytics.ParameterKey: String]())
    }

    static func error(error: Error, params: [Analytics.ParameterKey: Analytics.ParameterValue]) {
        self.error(error: error, params: params.mapValues { $0.rawValue })
    }

    static func error(error: Error, params: [Analytics.ParameterKey: String]) {
        guard !error.toTangemSdkError().isUserCancelled else {
            return
        }

        Analytics.log(error: error, params: params)
    }
}
