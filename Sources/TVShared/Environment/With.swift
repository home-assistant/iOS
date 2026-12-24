/// Changes a value in place and hands it back: the function the iPhone app has in `HANetworking`, which
/// is not built for tvOS.
public func with<T>(_ item: T, update: (inout T) throws -> Void) rethrows -> T {
    var item = item
    try update(&item)
    return item
}
