//
//  SoundTableViewCell.swift
//  Clock
//
//  Created by imac-3282 on 2025/7/22.
//

import UIKit

class SoundTableViewCell: UITableViewCell {
    // MARK: - IBOutlet
    @IBOutlet weak var lbSound: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        lbSound.text = nil
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
