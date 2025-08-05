//
//  AddAlarmTableViewCell.swift
//  Clock
//
//  Created by imac-3282 on 2025/7/21.
//

import UIKit

class AddAlarmTableViewCell: UITableViewCell {
    @IBOutlet weak var lbAddAlarm: UILabel!
    @IBOutlet weak var swAddAlarm: UISwitch!
    @IBOutlet weak var txfRename: UITextField!
    
    @IBOutlet weak var lbPushToRepoeat: UILabel!
    @IBOutlet weak var lbPushToSound: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        lbAddAlarm.text = nil
        swAddAlarm.isOn = false
        txfRename.text = nil
        lbPushToRepoeat.text = nil
        lbPushToSound.text = nil
    
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
}

