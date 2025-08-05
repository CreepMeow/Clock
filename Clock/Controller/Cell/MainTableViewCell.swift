//
//  MainTableViewCell.swift
//  Clock
//
//  Created by imac-3282 on 2025/7/16.
//

import UIKit

class MainTableViewCell: UITableViewCell {

    @IBOutlet weak var lbNoon: UILabel!
    @IBOutlet weak var lbTime: UILabel!
    @IBOutlet weak var lbClock: UILabel!
    @IBOutlet weak var swTime: UISwitch!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        lbTime.text = nil
        lbClock.text = nil
        swTime.isOn = false
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
}
