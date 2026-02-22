//
//  ViewController.swift
//  Mastermind
//
//  Created by 万俟修杰 on 2025/10/24.

/// the main menu of Mastermind
/// provides different models of the game
/// provides the winnerpage button

import UIKit

class ViewController: UIViewController {
    
    /// passes the data to game view controller
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        /// ensure the destination of the segue is a GameViewController
        if let gameVC = segue.destination as? GameViewController {
            switch segue.identifier {
            case "Start4":
                /// set up the game model is 4
                gameVC.config = GameViewController.GameConfig(codelength: 4)
            case "Start5":
                /// set up the game model is 5
                gameVC.config = GameViewController.GameConfig(codelength: 5)
            default:
                break
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    ///let imageView = UIImageView(image: UIImage(named: "colouredBalls/yellow"))
    

}

