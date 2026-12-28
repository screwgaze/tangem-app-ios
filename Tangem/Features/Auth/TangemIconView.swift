//
//  TangemIconView.swift
//  Tangem
//
//  Created by [REDACTED_AUTHOR]
//  Copyright © 2024 Tangem AG. All rights reserved.
//

import SwiftUI
import TangemAssets

struct TangemIconView: View {
    var body: some View {
        Text("Tresor")
            .font(.system(size: 36, weight: .bold))
            .frame(height: 96)
    }

    static var namespaceId: String { "TangemIconViewAuth" }
}
