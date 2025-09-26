//
//  ViewController.swift
//  test
//
//  Created by EzioChan on 2025/2/14.
//

import UIKit
import JLLogHelper
import JLBmpConvertKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        let path = Bundle.main.path(forResource: "IMG_6641", ofType: "JPG")
        let data = try? Data(contentsOf: URL(fileURLWithPath: path ?? ""))
        JLLogManager.logLevel(.DEBUG, content: "before size:\(data?.count ?? 0)")
        guard let image = UIImage(data: data ?? Data()) else { return }
        let option = JLBmpConvertOption()
        option.convertType = .type707N_RBG
        
        let result = JLBmpConvert.convert(option, image: image)
        JLLogManager.logLevel(.DEBUG, content: "\(result.result),size:\(result.buf_size),compression:\(result.compress_mode),pixelformat:\(result.pixel_format)")
    }
   
}

