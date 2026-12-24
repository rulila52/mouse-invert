import SwiftUI
import CoreGraphics

// MARK: - Версия приложения
enum AppInfo {
    static var shortVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    static var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
    static var display: String { "v\(shortVersion) (\(buildNumber))" }
}

// MARK: - Логика перехвата и сглаживания прокрутки
class ScrollInterceptor: ObservableObject {
    @AppStorage("isInvertEnabled") var isInvertEnabled: Bool = true
    @AppStorage("isSmoothEnabled") var isSmoothEnabled: Bool = true
    @Published var hasPermission: Bool = false
    
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    
    // Переменные для плавного скролла (120 Гц)
    private var smoothTimer: DispatchSourceTimer?
    private var targetDeltaY: Double = 0
    private var currentDeltaY: Double = 0
    private let timerQueue = DispatchQueue(label: "com.local.MouseInvert.smooth", qos: .userInteractive)
    
    // Идентификатор для отличия наших синтетических событий от реальных
    private let syntheticMarker: Int64 = 0x4D494E56 // "MINV"
    
    init() {
        checkPermissions()
        setupSmoothTimer()
        start()
    }
    
    func checkPermissions() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        hasPermission = AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
    
    // Таймер плавной инерции (120 кадров в секунду)
    private func setupSmoothTimer() {
        let timer = DispatchSource.makeTimerSource(queue: timerQueue)
        timer.schedule(deadline: .now(), repeating: .milliseconds(8)) // ~120 Hz
        
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            
            if abs(self.targetDeltaY - self.currentDeltaY) < 0.1 {
                self.targetDeltaY = 0
                self.currentDeltaY = 0
                return
            }
            
            let step = (self.targetDeltaY - self.currentDeltaY) * 0.22
            self.currentDeltaY += step
            
            self.postSmoothScrollEvent(deltaY: step)
        }
        timer.resume()
        self.smoothTimer = timer
    }
    
    // Отправка синтетического плавного события
    private func postSmoothScrollEvent(deltaY: Double) {
        guard let event = CGEvent(
            scrollWheelEvent2Source: nil,
            units: .pixel,
            wheelCount: 1,
            wheel1: Int32(round(deltaY)),
            wheel2: 0,
            wheel3: 0
        ) else { return }
        
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1)
        event.setDoubleValueField(.scrollWheelEventPointDeltaAxis1, value: deltaY)
        event.setIntegerValueField(.eventSourceUserData, value: syntheticMarker)
        
        event.post(tap: .cghidEventTap)
    }
    
    func start() {
        guard eventTap == nil else { return }
        let eventMask = (1 << CGEventType.scrollWheel.rawValue)
        
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                guard let refcon = refcon else { return Unmanaged.passUnretained(event) }
                let interceptor = Unmanaged<ScrollInterceptor>.fromOpaque(refcon).takeUnretainedValue()
                
                if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                    if let tap = interceptor.eventTap {
                        CGEvent.tapEnable(tap: tap, enable: true)
                    }
                    return Unmanaged.passUnretained(event)
                }
                
                if type == .scrollWheel {
                    if event.getIntegerValueField(.eventSourceUserData) == interceptor.syntheticMarker {
                        return Unmanaged.passUnretained(event)
                    }
                    
                    let isContinuous = event.getIntegerValueField(.scrollWheelEventIsContinuous)
                    
                    if isContinuous == 0 {
                        var deltaY = event.getIntegerValueField(.scrollWheelEventDeltaAxis1)
                        
                        if interceptor.isInvertEnabled {
                            deltaY = -deltaY
                        }
                        
                        if interceptor.isSmoothEnabled {
                            let pixelImpulse = Double(deltaY) * 14.0
                            interceptor.timerQueue.async {
                                if (interceptor.targetDeltaY > 0 && pixelImpulse < 0) ||
                                   (interceptor.targetDeltaY < 0 && pixelImpulse > 0) {
                                    interceptor.targetDeltaY = pixelImpulse
                                    interceptor.currentDeltaY = 0
                                } else {
                                    interceptor.targetDeltaY += pixelImpulse
                                }
                            }
                            return nil
                        } else {
                            event.setIntegerValueField(.scrollWheelEventDeltaAxis1, value: deltaY)
                        }
                    }
                }
                
                return Unmanaged.passUnretained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            DispatchQueue.main.async { self.hasPermission = false }
            return
        }
        
        self.eventTap = tap
        self.runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        
        DispatchQueue.main.async { self.hasPermission = true }
    }
    
    func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            if let source = runLoopSource {
                CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
            }
            eventTap = nil
            runLoopSource = nil
        }
    }
}

// MARK: - Интерфейс всплывающего меню
struct MenuContentView: View {
    @ObservedObject var interceptor: ScrollInterceptor
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "computermouse.fill")
                    .foregroundColor(.accentColor)
                Text("Настройки мыши")
                    .font(.headline)
            }
            
            HStack {
                Text("Инвертировать колесо")
                Spacer()
                Toggle("", isOn: $interceptor.isInvertEnabled)
                    .labelsHidden()
                    .toggleStyle(.switch)
            }
            
            HStack {
                Text("Плавная прокрутка")
                Spacer()
                Toggle("", isOn: $interceptor.isSmoothEnabled)
                    .labelsHidden()
                    .toggleStyle(.switch)
            }
            
            if !interceptor.hasPermission {
                Divider()
                VStack(alignment: .leading, spacing: 6) {
                    Text("⚠️ Нет доступа к управлению")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Button("Проверить доступ") {
                        interceptor.checkPermissions()
                        interceptor.stop()
                        interceptor.start()
                    }
                    .controlSize(.small)
                }
            }
            
            Divider()
            
            HStack {
                Text("MouseInvert \(AppInfo.display)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer()
                Button("Выйти") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.borderless)
                .foregroundColor(.secondary)
                .font(.caption)
            }
        }
        .padding(16)
        .frame(width: 260)
    }
}

// MARK: - Точка входа (Menu Bar приложение)
@main
struct MouseInvertApp: App {
    @StateObject private var interceptor = ScrollInterceptor()
    
    init() {
        // Защита от двойного запуска: если копия приложения с тем же bundle ID
        // уже работает — завершаем только что запущенный экземпляр
        let pid = ProcessInfo.processInfo.processIdentifier
        if let bundleID = Bundle.main.bundleIdentifier,
           NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
               .contains(where: { $0.processIdentifier != pid }) {
            exit(0)
        }
    }
    
    var body: some Scene {
        MenuBarExtra("MouseInvert", systemImage: "computermouse.fill") {
            MenuContentView(interceptor: interceptor)
        }
        .menuBarExtraStyle(.window)
    }
}

