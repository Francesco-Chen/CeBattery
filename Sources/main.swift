import SwiftUI
import AppKit
import IOKit
import IOKit.ps

// MARK: - 国际化 (English / 简体中文)
enum AppLanguage: String {
    case en
    case zh
}

final class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    private static let defaultsKey = "AppLanguage"
    private var persistChanges = true
    
    @Published var current: AppLanguage {
        didSet {
            if persistChanges {
                UserDefaults.standard.set(current.rawValue, forKey: Self.defaultsKey)
            }
            onChange?(current)
        }
    }
    
    var onChange: ((AppLanguage) -> Void)?
    
    private init() {
        if let saved = UserDefaults.standard.string(forKey: Self.defaultsKey),
           let lang = AppLanguage(rawValue: saved) {
            self.current = lang
        } else {
            let preferred = Locale.preferredLanguages.first?.lowercased() ?? "en"
            self.current = preferred.hasPrefix("zh") ? .zh : .en
        }
    }
    
    func toggle() {
        current = (current == .zh) ? .en : .zh
    }
    
    func setTemporary(_ lang: AppLanguage) {
        persistChanges = false
        current = lang
        persistChanges = true
    }
}

struct L10n {
    let lang: AppLanguage
    
    var appName: String { lang == .zh ? "测灵石" : "CeBattery" }
    var refresh: String { lang == .zh ? "刷新" : "Refresh" }
    var languageToggleLabel: String { lang == .zh ? "EN" : "中文" }
    
    // Card 1 Left
    var batteryHealthTitle: String { lang == .zh ? "电池最大健康度" : "Battery Health (SOH)" }
    var conditionNormal: String { lang == .zh ? "正常 (Normal)" : "Normal" }
    var conditionFair: String { lang == .zh ? "建议关注 (Fair)" : "Fair" }
    var conditionService: String { lang == .zh ? "建议维修 (Service)" : "Service" }
    
    // Card 1 Right
    var currentChargeTitle: String { lang == .zh ? "当前剩余电量" : "Current Charge" }
    var statusCharging: String { lang == .zh ? "⚡️ 充电中" : "⚡️ Charging" }
    var statusPluggedIn: String { lang == .zh ? "🔌 已连电源" : "🔌 Plugged In" }
    var statusOnBattery: String { lang == .zh ? "🔋 电池供电" : "🔋 On Battery" }
    var cycleCountTitle: String { lang == .zh ? "循环计数" : "Cycle Count" }
    func cycleCountValue(_ count: Int) -> String {
        lang == .zh ? "\(count) 次" : "\(count)"
    }
    var voltageTitle: String { lang == .zh ? "当前电压" : "Voltage" }
    var powerTitle: String { lang == .zh ? "充放电功率" : "Power" }
    var temperatureTitle: String { lang == .zh ? "电池温度" : "Temperature" }
    
    // Card 2
    var cellParamsTitle: String { lang == .zh ? "电芯与出厂容量参数" : "Battery Cell & Capacity" }
    var designCapacityLabel: String { lang == .zh ? "出厂设计容量:" : "Design Capacity:" }
    var fullChargeCapacityLabel: String { lang == .zh ? "充满最大容量 (FCC):" : "Full Charge (FCC):" }
    var batteryConditionLabel: String { lang == .zh ? "电池状态评估:" : "Battery Condition:" }
    var amperageLabel: String { lang == .zh ? "实时充/放电电流:" : "Current (Amperage):" }
    var realTimePowerLabel: String { lang == .zh ? "实时电芯功率:" : "Real-Time Power:" }
    var batteryTempLabel: String { lang == .zh ? "电芯实时温度:" : "Battery Temperature:" }
    
    // Card 3
    var displaySpecsTitle: String { lang == .zh ? "显示屏规格" : "Display Specifications" }
    var defaultDisplayName: String { lang == .zh ? "内置显示屏" : "Built-in Display" }
    func logicalSpec(width: Int, height: Int, scale: Double) -> String {
        let scaleStr = String(format: "%.0fx", scale)
        if lang == .zh {
            return "逻辑视口尺寸: \(width) × \(height) pt  |  倍率: \(scaleStr)"
        }
        return "Logical: \(width) × \(height) pt  |  Scale: \(scaleStr)"
    }
    var physicalResolutionLabel: String { lang == .zh ? "真实物理分辨率" : "Physical Resolution" }
    
    // Footer
    var liveMonitoring: String { lang == .zh ? "实时监测中 (每 3 秒刷新)" : "Live Monitoring (Refreshes every 3s)" }
    func updatedAt(_ time: String) -> String {
        lang == .zh ? "更新于 \(time)" : "Updated \(time)"
    }
    
    // Menu Bar
    var menuAbout: String { lang == .zh ? "关于 测灵石" : "About CeBattery" }
    var menuHide: String { lang == .zh ? "隐藏 测灵石" : "Hide CeBattery" }
    var menuHideOthers: String { lang == .zh ? "隐藏其他" : "Hide Others" }
    var menuShowAll: String { lang == .zh ? "显示全部" : "Show All" }
    var menuQuit: String { lang == .zh ? "退出 测灵石 (Quit)" : "Quit CeBattery" }
    var menuWindow: String { lang == .zh ? "窗口" : "Window" }
    var menuMinimize: String { lang == .zh ? "最小化" : "Minimize" }
    var menuCloseWindow: String { lang == .zh ? "关闭窗口" : "Close Window" }
}

// MARK: - 数据模型
struct BatteryStats {
    var cycleCount: Int = 0
    var designCapacity: Int = 0
    var rawMaxCapacity: Int = 0
    var currentCapacityPercent: Int = 0
    var healthPercent: Double = 100.0
    var isCharging: Bool = false
    var isExternalConnected: Bool = false
    var voltage: Double = 0.0
    var amperage: Int = 0
    var temperature: Double = 0.0
    var adapterWatts: Int? = nil
    
    // 实时计算电池充/放电功率 (Watts)
    var wattage: Double {
        return abs(voltage * Double(amperage) / 1000.0)
    }
    
    // 带说明的格式化功率
    func wattageFormatted(for lang: AppLanguage) -> String {
        let w = wattage
        if isCharging || amperage > 0 {
            if let adp = adapterWatts {
                return lang == .zh
                    ? String(format: "+%.2f W (%dW 适配器)", w, adp)
                    : String(format: "+%.2f W (%dW Adapter)", w, adp)
            }
            return lang == .zh
                ? String(format: "+%.2f W (充电)", w)
                : String(format: "+%.2f W (Charging)", w)
        } else if amperage < 0 {
            return lang == .zh
                ? String(format: "-%.2f W (放电)", w)
                : String(format: "-%.2f W (Discharging)", w)
        } else if isExternalConnected {
            if let adp = adapterWatts {
                return lang == .zh
                    ? String(format: "0.00 W (已连 %dW 电源)", adp)
                    : String(format: "0.00 W (%dW Adapter)", adp)
            }
            return lang == .zh ? "0.00 W (已接电源)" : "0.00 W (Plugged In)"
        } else {
            return "0.00 W"
        }
    }
    
    // 紧凑格式化功率
    var wattageShortFormatted: String {
        let w = wattage
        if isCharging || amperage > 0 {
            return String(format: "+%.2f W", w)
        } else if amperage < 0 {
            return String(format: "-%.2f W", w)
        } else {
            return "0.00 W"
        }
    }
    
    // 格式化电池温度
    var temperatureFormatted: String {
        if temperature > 0.0 {
            return String(format: "%.1f °C", temperature)
        }
        return "-- °C"
    }
    
    func condition(for lang: AppLanguage) -> String {
        let t = L10n(lang: lang)
        if healthPercent >= 80.0 && cycleCount < 1000 {
            return t.conditionNormal
        } else if healthPercent >= 60.0 {
            return t.conditionFair
        } else {
            return t.conditionService
        }
    }
    
    var conditionColor: Color {
        if healthPercent >= 80.0 && cycleCount < 1000 {
            return .green
        } else if healthPercent >= 60.0 {
            return .orange
        } else {
            return .red
        }
    }
}

struct ScreenStats: Identifiable {
    let id = UUID()
    var name: String = "Built-in Display"
    var logicalWidth: Int = 0
    var logicalHeight: Int = 0
    var scaleFactor: Double = 2.0
    var pixelWidth: Int = 0
    var pixelHeight: Int = 0
}

// MARK: - 状态监视器
class SystemMonitorViewModel: ObservableObject {
    @Published var battery = BatteryStats()
    @Published var screens: [ScreenStats] = []
    @Published var lastUpdated = Date()
    @Published var modelName: String = "Mac"
    @Published var isRefreshing = false
    
    init() {
        self.modelName = detectMacModelAndCPU()
        refreshAll()
    }
    
    func refreshAll() {
        isRefreshing = true
        self.modelName = detectMacModelAndCPU()
        fetchBattery(sync: false)
        fetchScreens(sync: false)
        lastUpdated = Date()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.isRefreshing = false
        }
    }
    
    func refreshAllSync() {
        self.modelName = detectMacModelAndCPU()
        fetchBattery(sync: true)
        fetchScreens(sync: true)
        lastUpdated = Date()
    }
    
    private func detectMacModelAndCPU() -> String {
        var size = 0
        sysctlbyname("hw.model", nil, &size, nil, 0)
        var modelChars = [CChar](repeating: 0, count: size)
        sysctlbyname("hw.model", &modelChars, &size, nil, 0)
        let modelId = String(cString: modelChars)
        
        var friendlyName = "Mac"
        if modelId.hasPrefix("MacBookPro") {
            friendlyName = "MacBook Pro"
        } else if modelId.hasPrefix("MacBookAir") {
            friendlyName = "MacBook Air"
        } else if modelId.hasPrefix("MacBook") {
            friendlyName = "MacBook"
        } else if modelId.hasPrefix("Macmini") {
            friendlyName = "Mac mini"
        } else if modelId.hasPrefix("iMac") {
            friendlyName = "iMac"
        } else if modelId.hasPrefix("MacPro") {
            friendlyName = "Mac Pro"
        } else if modelId.hasPrefix("MacStudio") {
            friendlyName = "Mac Studio"
        } else if modelId.hasPrefix("Mac17,3") || modelId.hasPrefix("Mac17,4") || modelId.hasPrefix("Mac15,12") || modelId.hasPrefix("Mac14,2") {
            friendlyName = "MacBook Air"
        } else if modelId.hasPrefix("Mac16,") || modelId.hasPrefix("Mac15,3") || modelId.hasPrefix("Mac14,5") {
            friendlyName = "MacBook Pro"
        }
        
        var cpuSize = 0
        sysctlbyname("machdep.cpu.brand_string", nil, &cpuSize, nil, 0)
        var cpuChars = [CChar](repeating: 0, count: cpuSize)
        sysctlbyname("machdep.cpu.brand_string", &cpuChars, &cpuSize, nil, 0)
        var cpu = String(cString: cpuChars).trimmingCharacters(in: .whitespacesAndNewlines)
        
        if cpu.contains("Apple M") {
            if let range = cpu.range(of: "Apple M[0-9]+[A-Za-z ]*", options: .regularExpression) {
                cpu = String(cpu[range]).trimmingCharacters(in: .whitespaces)
            }
        } else if cpu.contains("Intel") {
            if cpu.contains("i5") { cpu = "Intel Core i5" }
            else if cpu.contains("i7") { cpu = "Intel Core i7" }
            else if cpu.contains("i9") { cpu = "Intel Core i9" }
            else if cpu.contains("i3") { cpu = "Intel Core i3" }
            else { cpu = "Intel Core" }
        }
        if cpu.isEmpty { cpu = "Apple Silicon" }
        
        return "\(friendlyName) (\(modelId)) · \(cpu)"
    }
    
    private func fetchBattery(sync: Bool) {
        // 1. 获取系统官方标准电量百分比 (保证任何机型百分比准确)
        var sysPercent: Int? = nil
        if let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
           let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef] {
            for source in sources {
                if let desc = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: Any],
                   let cur = desc[kIOPSCurrentCapacityKey] as? Int,
                   let max = desc[kIOPSMaxCapacityKey] as? Int, max > 0 {
                    sysPercent = Int(round((Double(cur) / Double(max)) * 100.0))
                    break
                }
            }
        }
        
        // 2. 读取 IOKit 底层电池驱动寄存数据
        let matchingDict = IOServiceMatching("AppleSmartBattery")
        let service = IOServiceGetMatchingService(kIOMainPortDefault, matchingDict)
        guard service != 0 else { return }
        defer { IOObjectRelease(service) }
        
        var props: Unmanaged<CFMutableDictionary>?
        let result = IORegistryEntryCreateCFProperties(service, &props, kCFAllocatorDefault, 0)
        guard result == KERN_SUCCESS, let data = props?.takeRetainedValue() as? [String: Any] else { return }
        
        let cycleCount = data["CycleCount"] as? Int ?? 0
        let designCap = data["DesignCapacity"] as? Int ?? 0
        
        // 提取充满最大容量 (Full Charge Capacity, FCC in mAh)
        var fullChargeCapMah = data["AppleRawMaxCapacity"] as? Int ?? 0
        if fullChargeCapMah == 0 {
            if let maxCap = data["MaxCapacity"] as? Int, maxCap > 100 {
                fullChargeCapMah = maxCap
            } else {
                fullChargeCapMah = data["NominalChargeCapacity"] as? Int ?? designCap
            }
        }
        
        // 计算真实物理健康度百分比 (Physical State of Health, SOH %)
        // 国际标准与行业统一公式: SOH = (充满最大容量 FCC ÷ 出厂设计容量 Design Capacity) × 100%
        var healthPct: Double = 100.0
        if designCap > 0 && fullChargeCapMah > 0 {
            healthPct = (Double(fullChargeCapMah) / Double(designCap)) * 100.0
        } else if let official = data["MaxCapacity"] as? Int, official <= 100, official > 0 {
            healthPct = Double(official)
        }
        
        // 提取当前电量百分比 (Charge %)
        var chargePct: Int = 0
        if let sp = sysPercent {
            chargePct = sp
        } else {
            let rawCur = data["CurrentCapacity"] as? Int ?? 0
            if rawCur <= 100 && rawCur >= 0 {
                chargePct = rawCur
            } else if fullChargeCapMah > 0 {
                chargePct = min(100, Int(round((Double(rawCur) / Double(fullChargeCapMah)) * 100.0)))
            }
        }
        
        let isCharging = data["IsCharging"] as? Bool ?? false
        let isExtConnected = data["ExternalConnected"] as? Bool ?? false
        let voltage = (data["Voltage"] as? Double ?? 0.0) / 1000.0
        
        // 充放电电流（处理 IOKit 64位有符号补码，放电时为负值，充电时为正值）
        var amperage = 0
        if let rawNum = (data["InstantAmperage"] ?? data["Amperage"]) as? NSNumber {
            let u64 = UInt64(truncating: rawNum)
            amperage = Int(Int64(bitPattern: u64))
        }
        
        // 电池温度 (SBS 规范单位为 0.1K 绝对温标；或部分 Apple Silicon 系统的 centi-Celsius)
        var tempC: Double = 0.0
        if let rawT = data["Temperature"] as? Int, rawT > 1000 {
            tempC = (Double(rawT) / 10.0) - 273.15
        } else if let vt = data["VirtualTemperature"] as? Int, vt > 0 {
            tempC = Double(vt) / 100.0
        }
        
        // 适配器标称功率 (Watts)
        var adapterW: Int? = nil
        if let adapter = data["AdapterDetails"] as? [String: Any],
           let w = adapter["Watts"] as? Int, w > 0 {
            adapterW = w
        }
        
        let stats = BatteryStats(
            cycleCount: cycleCount,
            designCapacity: designCap,
            rawMaxCapacity: fullChargeCapMah,
            currentCapacityPercent: chargePct,
            healthPercent: healthPct,
            isCharging: isCharging,
            isExternalConnected: isExtConnected,
            voltage: voltage,
            amperage: amperage,
            temperature: tempC,
            adapterWatts: adapterW
        )
        
        if sync {
            self.battery = stats
        } else {
            DispatchQueue.main.async {
                self.battery = stats
            }
        }
    }
    
    private func fetchScreens(sync: Bool) {
        var list: [ScreenStats] = []
        for screen in NSScreen.screens {
            let f = screen.frame
            let s = screen.backingScaleFactor
            list.append(ScreenStats(
                name: screen.localizedName,
                logicalWidth: Int(f.width),
                logicalHeight: Int(f.height),
                scaleFactor: s,
                pixelWidth: Int(f.width * s),
                pixelHeight: Int(f.height * s)
            ))
        }
        if sync {
            self.screens = list
        } else {
            DispatchQueue.main.async {
                self.screens = list
            }
        }
    }
}

// MARK: - 主界面视图 (使用最新 Material 模糊玻璃 API)
struct ContentView: View {
    @StateObject private var vm: SystemMonitorViewModel
    @ObservedObject private var langManager = LanguageManager.shared
    let useScrollView: Bool
    let timer = Timer.publish(every: 3, on: .main, in: .common).autoconnect()
    
    init(vm: SystemMonitorViewModel = SystemMonitorViewModel(), useScrollView: Bool = true) {
        _vm = StateObject(wrappedValue: vm)
        self.useScrollView = useScrollView
    }
    
    private var t: L10n { L10n(lang: langManager.current) }
    
    // 读取调参配置（默认极透：无灰底遮挡）
    private var config: (bgTint: Double, cardOpacity: Double, borderOpacity: Double) {
        let candidatePaths = [
            Bundle.main.path(forResource: "glass_config", ofType: "json"),
            URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("glass_config.json").path
        ].compactMap { $0 }
        for path in candidatePaths {
            if let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                return (
                    bgTint: json["bgTint"] as? Double ?? 0.0,
                    cardOpacity: json["cardOpacity"] as? Double ?? 0.30,
                    borderOpacity: json["borderOpacity"] as? Double ?? 0.40
                )
            }
        }
        return (bgTint: 0.0, cardOpacity: 0.30, borderOpacity: 0.40)
    }
    
    private var appLogo: NSImage? {
        if let bundlePath = Bundle.main.path(forResource: "AppIcon", ofType: "png"),
           let img = NSImage(contentsOfFile: bundlePath) {
            return img
        }
        let fallback = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("Resources/AppIcon.png").path
        if let img = NSImage(contentsOfFile: fallback) {
            return img
        }
        return NSApp.applicationIconImage
    }
    
    var body: some View {
        ZStack {
            // 背景透光控制层
            Color.black.opacity(config.bgTint)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 顶栏 Header（包含 Logo 与标题）
                HStack(alignment: .center, spacing: 14) {
                    Spacer().frame(width: 58) // 避开左侧红黄绿胶囊留白
                    
                    if let logo = appLogo {
                        Image(nsImage: logo)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 44, height: 44)
                            .shadow(color: .purple.opacity(0.35), radius: 6, y: 1)
                    }
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text(t.appName)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        Text(vm.modelName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    Button(action: { langManager.toggle() }) {
                        Text(t.languageToggleLabel)
                            .font(.callout)
                            .fontWeight(.medium)
                            .lineLimit(1)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.18), in: Capsule())
                    .overlay(Capsule().stroke(Color.white.opacity(0.24), lineWidth: 1))
                    
                    Button(action: { vm.refreshAll() }) {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.clockwise")
                                .font(.callout)
                                .rotationEffect(.degrees(vm.isRefreshing ? 360 : 0))
                                .animation(vm.isRefreshing ? Animation.linear(duration: 0.6).repeatForever(autoreverses: false) : .default, value: vm.isRefreshing)
                            Text(t.refresh)
                                .font(.callout)
                                .fontWeight(.medium)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.18), in: Capsule())
                    .overlay(Capsule().stroke(Color.white.opacity(0.24), lineWidth: 1))
                }
                .padding(.horizontal, 22)
                .padding(.top, 18)
                .padding(.bottom, 16)
                
                // 主体卡片区（实时窗口支持滚动；离屏截图跳过 NSScrollView 以便 ImageRenderer 完整渲染）
                if useScrollView {
                    ScrollView {
                        cardsSection
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    cardsSection
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                
                // 底栏状态条 (带磨砂玻璃背景)
                HStack {
                    HStack(spacing: 7) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text(t.liveMonitoring)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Text(t.updatedAt(vm.lastUpdated.formatted(date: .omitted, time: .standard)))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .padding(.horizontal, 24)
                .padding(.top, 11)
                .padding(.bottom, 13)
                .layoutPriority(1)
                .background(Color.black.opacity(0.18))
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(Color.white.opacity(0.1)),
                    alignment: .top
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onReceive(timer) { _ in
            vm.refreshAll()
        }
    }
    
    private var cardsSection: some View {
        VStack(spacing: 18) {
            // 1. 核心状态双卡片区
            HStack(spacing: 16) {
                // 左卡片：健康度圆环仪表
                VStack(spacing: 12) {
                    Text(t.batteryHealthTitle)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    ZStack {
                        Circle()
                            .stroke(Color.green.opacity(0.16), lineWidth: 13)
                            .frame(width: 118, height: 118)
                        
                        Circle()
                            .trim(from: 0, to: min(CGFloat(vm.battery.healthPercent) / 100.0, 1.0))
                            .stroke(
                                LinearGradient(
                                    colors: vm.battery.healthPercent >= 80 ? [.green, .mint, .teal] : (vm.battery.healthPercent >= 60 ? [.orange, .yellow] : [.red, .orange]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 13, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 118, height: 118)
                        
                        VStack(spacing: 2) {
                            Text(verbatim: String(format: "%.1f%%", vm.battery.healthPercent))
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                            Text(vm.battery.condition(for: langManager.current))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(vm.battery.conditionColor)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .padding(.horizontal, 6)
                        }
                    }
                    
                    Text(verbatim: "SOH: \(vm.battery.rawMaxCapacity) / \(vm.battery.designCapacity) mAh")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(config.cardOpacity))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(config.borderOpacity), lineWidth: 1)
                )
                
                // 右卡片：电量与实时电源状态
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Image(systemName: vm.battery.isCharging ? "bolt.batteryblock.fill" : "battery.75percent")
                            .font(.system(size: 28))
                            .foregroundColor(vm.battery.isCharging ? .yellow : .green)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t.currentChargeTitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(verbatim: "\(vm.battery.currentCapacityPercent)%")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                        }
                        
                        Spacer()
                        
                        FrostedBadge(
                            text: vm.battery.isCharging ? t.statusCharging : (vm.battery.isExternalConnected ? t.statusPluggedIn : t.statusOnBattery),
                            color: vm.battery.isCharging ? .orange : (vm.battery.isExternalConnected ? .blue : .gray)
                        )
                    }
                    
                    // 电量进度条（纯 SwiftUI 渲染，保证实时界面与离屏截图一致）
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.16))
                            Capsule()
                                .fill(vm.battery.isCharging ? Color.orange : Color.green)
                                .frame(width: geo.size.width * CGFloat(max(0, min(100, vm.battery.currentCapacityPercent))) / 100.0)
                        }
                    }
                    .frame(height: 7)
                    
                    Divider().opacity(0.4)
                    
                    HStack {
                        InfoRow(icon: "arrow.triangle.2.circlepath", title: t.cycleCountTitle, value: t.cycleCountValue(vm.battery.cycleCount))
                        Spacer()
                        InfoRow(icon: "bolt.fill", title: t.voltageTitle, value: String(format: "%.2f V", vm.battery.voltage))
                    }
                    
                    HStack {
                        InfoRow(
                            icon: "bolt.badge.clock",
                            title: t.powerTitle,
                            value: vm.battery.wattageShortFormatted
                        )
                        Spacer()
                        InfoRow(
                            icon: "thermometer.medium",
                            title: t.temperatureTitle,
                            value: vm.battery.temperatureFormatted
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(config.cardOpacity))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(config.borderOpacity), lineWidth: 1)
                )
            }
            .fixedSize(horizontal: false, vertical: true)
            
            // 2. 电池容量与电芯参数卡片
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "cpu")
                        .font(.headline)
                        .foregroundStyle(.blue)
                    Text(t.cellParamsTitle)
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                
                Grid(alignment: .leading, horizontalSpacing: 28, verticalSpacing: 12) {
                    GridRow {
                        Text(t.designCapacityLabel).foregroundStyle(.secondary)
                        Text(verbatim: "\(String(vm.battery.designCapacity)) mAh").fontWeight(.semibold)
                        Text(t.fullChargeCapacityLabel).foregroundStyle(.secondary)
                        Text(verbatim: "\(String(vm.battery.rawMaxCapacity)) mAh").fontWeight(.semibold)
                    }
                    GridRow {
                        Text(t.batteryConditionLabel).foregroundStyle(.secondary)
                        Text(vm.battery.condition(for: langManager.current)).foregroundColor(vm.battery.conditionColor).fontWeight(.semibold)
                        Text(t.amperageLabel).foregroundStyle(.secondary)
                        Text(verbatim: "\(String(vm.battery.amperage)) mA").fontWeight(.semibold)
                    }
                    GridRow {
                        Text(t.realTimePowerLabel).foregroundStyle(.secondary)
                        Text(verbatim: vm.battery.wattageFormatted(for: langManager.current)).fontWeight(.semibold)
                        Text(t.batteryTempLabel).foregroundStyle(.secondary)
                        Text(verbatim: vm.battery.temperatureFormatted).fontWeight(.semibold)
                    }
                }
                .font(.body)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(config.cardOpacity))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(config.borderOpacity), lineWidth: 1)
            )
            
            // 3. 屏幕与显示器规格卡片
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "display")
                        .font(.headline)
                        .foregroundStyle(.indigo)
                    Text(t.displaySpecsTitle)
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                
                ForEach(vm.screens) { s in
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(s.name)
                                .font(.body)
                                .fontWeight(.semibold)
                            Text(verbatim: t.logicalSpec(width: s.logicalWidth, height: s.logicalHeight, scale: s.scaleFactor))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 3) {
                            Text(verbatim: "\(String(s.pixelWidth)) × \(String(s.pixelHeight))")
                                .font(.system(.body, design: .monospaced))
                                .fontWeight(.bold)
                                .foregroundStyle(.indigo)
                            Text(t.physicalResolutionLabel)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(config.cardOpacity))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(config.borderOpacity), lineWidth: 1)
            )
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }
}

// 辅助视图：参数小项
struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(verbatim: value)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
            }
        }
    }
}

// 辅助视图：磨砂玻璃药丸徽章
struct FrostedBadge: View {
    let text: String
    let color: Color
    
    var body: some View {
        Text(text)
            .font(.callout)
            .fontWeight(.semibold)
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background(color.opacity(0.18))
            .foregroundColor(color)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(color.opacity(0.3), lineWidth: 0.8)
            )
    }
}

// MARK: - AppKit 窗口配置（全屏无边框毛玻璃窗口，无须任何 Terminal）
class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMainMenu()
        
        // 注册全局键盘监听，确保无论窗口焦点处于何处，Command+Q 均可直接秒退
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "q" {
                NSApplication.shared.terminate(nil)
                return nil
            }
            if event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "w" {
                self?.window.performClose(nil)
                return nil
            }
            return event
        }

        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 720, height: 710),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.minSize = NSSize(width: 680, height: 560)
        window.center()
        window.title = L10n(lang: LanguageManager.shared.current).appName
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.isOpaque = false
        window.backgroundColor = .clear

        let visualEffect = NSVisualEffectView()
        visualEffect.blendingMode = .behindWindow
        visualEffect.state = .active
        visualEffect.material = .hudWindow

        let hostingView = NSHostingView(rootView: ContentView())
        hostingView.safeAreaRegions = []
        hostingView.sizingOptions = []
        hostingView.translatesAutoresizingMaskIntoConstraints = false
        visualEffect.addSubview(hostingView)
        NSLayoutConstraint.activate([
            hostingView.leadingAnchor.constraint(equalTo: visualEffect.leadingAnchor),
            hostingView.trailingAnchor.constraint(equalTo: visualEffect.trailingAnchor),
            hostingView.topAnchor.constraint(equalTo: visualEffect.topAnchor),
            hostingView.bottomAnchor.constraint(equalTo: visualEffect.bottomAnchor)
        ])

        window.contentView = visualEffect
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        
        LanguageManager.shared.onChange = { [weak self] lang in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.window.title = L10n(lang: lang).appName
                self.setupMainMenu()
            }
        }
    }
    
    private func setupMainMenu() {
        let t = L10n(lang: LanguageManager.shared.current)
        let mainMenu = NSMenu()
        
        // 1. 应用主菜单 (App Menu)
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        
        let appMenu = NSMenu(title: t.appName)
        appMenuItem.submenu = appMenu
        
        // 关于
        let aboutItem = NSMenuItem(
            title: t.menuAbout,
            action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
            keyEquivalent: ""
        )
        appMenu.addItem(aboutItem)
        appMenu.addItem(NSMenuItem.separator())
        
        // 隐藏 (Cmd + H)
        let hideItem = NSMenuItem(
            title: t.menuHide,
            action: #selector(NSApplication.hide(_:)),
            keyEquivalent: "h"
        )
        appMenu.addItem(hideItem)
        
        // 隐藏其他 (Cmd + Option + H)
        let hideOthersItem = NSMenuItem(
            title: t.menuHideOthers,
            action: #selector(NSApplication.hideOtherApplications(_:)),
            keyEquivalent: "h"
        )
        hideOthersItem.keyEquivalentModifierMask = [.command, .option]
        appMenu.addItem(hideOthersItem)
        
        // 显示全部
        let showAllItem = NSMenuItem(
            title: t.menuShowAll,
            action: #selector(NSApplication.unhideAllApplications(_:)),
            keyEquivalent: ""
        )
        appMenu.addItem(showAllItem)
        appMenu.addItem(NSMenuItem.separator())
        
        // 退出 (Quit) - Cmd + Q
        let quitItem = NSMenuItem(
            title: t.menuQuit,
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        quitItem.keyEquivalentModifierMask = .command
        appMenu.addItem(quitItem)
        
        // 2. 窗口菜单 (Window)
        let windowMenuItem = NSMenuItem()
        mainMenu.addItem(windowMenuItem)
        
        let windowMenu = NSMenu(title: t.menuWindow)
        windowMenuItem.submenu = windowMenu
        
        let miniItem = NSMenuItem(
            title: t.menuMinimize,
            action: #selector(NSWindow.miniaturize(_:)),
            keyEquivalent: "m"
        )
        windowMenu.addItem(miniItem)
        
        let closeItem = NSMenuItem(
            title: t.menuCloseWindow,
            action: #selector(NSWindow.performClose(_:)),
            keyEquivalent: "w"
        )
        windowMenu.addItem(closeItem)
        
        NSApp.mainMenu = mainMenu
        NSApp.windowsMenu = windowMenu
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}

// MARK: - CI / CLI 截图渲染视图
struct ScreenshotWindowView: View {
    let vm: SystemMonitorViewModel
    
    var body: some View {
        ZStack {
            // 柔和紫色渐变背景，凸显毛玻璃透光效果
            LinearGradient(
                colors: [
                    Color(red: 0.24, green: 0.14, blue: 0.42),
                    Color(red: 0.15, green: 0.18, blue: 0.36),
                    Color(red: 0.28, green: 0.16, blue: 0.44)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay(
                RadialGradient(
                    colors: [Color.purple.opacity(0.42), .clear],
                    center: .topTrailing,
                    startRadius: 40,
                    endRadius: 520
                )
            )
            .overlay(
                RadialGradient(
                    colors: [Color.indigo.opacity(0.38), .clear],
                    center: .bottomLeading,
                    startRadius: 40,
                    endRadius: 480
                )
            )
            
            ZStack(alignment: .topLeading) {
                ContentView(vm: vm, useScrollView: false)
                    .frame(width: 720, height: 710)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 0.18, green: 0.17, blue: 0.24).opacity(0.76),
                                Color(red: 0.14, green: 0.15, blue: 0.22).opacity(0.80)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                
                // macOS 窗口红黄绿控制点
                HStack(spacing: 8) {
                    Circle().fill(Color(red: 1.0, green: 0.37, blue: 0.34)).frame(width: 12, height: 12)
                    Circle().fill(Color(red: 1.0, green: 0.74, blue: 0.18)).frame(width: 12, height: 12)
                    Circle().fill(Color(red: 0.15, green: 0.79, blue: 0.25)).frame(width: 12, height: 12)
                }
                .padding(.leading, 18)
                .padding(.top, 16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.24), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.45), radius: 28, x: 0, y: 16)
            .padding(36)
        }
        .frame(width: 792, height: 782)
        .environment(\.colorScheme, .dark)
    }
}

@MainActor
func renderScreenshot(outputPath: String, lang: AppLanguage?) -> Bool {
    if let lang = lang {
        LanguageManager.shared.setTemporary(lang)
    }
    let vm = SystemMonitorViewModel()
    vm.refreshAllSync()
    
    let view = ScreenshotWindowView(vm: vm)
    let renderer = ImageRenderer(content: view)
    renderer.scale = 2.0
    renderer.proposedSize = ProposedViewSize(width: 792, height: 782)
    
    guard let cgImage = renderer.cgImage else {
        fputs("Error: ImageRenderer failed to produce CGImage\n", stderr)
        return false
    }
    let rep = NSBitmapImageRep(cgImage: cgImage)
    guard let pngData = rep.representation(using: .png, properties: [:]) else {
        fputs("Error: Failed to encode PNG data\n", stderr)
        return false
    }
    
    let outURL = URL(fileURLWithPath: outputPath)
    do {
        try FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try pngData.write(to: outURL)
        print("Screenshot saved: \(outputPath)")
        return true
    } catch {
        fputs("Error: Failed to write screenshot to \(outputPath): \(error)\n", stderr)
        return false
    }
}

// MARK: - CLI 入口（支持 --screenshot <output.png> [--lang en|zh]）
let args = CommandLine.arguments
if let idx = args.firstIndex(of: "--screenshot") {
    guard idx + 1 < args.count else {
        fputs("Usage: CeBattery --screenshot <output.png> [--lang en|zh]\n", stderr)
        exit(1)
    }
    let outputPath = args[idx + 1]
    var lang: AppLanguage? = nil
    if let langIdx = args.firstIndex(of: "--lang"), langIdx + 1 < args.count {
        lang = AppLanguage(rawValue: args[langIdx + 1].lowercased())
    }
    let app = NSApplication.shared
    app.setActivationPolicy(.prohibited)
    let ok = MainActor.assumeIsolated {
        renderScreenshot(outputPath: outputPath, lang: lang)
    }
    exit(ok ? 0 : 1)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
