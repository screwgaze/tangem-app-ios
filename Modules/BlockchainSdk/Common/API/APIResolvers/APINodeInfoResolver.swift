//
//  APINodeInfoResolver.swift
//  BlockchainSdk
//
//  Created by [REDACTED_AUTHOR]
//  Copyright © 2024 Tangem AG. All rights reserved.
//

import Foundation

struct APINodeInfoResolver {
    let blockchain: Blockchain
    let keysConfig: BlockchainSdkKeysConfig

    func resolve(for providerType: NetworkProviderType) -> NodeInfo? {
        switch providerType {
        case .public(let link):
            return PublicAPIResolver(blockchain: blockchain)
                .resolve(for: link)
        case .blink:
            guard isConfigured(keysConfig.blinkApiKey) else { return nil }
            return BlinkAPIResolver(keysConfig: keysConfig)
                .resolve(for: blockchain)
        case .nowNodes:
            guard isConfigured(keysConfig.nowNodesApiKey) else { return nil }
            return NowNodesAPIResolver(apiKey: keysConfig.nowNodesApiKey)
                .resolve(for: blockchain)
        case .quickNode:
            return QuickNodeAPIResolver(keysConfig: keysConfig)
                .resolve(for: blockchain)
        case .getBlock:
            return GetBlockAPIResolver(credentials: keysConfig.getBlockCredentials)
                .resolve(for: blockchain)
        case .infura:
            guard isConfigured(keysConfig.infuraProjectId) else { return nil }
            return InfuraAPIResolver(keysConfig: keysConfig)
                .resolve(for: blockchain)
        case .ton:
            return TONAPIResolver(keysConfig: keysConfig)
                .resolve(blockchain: blockchain)
        case .tron:
            return TronAPIResolver(keysConfig: keysConfig)
                .resolve(blockchain: blockchain)
        case .adalite, .tangemRosetta:
            return CardanoAPIResolver()
                .resolve(providerType: providerType, blockchain: blockchain)
        case .tangemChia, .fireAcademy, .tangemChia3:
            return ChiaAPIResolver(keysConfig: keysConfig)
                .resolve(providerType: providerType, blockchain: blockchain)
        case .arkhiaHedera:
            guard isConfigured(keysConfig.hederaArkhiaApiKey) else { return nil }
            return HederaAPIResolver(keysConfig: keysConfig)
                .resolve(providerType: providerType, blockchain: blockchain)
        case .kaspa:
            return KaspaAPIResolver(keysConfig: keysConfig)
                .resolve(blockchain: blockchain)
        case .onfinality:
            guard isConfigured(keysConfig.bittensorOnfinalityKey) else { return nil }
            return OnfinalityAPIResolver(keysConfig: keysConfig)
                .resolve()
        case .dwellir:
            guard isConfigured(keysConfig.dwellirApiKey) || isConfigured(keysConfig.bittensorDwellirKey) else { return nil }
            return DwellirAPIResolver(keysConfig: keysConfig)
                .resolve(for: blockchain)
        case .koinosPro:
            guard isConfigured(keysConfig.koinosProApiKey) else { return nil }
            return KoinosAPIResolver(keysConfig: keysConfig)
                .resolve(blockchain: blockchain)
        case .tangemAlephium:
            guard isConfigured(keysConfig.tangemAlephiumApiKey) else { return nil }
            return AlephiumAPIResolver(keysConfig: keysConfig)
                .resolve(providerType: .tangemAlephium, blockchain: blockchain)
        case .blockchair, .blockcypher, .solana:
            return nil
        case .tatum:
            guard isConfigured(keysConfig.tatumApiKey) else { return nil }
            return TatumAPIResolver(keysConfig: keysConfig)
                .resolve(providerType: providerType, blockchain: blockchain)
        case .alchemy:
            guard isConfigured(keysConfig.alchemyApiKey) else { return nil }
            return AlchemyAPIResolver(apiKey: keysConfig.alchemyApiKey)
                .resolve(for: blockchain)
        case .mock:
            return MockAPIResolver()
                .resolve(providerType: providerType, blockchain: blockchain)
        }
    }

    private func isConfigured(_ apiKey: String) -> Bool {
        !apiKey.isEmpty && apiKey != "PLACEHOLDER"
    }
}
