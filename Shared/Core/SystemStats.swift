import Foundation
import IOKit.ps
import Observation

@MainActor @Observable public final class SystemStats {
  public var cpu = 0
    public var  memory = 0
    public var diskFreeGB = 0
  public var battery: Int?
  private var last: (busy: Double, total: Double)?

  public init() {
    Task { [weak self] in
      while let self { self.refresh(); try? await Task.sleep(for: .seconds(3)) }
    }
  }

  private func refresh() {
    let host = mach_host_self()
    var load = host_cpu_load_info()
    var n = mach_msg_type_number_t(MemoryLayout.size(ofValue: load) / MemoryLayout<integer_t>.size)
    let ok = withUnsafeMutablePointer(to: &load) {
      $0.withMemoryRebound(to: integer_t.self, capacity: Int(n)) { host_statistics(host, HOST_CPU_LOAD_INFO, $0, &n) }
    }
    if ok == KERN_SUCCESS {
      let t = load.cpu_ticks
      let busy = Double(t.0) + Double(t.1) + Double(t.3), total = busy + Double(t.2)
      if let last, total > last.total { cpu = Int(100 * (busy - last.busy) / (total - last.total)) }
      last = (busy, total)
    }
    var vm = vm_statistics64()
    var m = mach_msg_type_number_t(MemoryLayout.size(ofValue: vm) / MemoryLayout<integer_t>.size)
    let vmOK = withUnsafeMutablePointer(to: &vm) {
      $0.withMemoryRebound(to: integer_t.self, capacity: Int(m)) { host_statistics64(host, HOST_VM_INFO64, $0, &m) }
    }
    if vmOK == KERN_SUCCESS {
      let pages = Double(vm.active_count) + Double(vm.wire_count) + Double(vm.compressor_page_count)
      memory = Int(100 * pages * Double(getpagesize()) / Double(ProcessInfo.processInfo.physicalMemory))
    }
    let values = try? URL(filePath: "/").resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
    diskFreeGB = Int((values?.volumeAvailableCapacityForImportantUsage ?? 0) / 1_000_000_000)
    let info = IOPSCopyPowerSourcesInfo().takeRetainedValue()
    let sources = IOPSCopyPowerSourcesList(info).takeRetainedValue() as [CFTypeRef]
    battery = sources.lazy.compactMap {
      (IOPSGetPowerSourceDescription(info, $0)?.takeUnretainedValue() as? [String: Any])?[kIOPSCurrentCapacityKey] as? Int
    }.first
  }
}
