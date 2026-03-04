import Foundation
import Yams

struct EntryConfig: Codable {
    let key: String
    let desc: String
    let cmd: String?
    let submenu: [EntryConfig]?
}

struct HotkeyConfig: Codable {
    let key: String
    let modifiers: [String]
}

struct StyleConfig: Codable {
    let background: String?
    let border: String?
    let text: String?
    let font_size: Double?
    let font_family: String?
    let opacity: Double?
}

struct Config: Codable {
    let menu: [EntryConfig]
    let hotkey: HotkeyConfig?
    let style: StyleConfig?
}

func loadConfig() -> Config {
    let path: String
    if CommandLine.arguments.count > 1 {
        let arg = CommandLine.arguments[1]
        path = (arg as NSString).standardizingPath
        if !arg.hasPrefix("/") && !arg.hasPrefix("~") {
            let cwd = FileManager.default.currentDirectoryPath
            let resolved = (cwd as NSString).appendingPathComponent(arg)
            if FileManager.default.fileExists(atPath: resolved) {
                return parseConfig(at: resolved)
            }
        }
    } else {
        path = ("~/.config/mac-which-key/config.yaml" as NSString).expandingTildeInPath
    }
    return parseConfig(at: path)
}

private func parseConfig(at path: String) -> Config {
    guard let data = FileManager.default.contents(atPath: path),
          let yaml = String(data: data, encoding: .utf8) else {
        fputs("Error: Cannot read config at \(path)\n", stderr)
        exit(1)
    }
    do {
        let decoder = YAMLDecoder()
        return try decoder.decode(Config.self, from: yaml)
    } catch {
        fputs("Error: Failed to parse config: \(error)\n", stderr)
        exit(1)
    }
}
