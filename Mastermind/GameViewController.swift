//
//  GameViewController.swift
//  Mastermind
//
//  Created by 万俟修杰 on 2025/10/26.
//

import UIKit

struct GameResult: Codable {
    let model: Int
    let attempts: Int
    let duration: Int
    let date: Date
}

/// the main game controller of Mastermind

class GameViewController: UIViewController,UITableViewDataSource,UITableViewDelegate {
    
    private var pendingResult: GameResult?
    /// the user's current guess
    var currentGuess: [PegColour] = []
    /// default the game model is 4
    var config = GameConfig(codelength: 4)
    /// list all the guesses that user has made so far
    private var guesses: [Guess] = []
    /// the hidden code that user need to guess
    private var code: [PegColour] = []
    /// show the current guesses
    @IBOutlet weak var previewStack: UIStackView!
    /// handles colour button taps and appends a selected colour to the current guess
    @IBAction func colourButton(_ sender: UIButton) {
        if currentGuess.count >= config.codelength{
            return
        }
        switch sender.tag{
            case 0: currentGuess.append(.blue)
            case 1: currentGuess.append(.green)
            case 2: currentGuess.append(.grey)
            case 3: currentGuess.append(.orange)
            case 4: currentGuess.append(.red)
            case 5: currentGuess.append(.yellow)
            default: break
        }
        updatePreview()
    }
    /// the main table showing all previous guesses with feedbac
    @IBOutlet weak var tableView: UITableView!
    enum PegColour: Int, CaseIterable{
        case blue, green, grey, orange, red, yellow
    }
    /// single guess and feedback
    struct Guess{
        let pegs:[PegColour]
        let feedback: (black: Int, white: Int)
    }
    /// game setting
    struct GameConfig{
        let codelength: Int
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        modelUI()
        startNewGame()
        updatePreview()
        // Do any additional setup after loading the view.
    }
    /// number of rows in history table
    func tableView(_ tableView: UITableView,numberOfRowsInSection section: Int)-> Int{
        return guesses.count
    }
    /// display each guess and feedback in table
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: "GuessCell", for: indexPath) as! GuessCell
        let guessForRow = guesses[indexPath.row]
        cell.configure(pegs:guessForRow.pegs, feedback: guessForRow.feedback, codeLength: config.codelength)
        return cell
    }
    /// generate random code for new game
    private func generateCode() -> [PegColour] {
        return (0..<config.codelength).map { _ in PegColour.allCases.randomElement()! }
    }

    /// the function of start a new game and stop timing
    func startNewGame(){
        code = generateCode()
        currentGuess.removeAll()
        guesses.removeAll()
        tableView.reloadData()
        updatePreview()
        startTimer()
        print("Secret code:", code)
    }
    /// confirm current guess and check result
    @IBAction func confirm(_ sender: UIButton) {
        guard currentGuess.count == config.codelength
        else {
            return
        }
        let fb = evaluate(currentGuess, against: code)
        let g = Guess(pegs: currentGuess, feedback: fb)
        guesses.append(g)
        let newIndexPath = IndexPath(row: guesses.count - 1, section: 0)
            tableView.insertRows(at: [newIndexPath], with: .automatic)
        tableView.scrollToRow(at: newIndexPath, at: .bottom, animated: true)
        
        if fb.black == config.codelength{
            stopTimer()
            let result = GameResult(
                model: config.codelength,
                    attempts: guesses.count,
                    duration: timerCount,
                    date: Date()
                )
                HistoryStore.append(result)
            let ac = UIAlertController(title: "You Win!!!", message: "Play again or view the Winners Table", preferredStyle: .alert)
            ac.addAction(UIAlertAction(title: "Play Again", style: .default) { _ in
                self.startNewGame()
            })
            ac.addAction(UIAlertAction(title: "Winners Table", style: .default) { _ in
                self.performSegue(withIdentifier: "ShowWinner", sender: self)
            })
            present(ac, animated: true)
            return
        }
        if guesses.count >= 10 {
            stopTimer()

            let ac = UIAlertController(
                title: " Game Over",
                message: "You've used all 10 guesses.\nThe correct code was hidden!",
                preferredStyle: .alert
            )
            ac.addAction(UIAlertAction(title: "Try Again", style: .default) { _ in
                self.startNewGame()
            })
            present(ac, animated: true)
            return
        }
        currentGuess.removeAll()
        updatePreview()
    }
    
    /// remove last colour from guess
    @IBAction func clear(_ sender: UIButton) {
        if !currentGuess.isEmpty {
                _ = currentGuess.popLast()
            updatePreview()
            }
    }
    /// evaluate guess feedback
    func evaluate(_ guess: [PegColour], against code: [PegColour]) -> (black: Int, white: Int){
        var blackPins = 0
        var whitePins = 0
        var unmatchedCodeColours: [PegColour] = []
        var unmatchedGuessColours: [PegColour] = []
        var sum: [PegColour: Int] = [:]
        for i in 0..<config.codelength{
            if code[i] == guess[i]{
                blackPins += 1
            }
            else{
                unmatchedCodeColours.append(code[i])
                unmatchedGuessColours.append(guess[i])
            }
        }
        for i in unmatchedCodeColours{
            sum[i] = (sum[i] ?? 0) + 1
        }
        for i in unmatchedGuessColours{
            if let y = sum[i], y>0{
                whitePins += 1
                sum[i] = y - 1
            }
        }
        return (blackPins, whitePins)
    }
    /// return image name for each colour
    private func imageName(for colour: PegColour) -> String {
        switch colour {
        case .blue: return "blue"
        case .grey: return "grey"
        case .green: return "green"
        case .orange: return "orange"
        case .red: return "red"
        case .yellow: return "yellow"
        }
    }
    /// update preview area for current guess
    private func updatePreview() {
        let need = config.codelength
        let cur = previewStack.arrangedSubviews.count

        if cur < need {
            for _ in cur..<need {
                let colourImageView = UIImageView()
                colourImageView.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    colourImageView.widthAnchor.constraint(equalToConstant: 40),
                    colourImageView.heightAnchor.constraint(equalToConstant: 40)
                ])
                colourImageView.contentMode = .scaleAspectFit
                previewStack.addArrangedSubview(colourImageView)
            }
        } else if cur > need {
            for _ in need..<cur {
                let lastView = previewStack.arrangedSubviews.last!
                previewStack.removeArrangedSubview(lastView)
                lastView.removeFromSuperview()
            }
        }
        
        for (i, view) in previewStack.arrangedSubviews.enumerated() {
            guard let pegImageView = view as? UIImageView else { continue }
            if i < currentGuess.count {
                pegImageView.image = UIImage(named: imageName(for: currentGuess[i]))
            } else {
                pegImageView.image = nil
            }
        }
    }
    
    @IBOutlet weak var model: UILabel!
    
    /// update model label
    private func modelUI(){
        model.text = "Model: \(config.codelength) "
    }
    
    @IBOutlet weak var timeLabel: UILabel!
    
    /// prepare segue to Winner page
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "ShowWinner",
           let dest = segue.destination as? WinnerViewController {
            dest.latestResult = pendingResult
        }
    }
    private var timer : Timer?
    private var timerCount = 0
    /// format time to minutes : seconds
    private func formatTime(_ secs: Int) -> String {
        let m = secs / 60, s = secs % 60
        return String(format: "%02d:%02d", m, s)
    }
    /// update time label text
    private func updateTimeLabel() {
        timeLabel.text = formatTime(timerCount)
    }
    /// reset timer UI
    private func resetTimerUI() {
        timerCount = 0
        updateTimeLabel()
    }
    /// start game timer
    private func startTimer() {
        stopTimer()
        resetTimerUI()
        timer = Timer.scheduledTimer(timeInterval: 1.0,
                                     target: self,
                                     selector: #selector(timerFired),
                                     userInfo: nil,
                                     repeats: true)
    }
    /// stop game timer
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    /// timer add every second
    @objc private func timerFired() {
        timerCount += 1
        updateTimeLabel()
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
