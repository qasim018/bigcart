//
//  AllControllers.swift
//  Pickandgoshopping
//
//  Created by himanshu on 17/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

enum AllControllers: String {
    
    case signin = "SignInViewController"
    case orderDetail = "OrderDetailViewController"
    case productDetail = "ProductDetailViewController"
    case generalFormViewController = "GeneralFormViewController"
    case dataFormViewController = "DataFormViewController"
    case attributesFormViewController = "AttributesFormViewController"
    case addEditAttributeViewController = "AddEditAttributeViewController"
    case discountListViewController = "DiscountListViewController"
    case discountAddEditViewController = "DiscountAddEditViewController"
    case specialAddEditViewController = "SpecialAddEditViewController"
    case imagesViewController = "ImagesViewController"
    case deleteImagePopUp = "deleteImagePopUp"
    case chooseImagesViewController = "ChooseImagesViewController"
    case specialViewController = "SpecialViewController"
    case linksViewController = "LinksViewController"
    case optionsViewController = "OptionsViewController"
    
}

enum ApiName {
    case getMenus
    case setGeneral
    case getGeneral
    case setDataForm
    case getDataForm
    case setAttributeForm
    case getAttributeForm
    case setDiscountForm
    case getDiscountForm
    case setImagesForm
    case getImagesForm
    case setSpecialForm
    case getSpecialForm
    case setLinksForm
    case getLinksForm
    case getLinksFilterSearchData
    case getManufacturer
    case getAttributes
    case setOptionsForm
    case getOptionsForm
    case getLinksCategory
    case saveWholeData
}

enum fromVC {
    case links
    case downloads
    case related
    case options
    case category
}

enum optionType {
    case radio
    case checkbox
    case date
    case datetime
    case time
    case select
    case text
    case textarea
    case file
}
