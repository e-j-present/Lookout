//
//  ViewModel+Account.swift
//  Lookout
//

import Foundation

extension ViewModel {
    // create an account, first checks user information (ie email not empty, password is good) and displays a UI element if there is an error
    func createAccount(firstName: String, email: String, password: String, passwordStrength: PasswordStrength, UIElement: (AccountErrors) -> Void){
        var isError = false
        if firstName.isEmpty{
            isError = true
            UIElement(.emptyAccountInfo(.name))
        }
        else if email.isEmpty{
            isError = true
            UIElement(.emptyAccountInfo(.email))
        }
        else if password.isEmpty{
            isError = true
            UIElement(.emptyAccountInfo(.password))
        }
        else {
            UIElement(.emptyAccountInfo(.reset))
        }
        
        if passwordStrength == .weak && !password.isEmpty{
            isError = true
            UIElement(.passwordInfo(.weak))
        }
        else{
            UIElement(.passwordInfo(.reset))
        }
        
        guard !isError else {return}
        let user = User(name: firstName, email: email, password: password)
        users.append(user)
        loggedInUser = user
        
    }
    // login method, returns true on success, false otherwise
    func login(email: String, password: String) -> Bool{
        for user in users{
            if user.email == email && user.password == password{
                loggedInUser = user
                return true
            }
        }
        return false
    }
}
