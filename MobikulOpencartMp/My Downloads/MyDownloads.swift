//
//  MyDownloads.swift
//  OpenCartApplication
//
//  Created by Kunal Parsad on 04/09/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit
import Alamofire

class MyDownloads: UIViewController {
    
    @IBOutlet weak var downloadTableView: UITableView!
    
    let defaults = UserDefaults.standard
    var pageNumber:Int = 1
    var myDownloadViewModel:MyDownloadViewModel!
    let documentInteractionController = UIDocumentInteractionController()
    
    lazy var emptyView: EmptyNewAddressView = {
        let view = EmptyNewAddressView(frame: self.view.frame);
        view.emptyImages.image = UIImage(named: "inbox 1")!
        view.addressButton.setTitle("browsecategory".localized, for: .normal)
        view.labelMessage.text = "emptydownloadmessgae".localized
        view.addressButton.isHidden = true
        view.childView.layer.addBasicShadow(cornerRadius: 10)
        self.view.addSubview(view)
        return view
    }()
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        self.downloadTableView.separatorStyle = .none
        self.downloadTableView.backgroundColor = UIColor.clear
        self.navigationController?.isNavigationBarHidden = false
        self.navigationItem.title = NetworkManager.sharedInstance.language(key: "downloads");
        let sessionId = defaults.object(forKey:"wk_token")
        if(sessionId == nil){
            loginRequest();
        }
        else{
            callingHttppApi();
        }
        emptyView.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    //MARK:- API Request
    func loginRequest(){
        var loginRequest = [String:String]();
        loginRequest["apiKey"] = API_USER_NAME;
        loginRequest["apiPassword"] = API_KEY.md5;
        if self.defaults.object(forKey: "language") != nil{
            loginRequest["language"] = self.defaults.object(forKey: "language") as? String;
        }
        if self.defaults.object(forKey: "currency") != nil{
            loginRequest["currency"] = self.defaults.object(forKey: "currency") as? String;
        }
        if self.defaults.object(forKey: "customer_id") != nil{
            loginRequest["customer_id"] = self.defaults.object(forKey: "customer_id") as? String;
        }
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                self.defaults.synchronize();
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
                
            }
        }
    }
    
    func callingHttppApi() {
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader( )
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["page"] = "\(pageNumber)";
        NetworkManager.sharedInstance.callingHttpRequest(
            params:requstParams,
            apiname:"customer/getDownloadInfo",
            cuurentView: self)
        {success,responseObject in
            if success == 1 {
                NetworkManager.sharedInstance.dismissLoader()
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool;
                    if fault == true{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    }
                } else {
                    self.view.isUserInteractionEnabled = true
                    self.myDownloadViewModel = MyDownloadViewModel(data:JSON(dict))
                    self.doFurtherProcessingWithResult()
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
    }
    
    func doFurtherProcessingWithResult() {
        if myDownloadViewModel.getMyDownloadData.count > 0 {
            downloadTableView.delegate  = self
            downloadTableView.dataSource = self
            downloadTableView.reloadData()
            self.downloadTableView.isHidden = false
            self.emptyView.isHidden = true
        } else {
            self.downloadTableView.isHidden = true
            self.emptyView.isHidden = false
        }
    }
    
    
    @objc func downloadClick(sender: UIButton){
        NetworkManager.sharedInstance.showLoader()
        let fileName = myDownloadViewModel.getMyDownloadData[sender.tag].file
        let url = myDownloadViewModel.getMyDownloadData[sender.tag].url
        self.load(url: URL(string: url)!, name: fileName)
    }
    
    //MARK:- File Download
    func load(url: URL, name:String) {
        let destination = DownloadRequest.suggestedDownloadDestination(for: .documentDirectory)
        Alamofire.download(
            url,
            method: .post,
            encoding: JSONEncoding.default,
            headers: nil,
            to: destination).downloadProgress(closure: { (progress) in
                #if DEBUG
                print(progress)
                #endif
            }).response(completionHandler: { (DefaultDownloadResponse) in
                NetworkManager.sharedInstance.dismissLoader()
                guard let statusCode = (DefaultDownloadResponse.response)?.statusCode, statusCode != 404 else{
                    NetworkManager.sharedInstance.showWarningSnackBar(msg: "nofilefound".localized)
                    return
                }
                do{
                    let largeImageData = try Data(contentsOf: DefaultDownloadResponse.destinationURL!.absoluteURL)
                    let documentsDirectoryURL = try! FileManager().url(
                        for: .documentDirectory,
                        in: .userDomainMask,
                        appropriateFor: nil,
                        create: true)
                    let fileURL = documentsDirectoryURL.appendingPathComponent(name)
                    
                    if !FileManager.default.fileExists(atPath: fileURL.path) {
                        do {
                            try largeImageData.write(to: fileURL)
                            self.showDownloadCompletedAlert(fileURL: fileURL,
                                                            message: "filesavemessage".localized)
                        } catch {
                            print(error)
                        }
                    } else {
                        NetworkManager.sharedInstance.dismissLoader()
                        self.showDownloadCompletedAlert(fileURL: fileURL,
                                                        message: "opensavefile".localized)
                    }
                } catch {
                    print(error)
                }
            })
    }
    
    fileprivate func showDownloadCompletedAlert(fileURL: URL, message: String) {
        let AC = UIAlertController(title: "success".localized,
                                   message: message,
                                   preferredStyle: .alert)
        let okBtn = UIAlertAction(title: "open".localized,
                                  style: .default
        ){ [weak self] _ in
            self?.showDownloadedFile(fileURL: fileURL)
        }
        let noBtn = UIAlertAction(title: "cancel".localized,
                                  style: .destructive,
                                  handler: nil)
        AC.addAction(okBtn)
        AC.addAction(noBtn)
        self.present(AC, animated: true, completion: nil)
    }
    
    func showDownloadedFile(fileURL: URL) {
//        share(url: fileURL)
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "ShowDownloadFile") as? ShowDownloadFile
        vc?.documentUrl = fileURL
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    func share(url: URL) {
        documentInteractionController.url = url
        documentInteractionController.uti = url.typeIdentifier ?? "public.data, public.content"
        documentInteractionController.name = url.localizedName ?? url.lastPathComponent
        documentInteractionController.presentOptionsMenu(from: view.frame, in: view, animated: true)
    }
}

extension MyDownloads: TableViewMethods {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat{
        return 170
    }
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return myDownloadViewModel.getMyDownloadData.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let CellIdentifier: String = "cell"
        tableView.register(UINib(nibName: "DownloadTableViewCell", bundle: nil), forCellReuseIdentifier: "cell")
        let cell:DownloadTableViewCell = tableView.dequeueReusableCell(withIdentifier: CellIdentifier) as! DownloadTableViewCell
        cell.orderID.text = NetworkManager.sharedInstance.language(key: "orderid")+" : "+myDownloadViewModel.getMyDownloadData[indexPath.row].orderId
        cell.nameValue.text = myDownloadViewModel.getMyDownloadData[indexPath.row].name
        cell.sizeValue.text = myDownloadViewModel.getMyDownloadData[indexPath.row].size
        cell.dateValue.text = myDownloadViewModel.getMyDownloadData[indexPath.row].date
        cell.downloadButton.tag = indexPath.row
        cell.downloadButton.addTarget(self, action: #selector(downloadClick(sender:)), for: .touchUpInside)
        return cell
    }
    
}
