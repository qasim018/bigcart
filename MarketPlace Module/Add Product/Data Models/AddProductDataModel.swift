//
//  AddProductDataModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 30/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

struct AddProductDataModel {
    
    var general:Bool = false
    var data:Bool = false
    var links:Bool = false
    var attribute:Bool = false
    var options:Bool = false
    var discount:Bool = false
    var special:Bool = false
    var images:Bool = false
    var custom_field:Bool = false
    
    init?(data: JSON) {
        self.general = data["mp_allowed_product_tab"]["general"].boolValue
        self.data = data["mp_allowed_product_tab"]["data"].boolValue
        self.links = data["mp_allowed_product_tab"]["links"].boolValue
        self.attribute = data["mp_allowed_product_tab"]["attribute"].boolValue
        self.options = data["mp_allowed_product_tab"]["options"].boolValue
        self.discount = data["mp_allowed_product_tab"]["discount"].boolValue
        self.special = data["mp_allowed_product_tab"]["special"].boolValue
        self.images = data["mp_allowed_product_tab"]["images"].boolValue
        self.custom_field = false //data["mp_allowed_product_tab"]["custom-field"].boolValue
    }
    
    func sections() -> [String] {
        var sections = [String]()
        
        if self.general{
            sections.append(ProductsMenu.general.rawValue)
        }
        if self.data{
            sections.append(ProductsMenu.data.rawValue)
        }
        if self.links{
            sections.append(ProductsMenu.links.rawValue)
        }
        if self.attribute{
            sections.append(ProductsMenu.attributes.rawValue)
        }
        if self.options{
            sections.append(ProductsMenu.option.rawValue)
        }
        if self.discount{
            sections.append(ProductsMenu.discount.rawValue)
        }
        if self.special{
            sections.append(ProductsMenu.special.rawValue)
        }
        if self.images{
            sections.append(ProductsMenu.images.rawValue)
        }
        if self.custom_field{
            sections.append(ProductsMenu.customfield.rawValue)
        }
        
        return sections
    }
}
