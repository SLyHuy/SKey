/// Tracks the text right before the caret, so a finished word can still be edited: type
/// "tân ", Backspace, then "j" → "tận". When the caret moved somewhere unknown (click,
/// arrows), the first mark key asks `context` for the text before the caret.
///
/// Privacy by design, it keeps and reads as little as possible:
/// - at most `memoryLength` (21) characters before the current word, in memory only,
///   dropped whenever the caret moves;
/// - at most `contextLength` (14) characters read before the caret, once, not kept beyond
///   the word being edited.
/// Only a word of up to `maxWordLength` (7) letters is ever taken over: no Vietnamese word
/// is longer, so longer ones are English and have nothing to fix.
///
/// Invariant: `before` + `engine.text` is exactly what sits before the caret, as far as the
/// session knows. Anything that may break that (cursor moves) calls `cursorMoved()`.
public struct TypingSession: Sendable {
    public var engine: TelexEngine

    /// Longest Vietnamese word, in letters ("nghiêng", "nghiệp").
    public static let maxWordLength = 7
    /// Characters read before the caret: a 7-letter word plus room for brackets, quotes
    /// and spaces around it.
    public static let contextLength = 14
    /// Characters remembered for Backspace: the context plus one more word.
    public static let memoryLength = contextLength + maxWordLength

    /// Text before the current word, valid while `contextKnown`.
    private var before = ""
    private var contextKnown = false
    /// Whether `before` starts at a word boundary: true where typing began, false once the
    /// start was trimmed from memory (the first letters of a word may be missing).
    private var beforeStartKnown = false

    private struct TokenPart: Sendable {
        var shown: String
        var raw: String
    }

    /// True once the current contiguous token is unmistakably non-Vietnamese (email, domain,
    /// URL, file path, snake_case, hex literal, CLI flag, code operator, …).
    private var tokenRaw = false
    /// True when the raw trigger scrolled off `tokenParts`'s `memoryLength` cap.
    private var tokenRawTrimmed = false
    /// Segments of the current contiguous token before `engine`, bounded by `memoryLength`.
    private var tokenParts: [TokenPart] = []
    private var tokenShownCount = 0

    /// Text before the caret and whether a letter follows the caret.
    public typealias Context = (before: String, letterAfter: Bool)

    public init(toneStyle: ToneStyle = .old) {
        engine = TelexEngine(toneStyle: toneStyle)
    }

    /// Feeds a letter. If the caret context is unknown and the key can change a word,
    /// the word before the caret is taken over first (only when the caret is at its end).
    public mutating func letter(_ ch: Character, context: () -> Context?) -> Edit {
        if engine.isEmpty, !contextKnown {
            contextKnown = true
            before = ""
            beforeStartKnown = true  // typing starts a word here
            resetToken()
            if Self.isMarkKey(ch), let c = context(), !c.letterAfter {
                adopt(String(c.before.suffix(Self.contextLength)), nextChar: ch)
            }
        }
        if engine.isEmpty {
            if tokenRaw {
                remember(before + String(ch))
                appendTokenPart(shown: String(ch), raw: String(ch))
                return Edit(deleteCount: 0, insert: String(ch))
            }
            if shouldEnterRawOnLetter(ch) {
                let restore = restoreCurrentToken()
                remember(before + String(ch))
                appendTokenPart(shown: String(ch), raw: String(ch))
                return Edit(deleteCount: restore.deleteCount, insert: restore.insert + String(ch))
            }
        }
        return engine.process(ch)
    }

    /// Space, punctuation or a digit ended the word; `ch` is typed after the returned edit.
    public mutating func wordBreak(_ ch: Character) -> Edit? {
        let shown = engine.text
        let rawWord = engine.isRestorable ? engine.rawKeys : shown

        // Token boundary (whitespace, brackets, quotes, comma, semicolon; also !/? outside raw tokens).
        if isTokenBoundary(ch) {
            let edit = engine.finalize()
            let committed = edit.map { String(shown.dropLast($0.deleteCount)) + $0.insert } ?? shown
            remember(before + committed + String(ch))
            contextKnown = true
            resetToken()
            return edit
        }

        // Already inside a non-Vietnamese token: keep everything literal.
        if tokenRaw {
            let edit = engine.finalize()
            let committed = edit.map { String(shown.dropLast($0.deleteCount)) + $0.insert } ?? shown
            remember(before + committed + String(ch))
            contextKnown = true
            if !committed.isEmpty { appendTokenPart(shown: committed, raw: committed) }
            appendTokenPart(shown: String(ch), raw: String(ch))
            return edit
        }

        // Check if `ch` turns the current token into an unmistakable non-Vietnamese token.
        let trigger = wordBreakRawTrigger(ch, trailingShown: shown)
        if trigger != .none {
            engine.reset()
            let edit: Edit
            if trigger == .restoreAndRaw {
                edit = restoreCurrentToken(appending: shown, trailingRaw: rawWord)
            } else {
                remember(before + shown)
                if !shown.isEmpty { appendTokenPart(shown: shown, raw: rawWord) }
                promoteTokenPartsToRaw()
                edit = Edit(deleteCount: 0, insert: "")
            }
            remember(before + String(ch))
            appendTokenPart(shown: String(ch), raw: String(ch))
            contextKnown = true
            return edit.isEmpty ? nil : edit
        }

        let edit = engine.finalize()
        let committed = edit.map { String(shown.dropLast($0.deleteCount)) + $0.insert } ?? shown
        remember(before + committed + String(ch))
        contextKnown = true
        if !committed.isEmpty { appendTokenPart(shown: committed, raw: rawWord) }
        appendTokenPart(shown: String(ch), raw: String(ch))
        return edit
    }

    /// The app just deleted the character before the caret. Stepping back into a finished word
    /// makes it editable again.
    public mutating func backspace() {
        if !engine.isEmpty {
            engine.backspace()
            return
        }
        guard !before.isEmpty else {
            forget()
            return
        }
        before.removeLast()
        popOneCharFromToken()
        if tokenRaw {
            if tokenParts.isEmpty {
                tokenRaw = false
                tokenRawTrimmed = false
            } else if !tokenRawTrimmed {
                tokenRaw = Self.hasRawTrigger(in: tokenShown)
            }
            if before.isEmpty { forget() }
            return
        }
        let word = TelexEngine.trailingWord(of: before)
        guard !word.isEmpty else {
            if before.isEmpty { forget() }  // past everything we know
            return
        }
        let wholeWordKnown = word.count < before.count || beforeStartKnown
        if word.count <= Self.maxWordLength, wholeWordKnown {
            before.removeLast(word.count)
            popTrailingFromToken(count: word.count)
            engine.load(word)
        } else {
            // Too long to be Vietnamese, or its start was trimmed from memory: stop guessing.
            // The next mark key reads the real text around the caret instead.
            forget()
        }
    }

    /// Click, arrows, app switch, shortcut, Enter…: the text before the caret is unknown.
    public mutating func cursorMoved() {
        engine.reset()
        forget()
    }

    private mutating func forget() {
        before = ""
        contextKnown = false
        beforeStartKnown = false
        resetToken()
    }

    private mutating func remember(_ text: String) {
        before = String(text.suffix(Self.memoryLength))
        if text.count > Self.memoryLength { beforeStartKnown = false }
    }

    private mutating func adopt(_ text: String, nextChar: Character) {
        let trailingToken = Self.trailingToken(of: text)
        if Self.hasRawTrigger(in: trailingToken + String(nextChar)) {
            before = text
            beforeStartKnown = text.count < Self.contextLength
            tokenRaw = true
            let kept = String(trailingToken.suffix(Self.memoryLength))
            tokenParts = kept.map { TokenPart(shown: String($0), raw: String($0)) }
            tokenShownCount = kept.count
            tokenRawTrimmed = trailingToken.count > Self.memoryLength
            return
        }
        let word = TelexEngine.trailingWord(of: text)
        guard word.count <= Self.maxWordLength else { return }
        before = String(text.dropLast(word.count))
        // Fewer characters than asked for means the field starts there.
        beforeStartKnown = text.count < Self.contextLength
        engine.load(word)
    }

    /// Keys that can change an existing word: tones, z, circumflex/breve/horn, đ.
    static func isMarkKey(_ ch: Character) -> Bool {
        "sfrxjzaeowd".contains(Character(ch.lowercased()))
    }

    // MARK: - Non-Vietnamese token detection

    private enum RawTrigger { case none, rawOnly, restoreAndRaw }

    private var tokenShown: String { tokenParts.map(\.shown).joined() }
    private var tokenRawKeys: String { tokenParts.map(\.raw).joined() }

    private mutating func resetToken() {
        tokenRaw = false
        tokenRawTrimmed = false
        tokenParts.removeAll()
        tokenShownCount = 0
    }

    private mutating func appendTokenPart(shown: String, raw: String) {
        guard !shown.isEmpty else { return }
        if shown.count > Self.memoryLength {
            tokenParts.removeAll()
            tokenShownCount = 0
            if tokenRaw {
                let tail = String(shown.suffix(Self.memoryLength))
                tokenParts = tail.map { TokenPart(shown: String($0), raw: String($0)) }
                tokenShownCount = tail.count
                tokenRawTrimmed = true
            }
            return
        }
        if tokenRaw {
            for ch in shown {
                let s = String(ch)
                tokenParts.append(TokenPart(shown: s, raw: s))
                tokenShownCount += 1
            }
        } else {
            tokenParts.append(TokenPart(shown: shown, raw: raw))
            tokenShownCount += shown.count
        }
        while tokenShownCount > Self.memoryLength, !tokenParts.isEmpty {
            let dropped = tokenParts.removeFirst()
            tokenShownCount -= dropped.shown.count
            if tokenRaw { tokenRawTrimmed = true }
        }
    }

    private mutating func promoteTokenPartsToRaw() {
        let text = tokenShown
        tokenRaw = true
        tokenRawTrimmed = text.count > Self.memoryLength
        let kept = String(text.suffix(Self.memoryLength))
        tokenParts = kept.map { TokenPart(shown: String($0), raw: String($0)) }
        tokenShownCount = kept.count
    }

    private mutating func restoreCurrentToken(appending trailingShown: String = "", trailingRaw: String = "") -> Edit {
        let oldShown = tokenShown + trailingShown
        let newRaw = tokenRawKeys + trailingRaw
        let edit = Edit.between(oldShown, newRaw)
        if !edit.isEmpty {
            let dropFromBefore = min(before.count, tokenShownCount)
            let prefix = String(before.dropLast(dropFromBefore))
            remember(prefix + newRaw)
        } else if !trailingShown.isEmpty {
            remember(before + trailingShown)
        }
        tokenRaw = true
        tokenRawTrimmed = newRaw.count > Self.memoryLength
        let kept = String(newRaw.suffix(Self.memoryLength))
        tokenParts = kept.map { TokenPart(shown: String($0), raw: String($0)) }
        tokenShownCount = kept.count
        return edit
    }

    private mutating func popOneCharFromToken() {
        guard !tokenParts.isEmpty else { return }
        var last = tokenParts.removeLast()
        tokenShownCount -= last.shown.count
        if last.shown.count > 1 {
            last.shown.removeLast()
            last.raw = last.shown
            tokenParts.append(last)
            tokenShownCount += last.shown.count
        }
    }

    private mutating func popTrailingFromToken(count: Int) {
        var remaining = count
        while remaining > 0, !tokenParts.isEmpty {
            var last = tokenParts.removeLast()
            tokenShownCount -= last.shown.count
            if last.shown.count <= remaining {
                remaining -= last.shown.count
            } else {
                last.shown.removeLast(remaining)
                last.raw = last.shown
                tokenParts.append(last)
                tokenShownCount += last.shown.count
                remaining = 0
            }
        }
    }

    private func isTokenBoundary(_ ch: Character) -> Bool {
        if ch.isWhitespace { return true }
        if ch == ">" { return !tokenShown.hasSuffix("-") }
        if !tokenRaw, ch == "!" || ch == "?" { return true }
        return Self.alwaysBoundaries.contains(ch)
    }

    private static let alwaysBoundaries: Set<Character> = [
        "(", ")", "[", "]", "{", "}", "<", "\"", "'", "`", ",", ";",
    ]

    /// Checks whether typing ASCII letter `ch` right after `tokenShown` proves this token
    /// is a domain/extension/property (`google.com`), snake_case (`user_name`), hex (`0xaf`),
    /// or digit-prefixed code/unit (`10us`, `404error`). Leaves `100đ` (`100dd`) alone.
    private func shouldEnterRawOnLetter(_ ch: Character) -> Bool {
        let s = tokenShown
        guard !s.isEmpty else { return false }
        // Hex literal: 0x / 0X
        if s == "0", ch == "x" || ch == "X" { return true }
        let chars = Array(s)
        let n = chars.count
        let last = chars[n - 1]
        // Digit immediately followed by a letter (except "d" so "100đ" / "500.000đ" still works).
        if last.isASCII, last.isNumber, ch != "d" {
            return true
        }
        guard n >= 2 else { return false }
        let prev = chars[n - 2]
        // Domain / filename / member access: `<alnum>.<lowercase>` (never ellipsis `..`)
        if last == ".", ch.isLowercase, prev.isLetter || (prev.isASCII && prev.isNumber) {
            return true
        }
        // snake_case / SCREAMING_SNAKE_CASE: `<alnum>_<letter>`
        if last == "_", prev.isLetter || (prev.isASCII && prev.isNumber) {
            return true
        }
        return false
    }

    /// Checks whether non-letter `ch` immediately proves the current token is non-Vietnamese.
    private func wordBreakRawTrigger(_ ch: Character, trailingShown: String) -> RawTrigger {
        let combined = tokenShown + trailingShown
        switch ch {
        case "@":
            // Email / SSH / package@version (leading `@Tuấn` stays Vietnamese).
            return combined.isEmpty ? .none : .restoreAndRaw
        case "/":
            // Unix paths (`/var/log`, `./test`, `../base`, `~/Desktop`), URLs (`https://`,
            // `127.0.0.1:8080/test`, `192.168.1.1/user`), and scoped packages (`@nestjs/core`).
            if combined.isEmpty || combined == "." || combined == ".." || combined == "~" {
                return .rawOnly
            }
            if combined.contains(":") || combined.contains(".") || combined.hasPrefix("@") {
                return .restoreAndRaw
            }
            return .none
        case "\\":
            // Windows paths, escape sequences, LaTeX commands (`\ref`, `\bar`, `\max`).
            return combined.isEmpty ? .rawOnly : .restoreAndRaw
        case "$":
            // Shell/code variables (`$USER`, `$var`, `$url`, `$host`).
            return .rawOnly
        case "=":
            // Key-value / env / assignment (`user=test`, `foo=bar`, `HOST=server`).
            return combined.isEmpty ? .none : .restoreAndRaw
        case ":":
            // Scope operator (`std::sort`, `Box::new`) or `mailto:` URI scheme.
            if combined.hasSuffix(":") { return .restoreAndRaw }
            if combined.lowercased() == "mailto" { return .rawOnly }
            return .none
        case ">":
            // Arrow operator (`ptr->next`, `user->reset`).
            return combined.hasSuffix("-") ? .restoreAndRaw : .none
        case "-":
            // CLI long flags (`--version`, `--host`, `--port`, `--no-verify`).
            return combined == "-" ? .rawOnly : .none
        case ".":
            // `www.` domain prefix.
            return combined.lowercased() == "www" ? .rawOnly : .none
        default:
            // Digit attached to a letter (`base64`, `es6`, `user1`, `port80`) or `host:port`
            // (`localhost:3000`, `host:8080`). Standalone numbers (`100đ`, `500.000đ`, `10:30`)
            // are unaffected.
            if ch.isASCII, ch.isNumber {
                if let last = combined.last, last.isLetter {
                    return .restoreAndRaw
                }
                if combined.hasSuffix(":") {
                    let beforeColon = combined.dropLast()
                    if let prev = beforeColon.last, prev.isLetter {
                        return .restoreAndRaw
                    }
                }
            }
            return .none
        }
    }

    private static func trailingToken(of text: String) -> String {
        let chars = Array(text)
        var i = chars.count
        while i > 0 {
            let ch = chars[i - 1]
            if ch.isWhitespace || alwaysBoundaries.contains(ch) { break }
            if ch == ">", !(i >= 2 && chars[i - 2] == "-") { break }
            i -= 1
        }
        return String(chars[i...])
    }

    /// Stateless check on a contiguous token string (used after Backspace and in `adopt`).
    private static func hasRawTrigger(in token: String) -> Bool {
        guard !token.isEmpty else { return false }
        let lower = token.lowercased()
        if token.hasPrefix("/") || token.hasPrefix("./") || token.hasPrefix("../")
            || token.hasPrefix("~/") || token.hasPrefix("--")
            || lower.hasPrefix("www.") || lower.hasPrefix("mailto:")
            || lower.hasPrefix("0x") {
            return true
        }
        if token.contains("://") || token.contains("::") || token.contains("->")
            || token.contains("\\") || token.contains("$") {
            return true
        }
        let chars = Array(token)
        let n = chars.count
        for i in 0..<n {
            let c = chars[i]
            if c == "@", i > 0 { return true }
            if c == "=", i > 0 { return true }
            if c == "/", i > 0 {
                let prefix = chars[..<i]
                if prefix.contains(":") || prefix.contains(".") || chars[0] == "@" {
                    return true
                }
            }
            if c.isASCII, c.isNumber, i > 0 {
                if chars[i - 1].isLetter { return true }
                if chars[i - 1] == ":", i >= 2, chars[i - 2].isLetter { return true }
            }
            if c.isASCII, c.isLetter, c != "d", i > 0,
               chars[i - 1].isASCII, chars[i - 1].isNumber {
                return true
            }
            if c == ".", i > 0, i + 1 < n,
               chars[i - 1].isLetter || (chars[i - 1].isASCII && chars[i - 1].isNumber),
               chars[i + 1].isASCII, chars[i + 1].isLowercase {
                return true
            }
            if c == "_", i > 0, i + 1 < n,
               chars[i - 1].isLetter || (chars[i - 1].isASCII && chars[i - 1].isNumber),
               chars[i + 1].isASCII, chars[i + 1].isLetter {
                return true
            }
        }
        return false
    }
}
