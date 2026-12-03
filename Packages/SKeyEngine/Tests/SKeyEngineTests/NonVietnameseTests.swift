import Testing
@testable import SKeyEngine

/// Tests for inputs that cannot be Vietnamese: CamelCase/PascalCase, acronym identifiers,
/// invalid Vietnamese syllable combinations, emails, domains, URLs, paths, filenames,
/// code identifiers/operators, CLI flags, hex literals, and alphanumeric tokens — plus
/// regression tests ensuring legitimate Vietnamese punctuation patterns still work.
struct NonVietnameseTests {
    // MARK: - Syllable phonology

    @Test func iechClusterVariants() {
        #expect(Screen.word("PieChess") == "PieChess")
        #expect(Screen.word("piechess") == "piechess")
        #expect(Screen.word("PIECHESS") == "PIECHESS")
    }

    static let invalidSyllables: [String] = [
        // iê / yê / uyê never take ch or nh
        "pieche", "piechess", "tieche", "kienche", "bienhe", "yeche", "uyeche",
        // non-gi ê never takes c or ng
        "senge", "chenge", "tenge", "henge",
        // initials that cannot take y
        "pyspark", "pyright", "physics", "dysfunction", "bystander", "bys", "dys", "rys", "trys",
        // yê only after empty initial or qu
        "byes", "dyes", "tyes", "lyes", "hyes", "kyes", "myes",
        // gi cannot take i/y; qu cannot take u
        "giis", "giys", "quus", "quuf",
    ]

    @Test(arguments: invalidSyllables)
    func invalidVietnameseSyllablesStayAsTyped(_ word: String) {
        #expect(Screen.word(word) == word)
    }

    // MARK: - CamelCase, PascalCase, and brand names

    static let camelAndPascalCase: [String] = [
        "PieChess", "PieChart", "useState", "userId", "isEmpty", "userName",
        "AirPods", "AirDrop", "AirPlay", "AirTag",
        "OneDrive", "OneNote", "PowerPoint", "DeepSeek", "OpenAI", "ChatGPT",
        "NextJS", "NestJS", "NuxtJS", "NodeJS", "ExpressJS", "VueJS", "ReactJS",
        "MongoDB", "MySQL", "PostgreSQL", "MariaDB", "GraphQL",
        "GoogleCloud", "GoogleDocs", "GoogleDrive", "GoogleMaps", "GoogleMeet",
        "MasterCard", "PayPal", "AppStore", "PlayStore",
        "CoreData", "DataSource", "HashMap", "TreeMap", "TestCase", "UserDefaults", "BaseURL",
        "ToDo", "DeFi", "HiFi", "WiFi",
        "MacBook", "iPhone", "iPad", "iOS", "macOS", "watchOS", "tvOS", "visionOS",
        "GitHub", "GitLab", "BitBucket", "YouTube", "LinkedIn", "WhatsApp", "TikTok", "WeChat",
        "TypeScript", "JavaScript", "SwiftUI", "SKey", "eBay", "gRPC", "xCode", "vCard",
        "VietQR", "VietJet", "VietComBank", "TechComBank", "ZaloPay", "ShopeePay",
    ]

    @Test(arguments: camelAndPascalCase)
    func camelAndPascalCaseStaysUntouched(_ word: String) {
        #expect(Screen.word(word) == word)
    }

    @Test func doubledKeyEscapeStillWorksOnCamelCase() {
        #expect(Screen.word("usseState") == "useState")
        #expect(Screen.word("usserId") == "userId")
        #expect(Screen.word("issEmpty") == "isEmpty")
        #expect(Screen.word("usserName") == "userName")
    }

    // MARK: - Acronym + PascalCase identifiers

    static let acronymIdentifiers: [String] = [
        "URLSession", "AWSLambda", "OSVersion", "MAXValue", "HEXColor", "BOXModel",
        "EOFError", "URIBuilder", "REFCount", "DIRName", "VARName", "HTTPServer", "IOError",
    ]

    @Test(arguments: acronymIdentifiers)
    func acronymIdentifiersStayUntouched(_ word: String) {
        #expect(Screen.word(word) == word)
    }

    @Test func stickyShiftVietnameseStillWorks() {
        #expect(Screen.word("DDi") == "Đi")
        #expect(Screen.word("VIeejt") == "VIệt")
        #expect(Screen.word("CHaof") == "CHào")
        #expect(Screen.word("NGHieeng") == "NGHiêng")
        #expect(Screen.word("DDUWocj") == "ĐƯợc")
    }

    // MARK: - Email addresses

    static let emails: [String] = [
        "user@gmail.com",
        "info@google.com",
        "test@server.org",
        "huy.ly@company.com",
        "first.last@sub.domain.co.uk",
        "user.test@server.co.uk",
        "user+tag@gmail.com",
        "user+test@google.com",
        "test-user@server.org",
        "dev_ops@test-server.org",
        "admin123@box.io",
        "sales@cursor.com",
        "contact@example.com",
        "me@vercel.app",
        "huy@coffee.vn",
        "huy@office.com",
        "huy@chess.com",
        "huy@error.org",
        "a@b.us",
        "a@b.es",
        "a@b.ee",
        "a@b.is",
        "a@b.ar",
        "a@b.org",
        "a@b.info",
        "USER@GMAIL.COM",
        "git@github.com:SLyHuy/SKey.git",
    ]

    @Test(arguments: emails)
    func emailAddressesStayUntouched(_ email: String) {
        #expect(Screen.word(email) == email)
    }

    @Test func doubledKeyEscapeStillWorksInEmailsAndDomains() {
        #expect(Screen.word("tesst@gmail.com") == "test@gmail.com")
        #expect(Screen.word("usser@gmail.com") == "user@gmail.com")
        #expect(Screen.word("tesst.org") == "test.org")
        #expect(Screen.word("gooogle.com") == "google.com")
    }

    // MARK: - Domain names & TLDs

    static let domains: [String] = [
        "google.com", "docs.google.com", "mail.google.com",
        "www.google.com", "www.chess.com", "www.coffee.vn", "www.office.com", "www.example.com",
        "cursor.com", "vercel.com", "example.com", "aws.amazon.com",
        "rust-lang.org", "nextjs.org", "eslint.org",
        "box.com", "base.org", "core.io", "tree.io", "mongo.db",
        "next.js", "nuxt.com", "astro.build", "mysql.com", "ansible.com",
        "data.gov", "info.cern.ch", "book.com", "test.org",
        "skey.app", "vnexpress.net", "dantri.com.vn", "example.co.uk",
        "site.us", "site.es", "site.ee", "site.is", "site.ar", "site.org", "site.info",
        "site.bar", "site.box", "site.car",
        "github.com/user/repo/issues",
    ]

    @Test(arguments: domains)
    func domainsStayUntouched(_ domain: String) {
        #expect(Screen.word(domain) == domain)
    }

    // MARK: - URLs & network addresses

    static let urls: [String] = [
        "https://google.com",
        "https://docs.google.com/forms/d/e/test",
        "https://example.com/play",
        "https://github.com/user/repo/issues",
        "https://google.com/search?q=user&sort=asc#results",
        "http://localhost:3000/api/users/reset",
        "http://127.0.0.1:8080/test/error",
        "127.0.0.1:8080/test/error",
        "192.168.1.1/admin/user",
        "localhost:3000/api/users",
        "host:8080/test/reset",
        "ftp://files.box.com/pub/tar",
        "ssh://root@server.local/var/log",
        "ws://host.local:9000/stream",
        "wss://api.cursor.com/v1/events",
        "file:///Users/huyly/docs/test.md",
        "mailto:info@server.org",
        "redis://localhost:6379/0",
        "google.com?ref=test",
    ]

    @Test(arguments: urls)
    func urlsStayUntouched(_ url: String) {
        #expect(Screen.word(url) == url)
    }

    // MARK: - Filenames, paths, LaTeX, scoped packages

    static let filesAndPaths: [String] = [
        "index.html", "main.rs", "app.tsx", "style.css", "package.json",
        "README.md", "SKey.app", "SKey.xcodeproj", "file.tar.gz", "test.spec.ts",
        "user.model.ts", "base.py", "core.go", "data.csv", "photo.jpg",
        "box.svg", "config.yaml", "host.conf", "res.json", "docs.md",
        "/usr/local/bin", "/var/log/syslog", "/etc/hosts", "/tmp/test", "/opt/homebrew/core",
        "./scripts/test.sh", "../config/base", "~/Desktop/error",
        #"C:\Users\test\docs"#, #"\ref{eq1}"#, #"\bar{x}"#, #"\max"#, #"\def"#, #"\textbf"#,
        "@nestjs/core", "@types/user", "@angular/core",
    ]

    @Test(arguments: filesAndPaths)
    func filesAndPathsStayUntouched(_ token: String) {
        #expect(Screen.word(token) == token)
    }

    // MARK: - Code identifiers, operators, variables, CLI flags

    static let codeTokens: [String] = [
        // snake_case & SCREAMING_SNAKE_CASE
        "user_name", "is_empty", "max_size", "base_url", "test_case", "box_shadow",
        "var_name", "host_name", "port_num", "core_data", "aws_region", "url_path",
        "res_body", "docs_url", "tree_node", "list_item", "config_file", "info_log",
        "ref_count", "def_val", "dir_path",
        "MAX_SIZE", "BASE_URL", "USER_ID", "AWS_KEY", "URL_PATH",
        // member access
        "console.log", "console.error", "self.reset", "self.user", "Math.max", "JSON.parse",
        "app.use", "db.query", "config.port", "config.host", "user.pass", "git.merge",
        "foo.bar", "test.case", "res.status", "obj.isEmpty",
        // scope & arrow operators
        "std::sort", "std::error", "std::result", "core::ops", "Box::new", "user::reset",
        "ptr->next", "user->reset", "res->status", "self->base", "node->left",
        // shell / env variables
        "$HOME", "$USER", "$PATH", "$var", "$url", "$host", "$port", "$res",
        "$error", "$base", "$dir", "$ref", "$bar", "$box", "$test", "$info", "$aws", "$cursor",
        // CLI long flags
        "--version", "--host", "--port", "--config", "--reset", "--test", "--user",
        "--url", "--dir", "--max", "--sort", "--list", "--server", "--base", "--core",
        "--no-verify", "--force",
        // key=value
        "user=test", "foo=bar", "HOST=server", "max=10",
    ]

    @Test(arguments: codeTokens)
    func codeTokensStayUntouched(_ token: String) {
        #expect(Screen.word(token) == token)
    }

    // MARK: - Hex literals, UUIDs, hashes, alphanumeric tokens

    static let alphanumericTokens: [String] = [
        "0xaf", "0xef", "0xaa", "0xee", "0xdd", "0xbeef", "0xdead", "0xface", "0xFF",
        "base64", "es6", "sha256", "h264", "utf8", "utf8mb4", "mp3",
        "user1", "test2", "port80", "res200", "hash256", "hex16", "var1",
        "aws2", "box2", "case1", "core2", "url1", "v2beta", "k8s", "i18n", "a11y", "user1test",
        "10us", "3bar", "4core", "5af", "404error", "123user",
        "550e8400-e29b-41d4-a716-446655440000", "76e63bf", "9ac5f05", "3d49e8b",
    ]

    @Test(arguments: alphanumericTokens)
    func alphanumericTokensStayUntouched(_ token: String) {
        #expect(Screen.word(token) == token)
    }

    // MARK: - Mixed Vietnamese + non-Vietnamese sentences

    static let mixedSentences: [(typed: String, expected: String)] = [
        (
            "Xem bieeur ddoof PieChart treen AirPods raats ddepj! ",
            "Xem biểu đồ PieChart trên AirPods rất đẹp! "
        ),
        (
            "Guwir email cho user@gmail.com hoawcj info@google.com nhes! ",
            "Gửi email cho user@gmail.com hoặc info@google.com nhé! "
        ),
        (
            "Vafo trang https://docs.google.com/forms hoawcj www.example.com ddeer xem. ",
            "Vào trang https://docs.google.com/forms hoặc www.example.com để xem. "
        ),
        (
            "Trang google.com vaf cursor.com raats hay. Hoom nay trowif ddepj. ",
            "Trang google.com và cursor.com rất hay. Hôm nay trời đẹp. "
        ),
        (
            "DDawtj bieens user_name vaf isEmpty trong file main.rs nhes. ",
            "Đặt biến user_name và isEmpty trong file main.rs nhé. "
        ),
        (
            "Xem thuw mucj /var/log hoawcj ~/Desktop/test nhes. ",
            "Xem thư mục /var/log hoặc ~/Desktop/test nhé. "
        ),
        (
            "Chayj leenhj git commit --amend --no-verify vowis bieens $USER vaf max 0xaf. ",
            "Chạy lệnh git commit --amend --no-verify với biến $USER và mã 0xaf. "
        ),
        (
            "console.log(\"Xin chaof Vieejt Nam\") ",
            "console.log(\"Xin chào Việt Nam\") "
        ),
        (
            "title=\"Xin chaof\" user=test ",
            "title=\"Xin chào\" user=test "
        ),
        (
            "(user@gmail.com) laf ddiaj chir email. ",
            "(user@gmail.com) là địa chỉ email. "
        ),
    ]

    @Test(arguments: mixedSentences)
    func mixedVietnameseAndNonVietnameseSentences(_ typed: String, _ expected: String) {
        var s = Screen()
        s.type(typed)
        #expect(s.text == expected)
    }

    // MARK: - Legitimate Vietnamese punctuation must not break

    static let vietnamesePreserved: [(typed: String, expected: String)] = [
        ("cos/khoong ", "có/không "),
        ("nam/nuwx ", "nam/nữ "),
        ("anh/chij ", "anh/chị "),
        ("baatj/tawts ", "bật/tắt "),
        ("ngayf/thangs/nawm ", "ngày/tháng/năm "),
        ("Vieejt/Anh ", "Việt/Anh "),
        ("English/Vieejt ", "English/Việt "),
        ("caf-phee ", "cà-phê "),
        ("pa-tee ", "pa-tê "),
        ("Hoof-Chis-Minh ", "Hồ-Chí-Minh "),
        ("100dd ", "100đ "),
        ("500.000dd ", "500.000đ "),
        ("@Tuaans ", "@Tuấn "),
        ("@Phuwowng ", "@Phương "),
        ("@DDuwcs ", "@Đức "),
        ("#vieejt ", "#việt "),
        ("_chaof_ ", "_chào_ "),
        ("_xin chaof_ ", "_xin chào_ "),
        ("Tooi ddi hocj.Hoom nay ", "Tôi đi học.Hôm nay "),
        ("Oof...khoong phair vaayj! ", "Ồ...không phải vậy! "),
        ("Lucs 10:30 toois ", "Lúc 10:30 tối "),
        ("Keets quar: 10 ", "Kết quả: 10 "),
        ("toongr = keets quar ", "tổng = kết quả "),
    ]

    @Test(arguments: vietnamesePreserved)
    func vietnameseWithPunctuationStillWorks(_ typed: String, _ expected: String) {
        var s = Screen()
        s.type(typed)
        #expect(s.text == expected)
    }

    // MARK: - Backspace & caret-move adoption edge cases

    @Test func backspaceOutOfPascalCaseIntoVietnamese() {
        var s = Screen()
        s.type("TieChess")
        #expect(s.text == "TieChess")
        s.backspace(5)
        #expect(s.text == "Tie")
        s.type("engs ")
        #expect(s.text == "Tiếng ")
    }

    @Test func backspaceInsideEmailStaysRaw() {
        var s = Screen()
        s.type("user@gmaik")
        #expect(s.text == "user@gmaik")
        s.backspace()
        s.type("l.com ")
        #expect(s.text == "user@gmail.com ")
    }

    @Test func backspaceOutOfDomainAndRetypeTLD() {
        var s = Screen()
        s.type("google.com")
        #expect(s.text == "google.com")
        s.backspace(4)
        #expect(s.text == "google")
        s.type(".org ")
        #expect(s.text == "google.org ")
    }

    @Test func clickAtEndOfNonVietnameseTokenDoesNotApplyMarks() {
        var a = Screen(existing: "google.com")
        a.moveCaret(to: a.text.count)
        a.type("s")
        #expect(a.text == "google.coms")

        var b = Screen(existing: "huy@test")
        b.moveCaret(to: b.text.count)
        b.type("s")
        #expect(b.text == "huy@tests")

        var c = Screen(existing: "user_var")
        c.moveCaret(to: c.text.count)
        c.type("s")
        #expect(c.text == "user_vars")

        var d = Screen(existing: "google.")
        d.moveCaret(to: d.text.count)
        d.type("org")
        #expect(d.text == "google.org")
    }

    // MARK: - Punctuated fuzzing (screen sync & NFC invariants)

    @Test(arguments: 1...25)
    func punctuatedRandomTypingStaysInSync(seed: Int) {
        let alphabet = Array("aeiousfrxwdcnhAEOC@./_-:>$=\\019 ()\"!")
        var rng = FuzzTests.RNG(state: UInt64(seed) &* 0x517C_C1B7_2722_0A95)
        var s = Screen()
        for _ in 0..<80 {
            let length = Int.random(in: 1...16, using: &rng)
            for _ in 0..<length {
                if Int.random(in: 0..<8, using: &rng) == 0, s.caret > 0 {
                    s.backspace()
                } else {
                    s.type(String(alphabet.randomElement(using: &rng)!))
                }
                #expect(s.currentWord == Substring(s.engine.text), "screen \(s.text) vs engine \(s.engine.text)")
            }
            s.type(" ")
        }
        #expect(s.text.unicodeScalars.count == s.text.count, "output must be NFC")
    }
}
