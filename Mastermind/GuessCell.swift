//
//  GuessCell.swift
//  Mastermind
//
//  Created by 万俟修杰 on 2025/10/26.
//

import UIKit

class GuessCell: UITableViewCell {
    
    @IBOutlet weak var MainStack: UIStackView!
    
    @IBOutlet weak var GuessStack: UIStackView!
    
    @IBOutlet weak var feedbackStack: UIStackView!
    
    /// update cell UI with current guess and feedback
    func configure(pegs: [GameViewController.PegColour],
                       feedback: (black: Int, white: Int),
                       codeLength: Int) {
        /// ensure guess views match required code length
            syncPegViews(to: codeLength)
        /// update guess colour images
            for (i, v) in GuessStack.arrangedSubviews.enumerated() {
                guard let iv = v as? UIImageView else { continue }
                if i < pegs.count {
                    iv.image = UIImage(named: imageName(for: pegs[i]))
                } else {
                    iv.image = UIImage(named: "grey")
                }
                iv.contentMode = .scaleAspectFit
            }
        syncFeedbackViews(black: feedback.black, white: feedback.white)
        }

    /// ensure GuessStack has the correct number of peg views
    private func syncPegViews(to count: Int) {
        let cur = GuessStack.arrangedSubviews.count
        if cur < count {
            for _ in cur..<count {
                let iv = UIImageView()
                    iv.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        iv.widthAnchor.constraint(equalToConstant: 24),
                        iv.heightAnchor.constraint(equalToConstant: 24)
                    ])
                    iv.image = UIImage(named: "grey")
                    iv.contentMode = .scaleAspectFit
                    GuessStack.addArrangedSubview(iv)
                }
            } else if cur > count {
                for _ in count..<cur {
                    let v = GuessStack.arrangedSubviews.last!
                    GuessStack.removeArrangedSubview(v)
                    v.removeFromSuperview()
                }
            }
        }
        /// return image name for a peg colour
        private func imageName(for colour: GameViewController.PegColour) -> String {
            switch colour {
            case .red:    return "red"
            case .blue:   return "blue"
            case .green:  return "green"
            case .yellow: return "yellow"
            case .orange: return "orange"
            case .grey:   return "grey"
            }
        }
    /// ensure feedback stack matches guess length
    private func syncFeedbackViews(black: Int, white: Int) {
        let totalSlots = GuessStack.arrangedSubviews.count
        let cur = feedbackStack.arrangedSubviews.count
        if cur < totalSlots {
            for _ in cur..<totalSlots {
                let iv = UIImageView()
                iv.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    iv.widthAnchor.constraint(equalToConstant: 20),
                    iv.heightAnchor.constraint(equalToConstant: 20)
                ])
                iv.contentMode = .scaleAspectFit
                feedbackStack.addArrangedSubview(iv)
            }
        } else if cur > totalSlots {
            for _ in totalSlots..<cur {
                let v = feedbackStack.arrangedSubviews.last!
                feedbackStack.removeArrangedSubview(v)
                v.removeFromSuperview()
            }
        }
        let blacks = max(0, min(black, totalSlots))
        let whites = max(0, min(white, totalSlots - blacks))
        for (i, v) in feedbackStack.arrangedSubviews.enumerated() {
            guard let iv = v as? UIImageView else { continue }
            if i < blacks {
                iv.image = UIImage(named: "black blob")
            } else if i < blacks + whites {
                iv.image = UIImage(named: "white blob")
            } else {
                iv.image = nil
            }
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
