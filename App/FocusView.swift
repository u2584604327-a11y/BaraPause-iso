import SwiftUI
import WidgetKit

struct FocusView: View {
    @AppStorage(SharedConfig.focusEndKey,store: SharedConfig.defaults) private var focusEnd = 0.0
    @AppStorage("language",store: SharedConfig.defaults) private var lang = "system"
    @AppStorage("focusPreferredMinutes", store: SharedConfig.defaults) private var selectedMinutes = 25
    @AppStorage("focusReminderEnabled", store: SharedConfig.defaults) private var reminder = false
    @State private var confirmRestart = false
    private var active: Bool { focusEnd > Date().timeIntervalSince1970 }

    private func tr(_ key:String)->String { TextKey.label(key,lang: lang) }

    private func startFocus() {
        SharedConfig.startFocus(minutes: selectedMinutes)
        focusEnd = SharedConfig.defaults.double(forKey: SharedConfig.focusEndKey)
        WidgetCenter.shared.reloadAllTimelines()
        FocusReminder.update(end: focusEnd, enabled: reminder, language: lang)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                CapyMascot().frame(height: 180)
                TimelineView(.periodic(from: .now,by: 1)) { context in
                    let seconds = SharedConfig.focusCountdown(end: focusEnd, at: context.date)
                    VStack {
                        Text(seconds > 0 ? tr("active") : tr("noFocus"))
                            .font(.headline)
                        Text(String(format:"%02d:%02d:%02d",seconds/3600,seconds/60%60,seconds%60))
                            .font(.system(size: 43,weight: .bold,design: .rounded))
                            .monospacedDigit()
                    }
                }
                Picker(tr("minutes"),selection:$selectedMinutes) {
                    ForEach(Array(Set([25, 50, 90, selectedMinutes])).sorted(), id: \.self) { value in
                        Text("\(value) \(tr("minutes"))").tag(value)
                    }
                }
                .pickerStyle(.segmented)
                Stepper("\(selectedMinutes) \(tr("minutes"))",value:$selectedMinutes,in:5...180,step:5)
                Button {
                    if active { confirmRestart = true } else { startFocus() }
                } label: {
                    Label(tr("focusStart"),systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .confirmationDialog(tr("restartFocus"), isPresented: $confirmRestart) {
                    Button(tr("focusStart")) { startFocus() }
                }
                Button {
                    SharedConfig.endFocus()
                    focusEnd=0
                    FocusReminder.update(end: 0, enabled: false, language: lang)
                    WidgetCenter.shared.reloadAllTimelines()
                } label: {
                    Label(tr("focusStop"),systemImage: "stop.circle")
                        .frame(maxWidth: .infinity)
                }.buttonStyle(.bordered)
                Toggle(tr("focusReminder"), isOn: $reminder)
                    .onChange(of: reminder) { _, enabled in
                        FocusReminder.update(end: focusEnd, enabled: enabled, language: lang, requestPermission: enabled)
                    }
                Text(tr("focusBackgroundNote"))
                    .foregroundStyle(.secondary).font(.footnote)
                Text(tr("shieldNote"))
                    .foregroundStyle(.secondary).font(.footnote)
            }.padding(22)
        }
    }
}
