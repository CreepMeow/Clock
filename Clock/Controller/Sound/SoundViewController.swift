//
//  SoundViewController.swift
//  Clock
//
//  Created by imac-3282 on 2025/7/16.
//

import UIKit
import AVFoundation

protocol SoundViewControllerDelegate: AnyObject {
    func didSelectSound(_ soundName: String)
}
class SoundViewController: UIViewController {
    
    // MARK: - IBOutlet
    @IBOutlet weak var tbvSound: UITableView!
    // MARK: - Proprtty
    weak var delegate: SoundViewControllerDelegate?
    let sounds = ["馬林巴琴", "鬼畜", "雷達", ]
    var selectedSoundIndex: Int = 0
    var audioPlayer: AVAudioPlayer?
    var currentSelectedSound: String?
    // MARK: - LifeCycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        if let currentSound = currentSelectedSound,
           let index = sounds.firstIndex(of: currentSound) {
            selectedSoundIndex = index
        }
    }
    // MARK: - UI Setting
    func setupUI() {
        title = "提示聲"
        tbvSound.register(UINib(nibName: "SoundTableViewCell", bundle: nil), forCellReuseIdentifier: "SoundTableViewCell")
        tbvSound.delegate = self
        tbvSound.dataSource = self
    }
    // MARK: - IBAcion
        
    // MARK: - Function
    // 播放音效
    func playSound(named name: String) {
       guard let url = Bundle.main.url(forResource: name, withExtension: "mp3") else { return }
       do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
        } catch {
            print("無法播放音效: \(error.localizedDescription)")
        }
    }
}
    // MARK: - Extexsions
    extension SoundViewController: UITableViewDelegate, UITableViewDataSource {
        // 返回音效數量
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            return sounds.count
        }
        // 返回每個音效的cell
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SoundTableViewCell", for: indexPath) as! SoundTableViewCell
            cell.lbSound.text = sounds[indexPath.row]
            cell.accessoryType = indexPath.row == selectedSoundIndex ? .checkmark : .none
            return cell
        }
        // 當選擇某個音效時，更新選擇的音效並播放
        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
                selectedSoundIndex = indexPath.row
                delegate?.didSelectSound(sounds[selectedSoundIndex])
                tableView.reloadData()
                playSound(named: sounds[selectedSoundIndex])
            }
    }
