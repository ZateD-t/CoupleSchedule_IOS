import SwiftUI
import UIKit
import WidgetKit
import UniformTypeIdentifiers

struct ContentView: View {
    @AppStorage("onboarded", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var onboarded = false

    @AppStorage("my_name", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var myName = ""

    @AppStorage("her_name", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var herName = ""

    @AppStorage("control_color_index", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var controlColorIndex = 0

    @AppStorage("lesson_color_index", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var lessonColorIndex = 0

    @AppStorage("dark_theme", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var isDarkTheme = true

    @AppStorage("my_bg_path", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var myBgPath = ""

    @AppStorage("her_bg_path", store: UserDefaults(suiteName: ScheduleStore.appGroup))
    private var herBgPath = ""

    @State private var compliment: String = ""
    @State private var lastComplimentIndex = -1
    @State private var currentDayOffset = 0
    @State private var showSettings = false
    @State private var showCompliments = false
    @State private var showImporter = false

    @State private var onboardStep = 1
    @State private var myNameInput = ""
    @State private var herNameInput = ""
    @FocusState private var nameFocused: Bool

    @State private var dragOffset: CGFloat = 0

    private let compliments = [
        "Ты — самая красивая девушка в моём мире 💖",
        "С тобой каждый день становится ярче и теплее ✨",
        "Ты — самая любимая и родная на свете ❤️",
        "Улыбка Зайчика — лучшая награда для меня 🌸",
        "Я скучаю по тебе, даже когда ты просто в другой комнате 🥺",
        "Ты делаешь этот мир добрее и нежнее 🌷",
        "Спасибо, что ты есть в моей жизни 💕",
        "Твои глаза — моё самое любимое место на земле 👀❤️",
        "Ты — умница, красавица и просто чудо 🌟",
        "Мне безумно повезло, что ты — моя 💫",
        "Ты — моя вселенная, мой покой и моя радость 🌌",
        "Каждая минута с тобой — настоящее счастье ⏳💖",
        "Ты — самая нежная и заботливая 🧸",
        "Обожаю твой смех, он лечит всё на свете 🎶",
        "Рядом с тобой я самый счастливый человек 🥰",
        "Ты — моё солнышко, согреваешь меня ☀️",
        "Люблю тебя больше всех вкусняшек на свете 🍓",
        "Ты — моя самая большая драгоценность 🏆❤️",
        "Никогда не уставай быть такой восхитительной 😘",
        "Зайчик, ты сегодня особенно прекрасна 🌹",
        "Хочу прожить с тобой всю жизнь рука об руку 🤝❤️",
        "Ты — мой личный источник вдохновения 💡💕",
        "Даже в самый хмурый день ты — моё солнце 🌤️",
        "Я люблю тебя за каждую мелочь 🥺💗",
        "Ты прекрасна и без макияжа, и с ним 💄✨",
        "С тобой даже тишина звучит как музыка 🎵",
        "Ты — самый родной и близкий мне человек 🫶",
        "Каждый раз влюбляюсь в тебя заново 💘",
        "Зайчик, спасибо за твою любовь и тепло 🐰❤️",
        "Ты делаешь меня лучше просто своим присутствием 🌱",
        "Ты — самая сладкая и милая Зайка на свете 🍬🐰",
        "Ты — самая лучшая девушка во всей вселенной 🌌💖",
        "Ты — моя маленькая принцесса 👑",
        "Ты — самая уютная и тёплая 🧸💗",
        "Ты — самая искренняя и добрая 🌷",
        "Ты — моя самая желанная и любимая 💘",
        "Ты — самая очаровательная и неотразимая 🌸",
        "Ты — самая стильная и красивая 💃✨",
        "Твоя улыбка — самая красивая на свете 😊✨",
        "Ты — моя самая нежная Зайка 🐰🌸"
    ]

    var body: some View {
        ZStack {
            if !onboarded {
                onboardingView
            } else if showCompliments {
                complimentPage
            } else {
                schedulePage
            }
        }
        .onAppear { showRandomCompliment() }
        .sheet(isPresented: $showSettings) { SettingsView() }
    }

    private var onboardingView: some View {
        VStack(spacing: 20) {
            Text(onboardStep == 1 ? "Введите имя парня" : "Введите имя девушки")
                .font(.title.bold())
                .foregroundColor(.white)

            TextField(
                onboardStep == 1 ? "Введите имя парня" : "Введите имя девушки",
                text: onboardStep == 1 ? $myNameInput : $herNameInput
            )
            .textFieldStyle(.roundedBorder)
            .autocorrectionDisabled()
            .focused($nameFocused)
            .padding(.horizontal, 24)

            Button(onboardStep == 1 ? "Далее" : "Готово") {
                nameFocused = false
                if onboardStep == 1 {
                    let name = myNameInput.trimmingCharacters(in: .whitespaces)
                    if !name.isEmpty { onboardStep = 2 }
                } else {
                    let my = myNameInput.trimmingCharacters(in: .whitespaces)
                    let her = herNameInput.trimmingCharacters(in: .whitespaces)
                    if !my.isEmpty && !her.isEmpty {
                        ScheduleStore.shared.setNames(my: my, her: her)
                        ScheduleStore.shared.setOnboarded(true)
                        myName = my
                        herName = her
                        onboarded = true
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                }
            }
            .padding(.horizontal, 32)
            .padding(.vertical, 12)
            .background(Color(red: 1.0, green: 0.25, blue: 0.5))
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea())
    }

    private var schedulePage: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 12) {
                topControls.padding(.horizontal)

                if hasSchedule {
                    panelsView
                        .padding(.horizontal)
                        .offset(x: dragOffset)
                        .opacity(1 - min(abs(dragOffset) / 300, 0.5))
                        .gesture(swipeGesture)
                } else {
                    emptyScheduleView.padding(.horizontal)
                }

                Button(action: { showImporter = true }) {
                    Text("Загрузить расписание из Excel 📄")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(red: 1.0, green: 0.25, blue: 0.5))
                        .cornerRadius(14)
                }
                .padding(.horizontal)
            }
            .padding(.top, 50)
            .background(
                (isDarkTheme
                 ? Color(red: 0.07, green: 0.07, blue: 0.07)
                 : Color(red: 1.0, green: 0.95, blue: 0.97))
                    .ignoresSafeArea()
            )

            Button(action: { showCompliments = true }) {
                Text("💖")
                    .font(.system(size: 26))
                    .frame(width: 56, height: 56)
                    .background(Color(red: 1.0, green: 0.25, blue: 0.5))
                    .clipShape(Circle())
            }
            .padding(.trailing, 20)
            .padding(.bottom, 90)
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [
                UTType(filenameExtension: "xlsx") ?? .data,
                .commaSeparatedText,
                .data
            ]
        ) { result in
            switch result {
            case .success(let url):
                do {
                    let access = url.startAccessingSecurityScopedResource()
                    defer { if access { url.stopAccessingSecurityScopedResource() } }
                    let parsed = try ScheduleParser.parse(url: url)
                    ScheduleStore.shared.save(my: parsed.my, her: parsed.her)
                    WidgetCenter.shared.reloadAllTimelines()
                } catch {
                    print("Ошибка чтения Excel: \(error.localizedDescription)")
                }
            case .failure:
                break
            }
        }
    }

    private var hasSchedule: Bool {
        let store = ScheduleStore.shared
        return !store.loadMy().isEmpty || !store.loadHer().isEmpty
    }

    private var topControls: some View {
        let ctrlColor = ScheduleStore.controlColors[
            controlColorIndex.clamped(to: 0...(ScheduleStore.controlColors.count - 1))
        ]
        let ctrlTextColor: Color = {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            ctrlColor.getRed(&r, green: &g, blue: &b, alpha: &a)
            let lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
            return lum > 0.5 ? .black : .white
        }()

        return HStack(spacing: 6) {
            Button(action: { animateDayChange(-1) }) {
                Text("◀")
                    .font(.headline)
                    .foregroundColor(ctrlTextColor)
                    .padding(10)
                    .background(Color(uiColor: ctrlColor))
                    .cornerRadius(10)
            }

            Button(action: {
                if currentDayOffset != 0 { currentDayOffset = 0 }
            }) {
                Text(dayTitle)
                    .font(.subheadline.bold())
                    .foregroundColor(ctrlTextColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(Color(uiColor: ctrlColor))
                    .cornerRadius(10)
            }

            Button(action: { animateDayChange(1) }) {
                Text("▶")
                    .font(.headline)
                    .foregroundColor(ctrlTextColor)
                    .padding(10)
                    .background(Color(uiColor: ctrlColor))
                    .cornerRadius(10)
            }

            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape.fill")
                    .font(.headline)
                    .foregroundColor(ctrlTextColor)
                    .padding(10)
                    .background(Color(uiColor: ctrlColor))
                    .cornerRadius(10)
            }
        }
    }

    private var panelsView: some View {
        HStack(spacing: 12) {
            panelView(
                title: myName.isEmpty ? "Парень" : myName,
                lessons: myLessons,
                bgPath: myBgPath,
                highlight: myHighlight,
                isNow: myIsNow
            )
            panelView(
                title: herName.isEmpty ? "Девушка" : herName,
                lessons: herLessons,
                bgPath: herBgPath,
                highlight: herHighlight,
                isNow: herIsNow
            )
        }
        .frame(maxHeight: .infinity)
    }

    private var emptyScheduleView: some View {
        VStack {
            Spacer()
            VStack(spacing: 14) {
                Text("🗓️💔").font(.system(size: 44))
                Text("К сожалению сейчас расписание не добавлено(((")
                    .font(.system(size: 18, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(red: 1.0, green: 0.82, blue: 0.86))
                Text("Нажми на кнопку ниже, чтобы загрузить Excel-файл с расписанием 📄\nФон и цвета можно выбрать в настройках ⚙")
                    .font(.system(size: 13))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.16, green: 0.10, blue: 0.14),
                        Color(red: 0.10, green: 0.14, blue: 0.19)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(24)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color(red: 1.0, green: 0.25, blue: 0.5).opacity(0.5), style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
            )
            Spacer()
        }
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { value in
                if abs(value.translation.width) > abs(value.translation.height) {
                    dragOffset = value.translation.width
                }
            }
            .onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) else {
                    withAnimation(.easeInOut(duration: 0.2)) { dragOffset = 0 }
                    return
                }
                let threshold: CGFloat = 80
                if abs(value.translation.width) > threshold {
                    let direction = value.translation.width < 0 ? 1 : -1
                    let width = UIScreen.main.bounds.width
                    withAnimation(.easeInOut(duration: 0.2)) {
                        dragOffset = direction > 0 ? -width : width
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        currentDayOffset += direction
                        dragOffset = direction > 0 ? width : -width
                        withAnimation(.easeInOut(duration: 0.2)) { dragOffset = 0 }
                    }
                } else {
                    withAnimation(.easeInOut(duration: 0.2)) { dragOffset = 0 }
                }
            }
    }

    private func animateDayChange(_ delta: Int) {
        let width = UIScreen.main.bounds.width
        withAnimation(.easeInOut(duration: 0.2)) {
            dragOffset = delta > 0 ? -width : width
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            currentDayOffset += delta
            dragOffset = delta > 0 ? width : -width
            withAnimation(.easeInOut(duration: 0.2)) { dragOffset = 0 }
        }
    }

    private var dayTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM"
        let date = Calendar.current.date(byAdding: .day, value: currentDayOffset, to: Date())!
        let day = ScheduleStore.shared.days[ScheduleStore.shared.todayDayIndex(for: date)]
        return currentDayOffset == 0
            ? "\(day), \(formatter.string(from: date)) • Сегодня"
            : "\(day), \(formatter.string(from: date)) • К текущему дню"
    }

    private var selectedDate: Date {
        Calendar.current.date(byAdding: .day, value: currentDayOffset, to: Date())!
    }

    private var selectedDay: String {
        let store = ScheduleStore.shared
        return store.days[store.todayDayIndex(for: selectedDate)]
    }

    private var weekType: String {
        ScheduleStore.shared.getWeekTypeForOffset(currentDayOffset)
    }

    private var myLessons: [Lesson] {
        let store = ScheduleStore.shared
        let list = store.loadMy()[selectedDay] ?? []
        return store.sortLessons(store.filterForWeek(list, weekType: weekType))
    }

    private var herLessons: [Lesson] {
        let store = ScheduleStore.shared
        let list = store.loadHer()[selectedDay] ?? []
        return store.sortLessons(store.filterForWeek(list, weekType: weekType))
    }

    private var nowMin: Int { ScheduleStore.shared.nowMinutes() }
    private var isToday: Bool { currentDayOffset == 0 }

    private var myHighlight: Int? {
        guard isToday else { return nil }
        return ScheduleStore.shared.findNearestLesson(myLessons, nowMinutes: nowMin).index
    }

    private var myIsNow: Bool {
        guard isToday else { return false }
        return ScheduleStore.shared.findNearestLesson(myLessons, nowMinutes: nowMin).isNow
    }

    private var herHighlight: Int? {
        guard isToday else { return nil }
        return ScheduleStore.shared.findNearestLesson(herLessons, nowMinutes: nowMin).index
    }

    private var herIsNow: Bool {
        guard isToday else { return false }
        return ScheduleStore.shared.findNearestLesson(herLessons, nowMinutes: nowMin).isNow
    }

    private func panelView(
        title: String,
        lessons: [Lesson],
        bgPath: String,
        highlight: Int?,
        isNow: Bool
    ) -> some View {
        let white = lessonColorIndex == 5
        let normalText: Color = white ? Color(red: 0.12, green: 0.12, blue: 0.12) : .white
        let pastText: Color = white ? Color(red: 0.12, green: 0.12, blue: 0.12).opacity(0.6) : Color.white.opacity(0.6)
        let normalBg = Color(uiColor: ScheduleStore.shared.getLessonBgColor())

        return ZStack {
            if let uiImage = UIImage(contentsOfFile: bgPath) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .clipped()
                Color.black.opacity(0.35)
            } else {
                Color(uiColor: ScheduleStore.shared.getPanelColor())
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(8)

                ScrollView {
                    VStack(spacing: 8) {
                        if lessons.isEmpty {
                            Text("Нет пар 🎉")
                                .font(.subheadline)
                                .foregroundColor(normalText)
                                .padding(12)
                                .frame(maxWidth: .infinity)
                                .background(normalBg)
                                .cornerRadius(12)
                        } else {
                            ForEach(Array(lessons.enumerated()), id: \.offset) { index, lesson in
                                let parts = lesson.timeRange.components(separatedBy: CharacterSet(charactersIn: "–-—"))
                                let startMin = ScheduleStore.shared.parseTimeToMinutes(parts.first ?? "")
                                let endMin = parts.count > 1 ? (ScheduleStore.shared.parseTimeToMinutes(parts[1]) ?? startMin) : startMin
                                let isPast = isToday && endMin != nil && nowMin > endMin!
                                let isHighlighted = isToday && highlight == index && !isPast

                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text(lesson.timeRange)
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(isHighlighted ? .white : (isPast ? pastText : normalText))
                                        Spacer()
                                        if isHighlighted {
                                            Text(isNow ? "В процессе" : "Скоро")
                                                .font(.system(size: 9, weight: .bold))
                                                .foregroundColor(Color(red: 0.42, green: 0.13, blue: 0.27))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color(red: 1.0, green: 0.96, blue: 0.62))
                                                .cornerRadius(6)
                                        }
                                    }
                                    Text(lesson.subject)
                                        .font(.system(size: 13, weight: isHighlighted ? .bold : .regular))
                                        .foregroundColor(isHighlighted ? .white : (isPast ? pastText : normalText))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(8)
                                .background(
                                    isHighlighted
                                        ? (isNow
                                            ? AnyShapeStyle(LinearGradient(
                                                colors: [Color(red: 1.0, green: 0.25, blue: 0.5), Color(red: 1.0, green: 0.44, blue: 0.57)],
                                                startPoint: .topLeading, endPoint: .bottomTrailing))
                                            : AnyShapeStyle(LinearGradient(
                                                colors: [Color(red: 0.16, green: 0.71, blue: 0.96), Color(red: 0.31, green: 0.76, blue: 0.97)],
                                                startPoint: .topLeading, endPoint: .bottomTrailing)))
                                        : AnyShapeStyle(normalBg)
                                )
                                .cornerRadius(12)
                                .opacity(isPast ? 0.5 : 1.0)
                            }
                        }
                    }
                }
            }
            .padding(8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .cornerRadius(16)
        .clipped()
    }

    private var complimentPage: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.89, blue: 0.94),
                    Color(red: 0.91, green: 0.85, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ).ignoresSafeArea()

            VStack(spacing: 16) {
                Button(action: { showCompliments = false }) {
                    Text("← Расписание")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color(red: 1.0, green: 0.48, blue: 0.64))
                        .cornerRadius(12)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer()

                VStack(spacing: 14) {
                    Text("💖").font(.system(size: 54))
                    Text(compliment)
                        .font(.system(size: 25, weight: .bold))
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color(red: 0.42, green: 0.13, blue: 0.27))
                        .padding(.horizontal, 22)
                    Text("нажми, чтобы получить ещё комплимент ✨")
                        .font(.system(size: 12))
                        .foregroundColor(Color(red: 0.64, green: 0.34, blue: 0.47))
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.38))
                .cornerRadius(28)
                .padding(.horizontal, 20)
                .onTapGesture { showRandomCompliment() }

                Spacer()
            }
            .padding(.top, 60)
        }
    }

    private func showRandomCompliment() {
        guard !compliments.isEmpty else { return }
        var idx = Int.random(in: 0..<compliments.count)
        if compliments.count > 1 && idx == lastComplimentIndex {
            idx = (idx + 1) % compliments.count
        }
        lastComplimentIndex = idx
        compliment = compliments[idx]
    }
}
