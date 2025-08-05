//
//  MainViewController.swift
//  Clock
//
//  Created by imac-3282 on 2025/7/15.
//

import UIKit
import RealmSwift
import UserNotifications


class MainViewController: UIViewController, AddAlarmViewControllerDelegate, SoundViewControllerDelegate {
    func didSelectSound(_ soundName: String) {
    }
    
    // MARK: - Delegate
    // 當新增鬧鐘後，重新載入資料
    func didAddNewAlarm() {
        loadAlarms()
        tbvData.reloadData()
    }
    // 當編輯鬧鐘後，重新載入資料
    func didUpdateAlarm() {
        loadAlarms()
        tbvData.reloadData()
    }
    // 當刪除鬧鐘後，重新載入資料
    func didDeleteAlarm() {
        loadAlarms()
        tbvData.reloadData()
    }
    // 當點選鬧鐘音效頁面後，回傳選擇的音效名稱
    func didTapPushToSound() {
        let soundVC = SoundViewController()
        soundVC.delegate = self
        navigationController?.pushViewController(soundVC, animated: true)
    }
    
    // MARK: - IBOutlet
    @IBOutlet weak var tbvData: UITableView!
    // MARK: - Proprtty
    
    // MARK: - LifeCycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUI()
        setupNavigationBar()
        requestNotificationPermission()
        // 載入鬧鐘資料
        NotificationCenter.default.addObserver(self, selector: #selector(showAlarmAlert(_:)), name: NSNotification.Name("AlarmDidFire"), object: nil)
        loadAlarms()
        tbvData.reloadData()
        
        }
    // MARK: - UI Setting
    func setupNavigationBar() {
        navigationController?.navigationBar.barTintColor = .systemGray6
        // 利用UIImage設定右邊的按鈕為加號的圖案，讓後設定他的動作為`addTapped`的function
        navigationItem.rightBarButtonItem =
        UIBarButtonItem(image: UIImage(systemName: "plus"),
                                        style: .plain,
                                        target: self,
                                        action: #selector(addTapped))
        // 左邊按鈕則是用title設定他的文字為編輯，並設定他的動作為`editTapped`
        navigationItem.leftBarButtonItem =
        UIBarButtonItem(title: "編輯",
                        style: .plain,
                        target: self,
                        action: #selector(editTapped))
        // 設定成我誠品畫面中的那樣，並且當中間tableView存放鬧鐘的地方往上滑動時，他會變為在左右 Button 的中間
        navigationController?.navigationBar.prefersLargeTitles = true
        // 然後再設定我們需要他顯示什麼字，比如我們設定的字為鬧鐘
        navigationItem.title = "鬧鐘"
    }
    func setUI() {
        tbvData.dataSource = self
        tbvData.delegate = self
        tbvData?.register(UINib(nibName: "MainTableViewCell", bundle: nil),forCellReuseIdentifier: "MainTableViewCell")
    }
    //請求通知權限
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            // 請求成功印出成功獲取
            if granted {
                print("Notification permission granted")
                
            // 請求失敗印出獲取失敗
            } else {
                print("Notification permission denied")
            }
        }
    }
    // MARK: - IBAcion
    // 當點選右上角的加號按鈕時，會跳出新增鬧鐘的畫面
    @objc func addTapped() {
        let addAlarmVC = AddAlarmViewController()
        addAlarmVC.delegate = self
        let navController = UINavigationController(rootViewController: addAlarmVC)
        self.present(navController, animated: true)
    }
    // 首先我們要建立一個 isEditing 參數
    var isEdting: Bool = false
    // 當點選左上角的編輯按鈕時，會切換編輯模式
    @objc func editTapped() {
        isEdting.toggle()
        tbvData.setEditing(isEdting, animated: true)
        
        // 利用剛開始設定的布林參數做變動
        navigationItem.leftBarButtonItem?.title = isEdting ? "完成" : "編輯"
        
        // 遍歷所有當前可見的表格視圖單元格，並將其隱藏的開關控件設置為編輯狀態。
        tbvData.visibleCells.forEach { cell in
            if let switchControl = (cell as? MainTableViewCell)?.swTime {
                switchControl.isHidden = isEdting
            }
        }
    }
    // 當鬧鐘響起時，顯示一個警告對話框
    @objc func showAlarmAlert(_ notification: Notification) {
        print("收到 AlarmDidFire 通知")
        guard let noti = notification.object as? UNNotification else { return }
        let content = noti.request.content
        let alert = UIAlertController(title: content.title, message: content.body, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "確定", style: .default))
        present(alert, animated: true)
    }
    // 當開關切換時，更新鬧鐘的狀態
    @objc func alarmSwitchChange(_ sender: UISwitch) {
        let row = sender.tag
        let alarm = alarms[row]
        print("開關切換：第 \(row) 筆，狀態為 \(sender.isOn)")

        // 更新 Realm 中的開關狀態（如有需要）
        let realm = try! Realm()
        try! realm.write {
            alarm.isEnabled = sender.isOn
            }

        // 這裡也可以加上啟動/取消通知的程式碼
    }
    // MARK: - Function
    // 刪除鬧鐘的功能
    // alarms是用來存放所有鬧鐘的陣列
    var alarms: [AlarmData] = []
    // 刪除指定的鬧鐘
    func deleteAlarm(_ alarm: AlarmData, at indexPath: IndexPath) {
        let realm = try! Realm()

        // 刪除鬧鐘相關的通知
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [alarm.creatTime])
        
        for index in 0..<7 {
            UNUserNotificationCenter.current().removePendingNotificationRequests(
                withIdentifiers: ["\(alarm.creatTime)_\(index)"]
            )
        }
        
        // 刪除Realm資料庫中的鬧鐘
        try! realm.write {
            realm.delete(alarm)
        }
        
        // 移除alarms中的鬧鐘並更新tableView
        alarms.remove(at: indexPath.row)
        tbvData.deleteRows(at: [indexPath], with: .fade)
    }

    
    // 載入Realm中的鬧鐘資料
    func loadAlarms() {
        let realm = try! Realm()
        let results = realm.objects(AlarmData.self).sorted(byKeyPath: "alarmTime", ascending: true)
        alarms = Array(results)
    }
    
}
// MARK: - Extexsions

extension MainViewController: UITableViewDelegate, UITableViewDataSource {
    
    // 設定tableView有幾個section
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    // 設定每個section裡有多少row
    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        // 根據新增的鬧鐘數量決定有多少row
        return alarms.count
    }
    
    /// 設定tableView每個cell要顯示的內容
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MainTableViewCell", for: indexPath) as! MainTableViewCell
        let alarm = alarms[indexPath.row]

        // 12小時制時間顯示
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_TW")
        formatter.dateFormat = "HH:mm"
        let date = formatter.date(from: alarm.alarmTime) ?? Date()
        formatter.dateFormat = "a" // 上午/下午
        let noonString = formatter.string(from: date)
        formatter.dateFormat = "hh:mm" // 時間
        let timeString = formatter.string(from: date)
        cell.lbNoon.text = noonString
        cell.lbTime.text = timeString
        // 標籤與重複內容
        let name = alarm.name.isEmpty ? "鬧鐘" : alarm.name
        let daysOfWeek = ["週日", "週一", "週二", "週三", "週四", "週五", "週六"]
        let selectedDays = alarm.repeatDays.enumerated().filter { $0.1 }.map { $0.0 }
        let repeatTitle: String
        if selectedDays.count == 2 && selectedDays.contains(0) && selectedDays.contains(6) {
            repeatTitle = "假日"
        } else if selectedDays.count == 5 && selectedDays == [1,2,3,4,5] {
            repeatTitle = "平日"
        } else if selectedDays.count == 0 {
            repeatTitle = "永不"
        } else if selectedDays.count == 7 {
            repeatTitle = "每天"
        } else {
            let selectedNames = selectedDays.map { daysOfWeek[$0] }
            repeatTitle = selectedNames.joined(separator: "、")
        }
        cell.lbClock.text = "\(name)・\(repeatTitle)"

        // 開關
        cell.swTime.isOn = alarm.isEnabled
        cell.swTime.tag = indexPath.row
        cell.swTime.addTarget(self, action: #selector(alarmSwitchChange(_:)), for: .valueChanged)
        cell.swTime.isHidden = isEditing

        // 移除箭頭
        cell.accessoryType = .none
        return cell
    }
    // 處理點選某一個row的動作
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // 允許該section的row被選擇
        tableView.allowsSelection = true
        tableView.deselectRow(at: indexPath, animated: true)
        
        // 取得選擇的鬧鐘
        let alarm = alarms[indexPath.row]
        let editAlarmVC = AddAlarmViewController(nibName: "AddAlarmViewController", bundle: nil)
        
        // 將選中的鬧鐘資料傳遞到編輯頁面
        editAlarmVC.alarmToEdit = alarm
        editAlarmVC.selectedSound = alarm.sound
        editAlarmVC.delegate = self
        
        // 顯示編輯頁面
        let navController = UINavigationController(rootViewController: editAlarmVC)
        self.present(navController, animated: true, completion: nil)
    }
    
    // 處理進入編輯模式後刪除row的動作
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let alarm = alarms[indexPath.row]
            deleteAlarm(alarm, at: indexPath)
        }
    }
    
    // 左滑刪除的功能
    func tableView(_ tableView: UITableView,
    trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) ->
    UISwipeActionsConfiguration? {
    
        let deleteAction = UIContextualAction(style: .destructive, title: "刪除") {
            [weak self] (_, _, completionHandler) in
            
            guard let self = self else { return }
            let alarm = self.alarms[indexPath.row]
            self.deleteAlarm(alarm, at: indexPath)
            completionHandler(true)
        }
        
        // 設定刪除按鈕背景顏色
        deleteAction.backgroundColor = .red
        
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

