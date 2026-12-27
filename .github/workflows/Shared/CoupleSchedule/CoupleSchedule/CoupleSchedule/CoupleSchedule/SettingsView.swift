import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("dark_theme", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var isDarkTheme = true

    @AppStorage("control_color_index", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var controlColorIndex = 0

    @AppStorage("lesson_color_index", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var lessonColorIndex = 0

    @AppStorage("my_bg_path", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var myBgPath = ""

    @AppStorage("her_bg_path", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var herBgPath = ""

    @State private var showMyPicker = false
    @State private var showHerPicker = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Стиль кнопок управления")) {
                    Picker("Цвет кнопок", selection: $controlColorIndex) {
                        ForEach(0..<ScheduleStore.controlColorNames.count, id: \.self) { idx in
                            HStack {
                                Circle()
                                    .fill(Color(uiColor: ScheduleStore.controlColors[idx]))
                                    .frame(width: 16, height: 16)
                                Text(ScheduleStore.controlColorNames[idx])
                            }
                            .tag(idx)
                        }
                    }
                }

                Section(header: Text("Стиль карточек занятий")) {
                    Picker("Цвет карточек", selection: $lessonColorIndex) {
                        ForEach(0..<ScheduleStore.lessonColorNames.count, id: \.self) { idx in
                            Text(ScheduleStore.lessonColorNames[idx]).tag(idx)
                        }
                    }
                }

                Section(header: Text("Фон слева")) {
                    HStack {
                        Button("Выбрать фото") { showMyPicker = true }
                            .buttonStyle(.bordered)
                            .tint(myBgPath.isEmpty ? .blue : .green)
                        Button("Убрать") { myBgPath = "" }
                            .buttonStyle(.bordered)
                            .tint(myBgPath.isEmpty ? .gray : .red)
                    }
                }

                Section(header: Text("Фон справа")) {
                    HStack {
                        Button("Выбрать фото") { showHerPicker = true }
                            .buttonStyle(.bordered)
                            .tint(herBgPath.isEmpty ? .blue : .green)
                        Button("Убрать") { herBgPath = "" }
                            .buttonStyle(.bordered)
                            .tint(herBgPath.isEmpty ? .gray : .red)
                    }
                }

                Section {
                    Toggle("Тёмная тема", isOn: $isDarkTheme)
                }
            }
            .navigationTitle("Настройки")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
            .sheet(isPresented: $showMyPicker) {
                PhotoPicker { url in
                    if let url, let dest = saveImageToApp(url: url, name: "my_bg.jpg") {
                        myBgPath = dest.path
                    }
                }
            }
            .sheet(isPresented: $showHerPicker) {
                PhotoPicker { url in
                    if let url, let dest = saveImageToApp(url: url, name: "her_bg.jpg") {
                        herBgPath = dest.path
                    }
                }
            }
        }
    }

    private func saveImageToApp(url: URL, name: String) -> URL? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: ScheduleStore.appGroup
        ) ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dest = container.appendingPathComponent(name)
        do {
            try data.write(to: dest)
            return dest
        } catch {
            return nil
        }
    }
}

struct PhotoPicker: UIViewControllerRepresentable {
    let completion: (URL?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(completion: completion) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let completion: (URL?) -> Void
        init(completion: @escaping (URL?) -> Void) { self.completion = completion }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            let url = info[.imageURL] as? URL
            completion(url)
            picker.dismiss(animated: true)
        }
    }
}
