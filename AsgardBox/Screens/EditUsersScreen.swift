//
//  EditUsersScreen.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 8/6/26.
//

import SwiftUI

struct EditUsersScreen: View {

    @State private var users: [User]
    private var foundUsers: [User] {
        if searchText.isEmpty {
            return users
        } else {
            return users.filter {
                u in
                return u.name.lowercased().contains(searchText.lowercased())
                    || u.surname.lowercased().contains(searchText.lowercased())
            }
        }
    }

    @State private var searchText: String = ""

    init() {
        users = []
    }

    var body: some View {
        ScrollView {
            LazyVStack {
                ForEach(foundUsers, id: \.self) { user in
                    UserEditCard($users, selectedUser: user)
                }
            }
            .searchable(text: $searchText, prompt: "Search user...")
        }
        .task {
            do {
                users = try await MyContent.load(path: Paths.Firestore.users)
                users.sort(by: { u1, u2 in
                    u1.surname < u2.surname
                })
            } catch {

            }
        }
    }
}

#Preview {
    EditUsersScreen()
}
