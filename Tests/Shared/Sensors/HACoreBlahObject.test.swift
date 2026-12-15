import Foundation
@testable import Shared
import Testing

/// The raw property reads shared by the Core Audio and Core Media objects, driven by fake properties
/// that answer the way the C APIs do: a status code, plus bytes written into the caller's buffer.
struct HACoreBlahObjectTests {
    /// A scalar property answering with `value`, or failing with `status`.
    private struct ScalarProperty: HACoreBlahProperty {
        typealias ValueType = UInt32

        var value: UInt32
        var status: OSStatus = 0
        let objectIDs = Recorder()

        func addListener(objectID: UInt32, handler: @escaping () -> Void) -> OSStatus { 0 }

        func getPropertyDataSize(objectID: UInt32, dataSize: UnsafeMutablePointer<UInt32>) -> OSStatus {
            dataSize.pointee = UInt32(MemoryLayout<UInt32>.size)
            return 0
        }

        func getPropertyData(objectID: UInt32, dataSize: UInt32, output: UnsafeMutableRawPointer) -> OSStatus {
            objectIDs.ids.append(objectID)
            guard status == 0 else { return status }
            #expect(dataSize == UInt32(MemoryLayout<UInt32>.size))
            output.storeBytes(of: value, as: UInt32.self)
            return 0
        }
    }

    /// An array property answering with `values`, failing the size or the data read when asked to.
    private struct ArrayProperty: HACoreBlahProperty {
        typealias ValueType = [UInt32]

        var values: [UInt32]
        var sizeStatus: OSStatus = 0
        var dataStatus: OSStatus = 0

        func addListener(objectID: UInt32, handler: @escaping () -> Void) -> OSStatus { 0 }

        func getPropertyDataSize(objectID: UInt32, dataSize: UnsafeMutablePointer<UInt32>) -> OSStatus {
            dataSize.pointee = UInt32(values.count * MemoryLayout<UInt32>.size)
            return sizeStatus
        }

        func getPropertyData(objectID: UInt32, dataSize: UInt32, output: UnsafeMutableRawPointer) -> OSStatus {
            guard dataStatus == 0 else { return dataStatus }
            let buffer = output.bindMemory(to: UInt32.self, capacity: values.count)
            for (index, value) in values.enumerated() {
                buffer[index] = value
            }
            return 0
        }
    }

    private final class Recorder {
        var ids: [UInt32] = []
    }

    @Test func scalarReadReturnsTheWrittenValueForItsObject() {
        let object = HACoreBlahObject(id: 7)
        let property = ScalarProperty(value: 1234)

        let value: UInt32? = object.value(for: property)

        #expect(value == 1234)
        #expect(object.id == 7)
        #expect(property.objectIDs.ids == [7])
    }

    @Test func scalarReadFailingReturnsNil() {
        let object = HACoreBlahObject(id: 7)
        let value: UInt32? = object.value(for: ScalarProperty(value: 1234, status: -50))
        #expect(value == nil)
    }

    @Test func arrayReadReturnsEveryElement() {
        let object = HACoreBlahObject(id: 1)
        let values: [UInt32]? = object.value(for: ArrayProperty(values: [3, 1, 4, 1, 5]))
        #expect(values == [3, 1, 4, 1, 5])
    }

    @Test func arrayReadWithNoElementsReturnsNil() {
        let object = HACoreBlahObject(id: 1)
        let values: [UInt32]? = object.value(for: ArrayProperty(values: []))
        #expect(values == nil)
    }

    @Test func arrayReadFailingTheSizeReturnsNil() {
        let object = HACoreBlahObject(id: 1)
        let values: [UInt32]? = object.value(for: ArrayProperty(values: [9], sizeStatus: -1))
        #expect(values == nil)
    }

    @Test func arrayReadFailingTheDataReturnsNil() {
        let object = HACoreBlahObject(id: 1)
        let values: [UInt32]? = object.value(for: ArrayProperty(values: [9], dataStatus: -1))
        #expect(values == nil)
    }
}
