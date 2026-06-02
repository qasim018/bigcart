//
//  Search+textFieldDelegate.swift
//  bigcart
//
//  Created by Reham Ayman on 25/10/2023.
//

import UIKit






extension SearchSuggestion: UISearchDisplayDelegate, UISearchBarDelegate {
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
          if searchText.count > 0  {
              searchBar.isLoading = true
              searchtext = searchText;
              NetworkManager.sharedInstance.removePreviousNetworkCall()
              callingHttppApi()
          }else{
              searchBar.isLoading = false
              suggestionTableView.isHidden = true
          }
      }
      
      func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
          self.searchQuery = searchBar.text!
          if searchQuery.count > 0{
              if defaults.object(forKey: "recentsearch") != nil{
                  let storeData = defaults.object(forKey: "recentsearch") as! NSArray
                  if !storeData.contains(self.searchQuery){
                      var local:NSArray = [self.searchQuery]
                      local = local.addingObjects(from:storeData as! [Any]) as NSArray
                      self.defaults.set(local, forKey: "recentsearch")
                      self.defaults.synchronize()
                  }
              }else{
                  let local:NSArray = [self.searchQuery]
                  self.defaults.set(local, forKey: "recentsearch")
                  self.defaults.synchronize()
              }
              categoryType = "search"
              categoryId = ""
              self.performSegue(withIdentifier:"productcategory" , sender: self)
          }
      }
      
      func searchBarCancelButtonClicked(_ searchBar: UISearchBar){
          navigationController?.popViewController(animated: true)
      }
}
