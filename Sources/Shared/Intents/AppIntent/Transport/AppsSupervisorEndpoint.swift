import Foundation

/// The parts of the Supervisor's API the Apps pages call through `supervisor/api`, as the frontend
/// does (`src/data/hassio/addon.ts`, `src/data/hassio/docker.ts`, `src/data/supervisor/supervisor.ts`,
/// `src/data/supervisor/store.ts`), each with the methods and the fields it is called with. `{slug}`
/// stands for an app's or a repository's slug, `{host}` for a container registry's address.
///
/// These are the only endpoints ``AppsAppIntent`` sends anything to. Nothing of the host, the
/// network, the backups or the Supervisor itself is among them.
public enum AppsSupervisorEndpoint: String, CaseIterable, Sendable {
    /// The installed apps.
    case apps = "/addons"
    /// The Supervisor's jobs: the installs and uninstalls that run now.
    case jobs = "/jobs/info"
    /// Looks for new versions of the apps.
    case reloadStore = "/store/reload"
    /// The apps there are to install, and the repositories they come from.
    case store = "/store"
    /// The repositories the store reads: the list, or one more.
    case repositories = "/store/repositories"
    /// A repository, to remove it.
    case repository = "/store/repositories/{slug}"
    /// The logins for container registries: the list, or one more, which carries a password.
    case registries = "/docker/registries"
    /// A registry's login, to remove it.
    case registry = "/docker/registries/{host}"
    case install = "/addons/{slug}/install"
    case info = "/addons/{slug}/info"
    case stats = "/addons/{slug}/stats"
    /// Whether an app's saved options are valid, asked before it is started.
    case validateOptions = "/addons/{slug}/options/validate"
    case start = "/addons/{slug}/start"
    case stop = "/addons/{slug}/stop"
    case restart = "/addons/{slug}/restart"
    case rebuild = "/addons/{slug}/rebuild"
    case uninstall = "/addons/{slug}/uninstall"
    /// One of an app's settings (``Setting``), or a part of its configuration (``Configuration``).
    case options = "/addons/{slug}/options"
    /// An app's protection mode.
    case security = "/addons/{slug}/security"
    /// The audio devices there are, for an app's configuration to choose from.
    case audioHardware = "/hardware/audio"

    /// How an endpoint is called.
    public enum Method: String, CaseIterable, Sendable {
        case get
        case post
        case delete
    }

    /// The fields of a `supervisor/api` message.
    public enum Field: String, CaseIterable, Sendable {
        case endpoint
        case method
        case data
        case timeout
    }

    /// The settings of an app its page's switches change, one at a time.
    public enum Setting: String, CaseIterable, Sendable {
        case boot
        case watchdog
        case autoUpdate = "auto_update"
        case ingressPanel = "ingress_panel"
    }

    /// The parts of an app's configuration its configuration page saves, each on its own: the app's
    /// own options, its ports, or its two audio devices together.
    public enum Configuration: String, CaseIterable, Sendable {
        case options
        case network
        case audioInput = "audio_input"
        case audioOutput = "audio_output"
    }

    /// The highest port there is.
    public static let maximumPort = 65535

    /// When an app starts: what ``Setting/boot`` is set to.
    public enum Boot: String, CaseIterable, Sendable {
        case auto
        case manual
    }

    /// What an uninstall is sent with: whether the app's configuration folder goes too.
    public static let removeConfigurationField = "remove_config"
    /// What an app's protection mode is set with.
    public static let protectedField = "protected"

    /// What a repository is added with: its address.
    public static let repositoryField = "repository"

    /// The fields of a registry's login, both of them needed.
    public enum Login: String, CaseIterable, Sendable {
        case username
        case password
    }

    /// What stands in an endpoint's path for the one thing the call is about.
    private enum Placeholder: String {
        case slug = "{slug}"
        case host = "{host}"

        func isFilled(by text: String) -> Bool {
            switch self {
            case .slug: AppsSupervisorEndpoint.isSlug(text)
            case .host: AppsSupervisorEndpoint.isRegistryHost(text)
            }
        }
    }

    /// The methods the endpoint is called with.
    public var methods: Set<Method> {
        switch self {
        case .apps, .jobs, .store, .info, .stats, .audioHardware:
            [.get]
        case .repositories, .registries:
            [.get, .post]
        case .repository, .registry:
            [.delete]
        case .reloadStore, .install, .validateOptions, .start, .stop, .restart, .rebuild, .uninstall, .options,
             .security:
            [.post]
        }
    }

    /// Whether the call may take as long as the Supervisor needs (`timeout: null`): the app then
    /// waits longer for its answer too.
    public var waitsWithoutLimit: Bool {
        switch self {
        case .reloadStore, .store, .repositories, .repository, .install, .start, .stop, .restart, .rebuild,
             .uninstall:
            true
        case .apps, .jobs, .registries, .registry, .info, .stats, .validateOptions, .options, .security,
             .audioHardware:
            false
        }
    }

    /// Whether a text is an app's slug: letters, digits, `_`, `-` and `.`, as the Supervisor
    /// writes them, starting with a letter, a digit or `_` and never stepping out of its place in
    /// a path (`..`).
    public static func isSlug(_ text: String) -> Bool {
        guard let first = text.unicodeScalars.first, text.count <= 128, !text.contains("..") else {
            return false
        }
        let inner = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-.")
        let leading = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_")
        return leading.contains(first) && text.unicodeScalars.allSatisfy(inner.contains)
    }

    /// Whether a text is a container registry's address: a host's name, with a port or without.
    /// Never a URL, a path, or anything else that would lead elsewhere from its place in a path.
    public static func isRegistryHost(_ text: String) -> Bool {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false).map(String.init)
        guard let host = parts.first, isSlug(host), parts.count <= 2 else {
            return false
        }
        guard parts.count == 2 else {
            return true
        }
        let digits = CharacterSet(charactersIn: "0123456789")
        guard parts[1].unicodeScalars.allSatisfy(digits.contains), let port = Int(parts[1]) else {
            return false
        }
        return (1 ... maximumPort).contains(port)
    }

    /// The endpoint a path of the Supervisor's API is, with what it names: the app's or the
    /// repository's slug, or the registry's host. `nil` for any other path, a name that is not one,
    /// or a path with a query.
    public static func endpoint(path: String) -> (endpoint: AppsSupervisorEndpoint, name: String?)? {
        let parts = path.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        for endpoint in allCases {
            let pattern = endpoint.rawValue.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
            guard pattern.count == parts.count else {
                continue
            }
            var name: String?
            let isEndpoint = zip(pattern, parts).allSatisfy { expected, part in
                guard let placeholder = Placeholder(rawValue: expected) else {
                    return expected == part
                }
                name = part
                return placeholder.isFilled(by: part)
            }
            if isEndpoint {
                return (endpoint, name)
            }
        }
        return nil
    }

    /// Whether the endpoint is sent this `data` with this method: nothing for a reading, a removal or
    /// an action, the address for one more repository, the login for one more registry, the options to
    /// validate (or nothing, for the saved ones), whether the configuration goes for an uninstall,
    /// one setting or one part of the configuration for the options, the mode for protection.
    public func allows(data: Any?, method: Method) -> Bool {
        guard methods.contains(method) else {
            return false
        }
        switch self {
        case .apps, .jobs, .reloadStore, .store, .install, .info, .stats, .start, .stop, .restart, .rebuild,
             .audioHardware, .repository, .registry:
            return data == nil
        case .repositories:
            return method == .post ? Self.isRepository(data) : data == nil
        case .registries:
            return method == .post ? Self.isRegistryLogin(data) : data == nil
        case .validateOptions:
            return data == nil || data is [String: Any]
        case .uninstall:
            return Self.isOneFlag(data, named: Self.removeConfigurationField)
        case .security:
            return Self.isOneFlag(data, named: Self.protectedField)
        case .options:
            guard let fields = data as? [String: Any] else {
                return false
            }
            if Self.isConfiguration(fields) {
                return true
            }
            guard fields.count == 1, let (name, value) = fields.first, let setting = Setting(rawValue: name) else {
                return false
            }
            switch setting {
            case .boot:
                return (value as? String).flatMap(Boot.init(rawValue:)) != nil
            case .watchdog, .autoUpdate, .ingressPanel:
                return Self.isFlag(value)
            }
        }
    }

    /// Whether the fields of a `supervisor/api` message are a call the Apps pages make: one of
    /// these endpoints, with a method of its own, its data, and a `timeout` only as `null` where the call
    /// may take long.
    public static func allows(fields: [String: Any]) -> Bool {
        let names = Set(Field.allCases.map(\.rawValue))
        guard Set(fields.keys).isSubset(of: names),
              let path = fields[Field.endpoint.rawValue] as? String,
              let (endpoint, _) = endpoint(path: path),
              let method = (fields[Field.method.rawValue] as? String).flatMap(Method.init(rawValue:)),
              endpoint.allows(data: fields[Field.data.rawValue], method: method) else {
            return false
        }
        guard let timeout = fields[Field.timeout.rawValue] else {
            return true
        }
        return timeout is NSNull && endpoint.waitsWithoutLimit
    }

    /// Whether the fields are one part of an app's configuration, as its page saves it: its options
    /// (an object, or `null` for the defaults), its ports (each a port or `null`, or `null` for the
    /// defaults), or its two audio devices (each a name or `null`).
    static func isConfiguration(_ fields: [String: Any]) -> Bool {
        let names = Set(fields.keys)
        if names == [Configuration.options.rawValue] {
            let options = fields[Configuration.options.rawValue]
            return options is NSNull || options is [String: Any]
        }
        if names == [Configuration.network.rawValue] {
            let network = fields[Configuration.network.rawValue]
            guard let ports = network as? [String: Any] else {
                return network is NSNull
            }
            return ports.values.allSatisfy { $0 is NSNull || isPort($0) }
        }
        if names == [Configuration.audioInput.rawValue, Configuration.audioOutput.rawValue] {
            return fields.values.allSatisfy { $0 is NSNull || $0 is String }
        }
        return false
    }

    /// The one field a repository is added with: an address, which the Supervisor checks.
    private static func isRepository(_ data: Any?) -> Bool {
        guard let fields = data as? [String: Any], fields.count == 1,
              let address = fields[repositoryField] as? String else {
            return false
        }
        return !address.isEmpty
    }

    /// One registry's login: a user and a password under the registry's host, and nothing else.
    private static func isRegistryLogin(_ data: Any?) -> Bool {
        guard let registries = data as? [String: Any], registries.count == 1, let (host, value) = registries.first,
              isRegistryHost(host), let login = value as? [String: Any],
              Set(login.keys) == Set(Login.allCases.map(\.rawValue)) else {
            return false
        }
        return login.values.allSatisfy { ($0 as? String)?.isEmpty == false }
    }

    private static func isPort(_ value: Any) -> Bool {
        guard let number = value as? NSNumber, !isFlag(number), let port = value as? Int,
              number.doubleValue == Double(port) else {
            return false
        }
        return (0 ... maximumPort).contains(port)
    }

    private static func isFlag(_ value: Any) -> Bool {
        // A JSON `true` or `false`, and not a number that reads as one.
        (value as? NSNumber).map { CFGetTypeID($0) == CFBooleanGetTypeID() } ?? false
    }

    private static func isOneFlag(_ data: Any?, named name: String) -> Bool {
        guard let fields = data as? [String: Any], fields.count == 1, let value = fields[name] else {
            return false
        }
        return isFlag(value)
    }
}
