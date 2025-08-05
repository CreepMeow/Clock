//
//  AddAlarmViewController.swift
//  Clock
//
//  Created by imac-3282 on 2025/7/16.
//

import UIKit
import RealmSwift

protocol AddAlarmViewControllerDelegate: AnyObject {
    func didAddNewAlarm()
    func didUpdateAlarm()
    func didDeleteAlarm()
}

class AddAlarmViewController: UIViewController, UITextFieldDelegate {
    // MARK: - Properties
    static let identifier = "AddAlarmViewController"
    // MARK: - IBOutlet
    
    @IBOutlet weak var DatePicker: UIDatePicker!
    @IBOutlet weak var tbvAddAlarm: UITableView!
    @IBOutlet weak var btnDelete: UIButton!

    
    // MARK: - Proprtty
    weak var delegate: AddAlarmViewControllerDelegate?
    var repeatDays: [Bool] = Array(repeating: false, count: 7)
    var selectedSound: String = ""
    var alarmname: String = ""
    var alarmToEdit: AlarmData?
    var snoozeEnabled: Bool = true
    // MARK: - LifeCycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tbvAddAlarm.delegate = self
        tbvAddAlarm.dataSource = self
        tbvAddAlarm?.register(UINib(nibName: "AddAlarmTableViewCell", bundle: nil), forCellReuseIdentifier: "AddAlarmTableViewCell")
        setUI()
        setupTextFieldDelegate()
        // 設定DatePicker的初始時間為當前時間
        if let alarm = alarmToEdit, !alarm.isInvalidated {
            // 如果是編輯鬧鐘，則載入鬧鐘資料
            repeatDays = Array(alarm.repeatDays)
            // 如果鬧鐘有設定提示聲，則載入提示聲
            selectedSound = alarm.sound
            // 如果鬧鐘有設定名稱，則載入名稱
            alarmname = alarm.name
            // 如果鬧鐘有設定稍後提醒，則載入稍後提醒狀態
            snoozeEnabled = alarm.snoozeEnabled
            // 設定DatePicker的時間為鬧鐘設定的時間
            if let date = formatStringToDate(alarm.alarmTime) {
                DatePicker.date = date
            }
        }
    }
    // MARK: - UI Setting
    // 設定TextField的代理和監聽事件
    func setupTextFieldDelegate() {
        guard let cell = tbvAddAlarm.cellForRow(at: IndexPath(row: 0, section: 0)) as? AddAlarmTableViewCell else { return }
        cell.txfRename.delegate = self
        cell.txfRename.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        
    }
    

    func setUI() {
        DatePicker.locale = Locale(identifier: "zh_TW")
        title = alarmToEdit == nil ? "加入鬧鐘" : "編輯鬧鐘"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "儲存", style: .plain, target: self, action: #selector(doneTapped))
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "取消", style: .plain, target: self, action: #selector(cancelTapped))

        
        btnDelete.isHidden = alarmToEdit == nil
        btnDelete.setTitle("刪除鬧鐘", for: .normal)
        btnDelete.setTitleColor(.red, for: .normal)
        btnDelete.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
    }
    // MARK: - IBAcion
    // 點擊新增鬧鐘按鈕時，會跳轉到新增鬧鐘頁面
    @objc func textFieldDidChange(_ textField: UITextField) {
            alarmname = textField.text ?? "鬧鐘"
        }
    // 點擊完成按鈕時，會關閉鍵盤並儲存鬧鐘資料
    @objc func doneTapped() {
        view.endEditing(true)
        if let alarmToEdit = alarmToEdit {
            updateAlarm(alarmToEdit)
        } else {
            saveNewAlarm()
        }
    }
    // 點擊取消按鈕時，會關閉當前視圖
    @objc func cancelTapped() {
        self.dismiss(animated: true, completion: nil)
    }
    // 點擊刪除按鈕時，會刪除當前鬧鐘並關閉視圖
    @objc func deleteTapped() {
        guard let alarm = alarmToEdit else { return }
        let realm = try! Realm()
        try! realm.write {
            realm.delete(alarm)
        }
        delegate?.didDeleteAlarm()
        self.dismiss(animated: true, completion: nil)
    }
    // 點擊重複按鈕時，會跳轉到重複設定頁面
    @objc func repeatButtonTapped() {
        let repeatVC = RepeatViewController()
        repeatVC.selectedDays = repeatDays
        repeatVC.delegate = self
        navigationController?.pushViewController(repeatVC, animated: true)
    }
    // 點擊提示聲按鈕時，會跳轉到提示聲設定頁面
    @objc func soundButtonTapped() {
            let soundVC = SoundViewController()
            soundVC.delegate = self
            soundVC.currentSelectedSound = selectedSound
            navigationController?.pushViewController(soundVC, animated: true)
        }
    // 切換稍後提醒開關時，會更新`snoozeEnabled`屬性
    @objc func snoozeSwitchChanged(_ sender: UISwitch) {
        snoozeEnabled = sender.isOn
    }
    // MARK: - Function
    // 獲取系統時間，格式為"yyyyMMddHHmmss"
    func getSystemTime() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMddHHmmss"
        return formatter.string(from: Date())
    }
    // 格式化日期為"HH:mm"的字串
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    // 將時間字串轉換為Date物件
    func formatStringToDate(_ timeString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.date(from: timeString)
    }
    // 儲存新的鬧鐘到Realm資料庫
    func saveNewAlarm() {
        let realm = try! Realm()
        let newAlarm = AlarmData(
            alarmTime: formatDate(DatePicker.date),
            creatTime: getSystemTime(),
            name: alarmname,
            repeatDays: repeatDays,
            sound: selectedSound,
            snoozeEnabled: snoozeEnabled
        )
        newAlarm.isEnabled = snoozeEnabled
        try! realm.write {
            realm.add(newAlarm)
        }
        scheduleNotification(for: newAlarm)
        delegate?.didAddNewAlarm()
        self.dismiss(animated: true, completion: nil)
    }
    // 更新已存在的鬧鐘資料
    func updateAlarm(_ alarm: AlarmData) {
        let realm = try! Realm()
        try! realm.write {
            alarm.alarmTime = formatDate(DatePicker.date)
            alarm.name = alarmname.isEmpty ? "鬧鐘" : alarmname
            alarm.repeatDays.removeAll()
            alarm.repeatDays.append(objectsIn: repeatDays)
            alarm.sound = selectedSound
            alarm.isEnabled = snoozeEnabled
            alarm.snoozeEnabled = snoozeEnabled
        }
        scheduleNotification(for: alarm)
        delegate?.didUpdateAlarm()
        self.dismiss(animated: true, completion: nil)
    }
    // 排程通知
    func scheduleNotification(for alarm: AlarmData) {
            let center = UNUserNotificationCenter.current()
            let content = UNMutableNotificationContent()
            content.title = alarm.name
            content.body = "\(alarm.alarmTime)到了！"
            content.sound = UNNotificationSound(named: UNNotificationSoundName(rawValue: "\(alarm.sound).mp3"))
            let dateComponents = Calendar.current.dateComponents([.hour, .minute], from: formatStringToDate(alarm.alarmTime) ?? Date())
            if alarm.repeatDays.contains(true) {
                for (index, isSelected) in alarm.repeatDays.enumerated() where isSelected {
                    var triggerDateComponents = dateComponents
                    triggerDateComponents.weekday = index + 1
                    let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDateComponents, repeats: true)
                    let request = UNNotificationRequest(identifier: "\(alarm.creatTime)_\(index)", content: content, trigger: trigger)
                    center.add(request) { error in
                        if let error = error {
                            print("通知排程失敗: \(error)")
                        } else {
                            print("通知已排程: \(request.identifier)")
                        }
                    }
                }
            } else {
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
                let request = UNNotificationRequest(identifier: alarm.creatTime, content: content, trigger: trigger)
                center.add(request)
            }
        }
}
// MARK: - Extexsions

extension AddAlarmViewController: UITableViewDelegate, UITableViewDataSource {
    // 設定tableView有幾個section
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 4 }
    // 設定每個section裡有多少row
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AddAlarmTableViewCell", for: indexPath) as! AddAlarmTableViewCell
        cell.lbAddAlarm.isHidden = false
        cell.txfRename.isHidden = true
        cell.lbPushToRepoeat.isHidden = true
        cell.lbPushToSound.isHidden = true
        cell.swAddAlarm.isHidden = true
        cell.accessoryType = .none
        cell.txfRename?.placeholder = "鬧鐘"
        
        switch indexPath.row {
        case 0: // 重複
            cell.lbAddAlarm.text = "重複"
            cell.lbPushToRepoeat.isHidden = false
            let daysOfWeek = ["週日", "週一", "週二", "週三", "週四", "週五", "週六"]
            let selectedDays = repeatDays.enumerated().filter { $0.1 }.map { $0.0 }
            let repeatTitle: String
            if selectedDays.count == 2 && selectedDays.contains(0) && selectedDays.contains(6) {
                repeatTitle = "假日 "
            } else if selectedDays.count == 5 && selectedDays == [1,2,3,4,5] {
                repeatTitle = "平日 "
            } else if selectedDays.count == 0 {
                repeatTitle = "永不 "
            } else if selectedDays.count == 7 {
                repeatTitle = "每天"
            } else {
                let selectedNames = selectedDays.map { daysOfWeek[$0] }
                repeatTitle = "\(selectedNames.joined(separator: "、")) "
            }
            cell.lbPushToRepoeat.text = repeatTitle
            cell.accessoryType = .disclosureIndicator
        case 1: // 標籤
            cell.lbAddAlarm.text = "標籤"
            cell.txfRename.isHidden = false
            cell.txfRename.text = alarmname
            cell.txfRename.delegate = self
            cell.txfRename.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
            
        case 2: // 提示聲
            
            cell.lbAddAlarm.text = "提示聲"
            cell.lbPushToSound.isHidden = false
            let soundTitle = selectedSound.isEmpty ? "預設提示聲 " : "\(selectedSound) "
            cell.lbPushToSound.text = soundTitle
            cell.accessoryType = .disclosureIndicator
        case 3: // 稍後提醒
            cell.lbAddAlarm.text = "稍後提醒"
            cell.swAddAlarm.isHidden = false
            cell.swAddAlarm.isOn = snoozeEnabled
            cell.swAddAlarm.addTarget(self, action: #selector(snoozeSwitchChanged(_:)), for: .valueChanged)
        default: break
        }
        return cell
    }
    // 根據點擊的cell類型，執行不同的操作
    // 點擊重複、標籤或提示聲時，會跳轉到對應的設定頁面
    // 點擊稍後提醒時，會切換開關狀態
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch indexPath.row {
        case 0:
            repeatButtonTapped() // 點擊「重複」直接跳頁
        case 1:
            if let cell = tableView.cellForRow(at: indexPath) as? AddAlarmTableViewCell {
                cell.txfRename.becomeFirstResponder()
            }
        case 2:
            soundButtonTapped()
        default:
            break
        }
    }
    // 設定cell的高度為56行
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 56 }
    // 更新鬧鐘名稱
    func updateAlarmName(from textField: UITextField?) {
        alarmname = textField?.text ?? "鬧鐘"
    }
    
}
// 當使用者在鬧鐘名稱輸入框結束編輯時，會更新鬧鐘名稱
extension AddAlarmViewController {
    func textFieldDidEndEditing(_ textField: UITextField) {
        alarmname = textField.text ?? "鬧鐘"
    }
}
// 當使用者在提示聲頁面選擇了提示聲後，會回傳選擇的提示聲
extension AddAlarmViewController: SoundViewControllerDelegate {
    func didSelectSound(_ sound: String) {
        selectedSound = sound
        tbvAddAlarm.reloadData()
    }
}
// 當使用者在重複頁面選擇了重複天數後，會回傳選擇的天數
extension AddAlarmViewController: RepeatViewControllerDelegate {
    func didUpdateRepeatDays(_ days: [Bool]) {
        repeatDays = days
        tbvAddAlarm.reloadData()
    }
}
