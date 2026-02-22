//
//  WinnerViewController.swift
//  Mastermind
//
//  Created by 万俟修杰 on 2025/10/28.
//

///  Displays  the history list of past wins.

import UIKit


class WinnerViewController: UIViewController, UITableViewDataSource {
    /// number of history rows
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rows.count
    }
    /// show the model label, attempts label and time label
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HistoryCell", for: indexPath)
                let r = rows[indexPath.row]
                let m = r.duration / 60, s = r.duration % 60
                cell.textLabel?.text = "Model \(r.model)  •  \(r.attempts) tries  •  \(String(format: "%02d:%02d", m, s))"
                cell.detailTextLabel?.text = DateFormatter.localizedString(from: r.date, dateStyle: .medium, timeStyle: .short)
                cell.selectionStyle = .none
                return cell
    }
    
    /// show the model 4/5
    
    @IBOutlet weak var modelLabel: UILabel!
    
    /// show the attempt times
    
    @IBOutlet weak var attemptsLabel: UILabel!
    
    /// show the used time
    
    @IBOutlet weak var timeLabel: UILabel!
    
    /// show the game history(win)
    
    @IBOutlet weak var tableView: UITableView!
    
    /// clearHistory button function: clear all the history
    
    // Mark : Action
    @IBAction func clearHistory(_ sender: UIButton) {
        let ac = UIAlertController(title: "Clear History",
                                       message: "Are you sure you want to delete all records?",
                                       preferredStyle: .alert)
            ac.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            ac.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
                HistoryStore.clear()
                self.rows.removeAll()
                self.tableView.reloadData()
                self.modelLabel.text = "Model: —"
                self.attemptsLabel.text = "Attempts: —"
                self.timeLabel.text = "Time: —"
            })
            present(ac, animated: true)
    }
    
    var latestResult: GameResult?
    private var rows: [GameResult] = []
    
    /// Initialization interface when the code first loading
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self

        if let r = latestResult {

                    modelLabel.text = "Model: \(r.model)"
                    attemptsLabel.text = "Attempts: \(r.attempts)"
                    let m = r.duration / 60, s = r.duration % 60
                    timeLabel.text = String(format: "Time: %02d:%02d", m, s)

                    rows = [r]
                } else {
                    modelLabel.text = "Model: —"
                    attemptsLabel.text = "Attempts: —"
                    timeLabel.text = "Time: —"
                    rows = []
                }
                tableView.reloadData()

        // Do any additional setup after loading the view.
    }
    /// Reload every time the interface switches
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        rows = HistoryStore.load()
        tableView.reloadData()

        if let r = latestResult ?? rows.first {
            modelLabel.text = "Model: \(r.model)"
            attemptsLabel.text = "Attempts: \(r.attempts)"
            let m = r.duration / 60, s = r.duration % 60
            timeLabel.text = String(format: "Time: %02d:%02d", m, s)
        } else {
            modelLabel.text = "Model: —"
            attemptsLabel.text = "Attempts: —"
            timeLabel.text = "Time: —"
        }
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
