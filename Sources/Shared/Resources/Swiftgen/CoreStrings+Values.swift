//
//  CoreStrings+Assemble.swift
//  App
//
//  Created by Bruno Pantaleão on 04/01/2024.
//  Copyright © 2024 Home Assistant. All rights reserved.
//

import Foundation

public extension CoreStrings {
    static func getDomainStateLocalizedTitle(state: String) -> String? {
        let key = "common::state::\(state)"
        return Current.localized.core(key)
    }

    static func getEntityComponentStateLocalizedTitle(domain: String, state: String) -> String? {
        let key = "component::\(domain)::entity_component::_::state::\(state)"
        return Current.localized.core(key)
    }
}
