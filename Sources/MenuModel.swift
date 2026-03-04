import Foundation

enum MenuAction {
    case exec(String)
    case submenu(Int)  // page index
    case hide
    case quit
}

struct MenuItem {
    let key: String
    let desc: String
    let action: MenuAction
}

struct MenuPage {
    let title: String?
    let items: [MenuItem]
    let parentIndex: Int?  // nil for root
}

struct MenuModel {
    private(set) var pages: [MenuPage] = []
    private(set) var currentPageIndex: Int = 0

    var currentPage: MenuPage { pages[currentPageIndex] }

    init(entries: [EntryConfig]) {
        flatten(entries: entries, title: nil, parentIndex: nil)
    }

    @discardableResult
    private mutating func flatten(entries: [EntryConfig], title: String?, parentIndex: Int?) -> Int {
        let pageIndex = pages.count
        // Reserve slot
        pages.append(MenuPage(title: title, items: [], parentIndex: parentIndex))

        var items: [MenuItem] = []
        for entry in entries {
            if let sub = entry.submenu {
                let subIndex = flatten(entries: sub, title: entry.desc, parentIndex: pageIndex)
                items.append(MenuItem(key: entry.key, desc: entry.desc, action: .submenu(subIndex)))
            } else if let cmd = entry.cmd {
                items.append(MenuItem(key: entry.key, desc: entry.desc, action: .exec(cmd)))
            }
        }

        // Add Escape/quit to root, back to submenus
        if parentIndex == nil {
            items.append(MenuItem(key: "Esc", desc: "Close", action: .hide))
        }

        pages[pageIndex] = MenuPage(title: title, items: items, parentIndex: parentIndex)
        return pageIndex
    }

    mutating func handleKey(_ char: String) -> MenuAction? {
        for item in currentPage.items {
            if item.key == char {
                if case .submenu(let idx) = item.action {
                    currentPageIndex = idx
                }
                return item.action
            }
        }
        return nil
    }

    mutating func resetToRoot() {
        currentPageIndex = 0
    }

    mutating func goBack() -> Bool {
        if let parent = currentPage.parentIndex {
            currentPageIndex = parent
            return true
        }
        return false
    }
}
