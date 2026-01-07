import SwiftUI
import SwiftData

struct ContentView: View {

    // SwiftData
    @Environment(\.modelContext) private var context
    @Query(sort: \ShiftDayModel.date) private var days: [ShiftDayModel]
    @Query private var patterns: [UserPattern]

    // UI state
    @State private var selectedDay: ShiftDayModel?
    @State private var showAddDay = false
    @State private var preselectedDate: Date? = nil

    @State private var showPatternSettings = false
    @State private var showPatternStartDatePicker = false
    @State private var patternStartDate: Date = Date()
    @State private var showSettings = false

    @State private var currentMonth: Date = Date()
    @State private var currentPattern: [ShiftType] = []

    var body: some View {
        NavigationStack {
            List {
                ForEach(currentMonth.daysInMonth(), id: \.self) { date in
                    calendarRow(for: date)
                }
            }
            .listStyle(.plain)
            .navigationTitle("My Shifts")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {

                    Button {
                        preselectedDate = Date()
                        showAddDay = true
                    } label: {
                        Image(systemName: "plus")
                    }

                    Button {
                        showPatternStartDatePicker = true
                    } label: {
                        Image(systemName: "square.grid.3x2")
                    }

                    Button {
                        showPatternSettings = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }

                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                }
            }
            .onAppear {
                loadPattern()
            }
        }

        // ADD DAY
        .sheet(isPresented: $showAddDay) {
            AddShiftView(preselectedDate: preselectedDate)
                .environment(\.modelContext, context)
        }

        // EDIT DAY
        .sheet(item: $selectedDay) { day in
            EditShiftView(shiftDay: day)
                .environment(\.modelContext, context)
        }

        // PATTERN START DATE
        .sheet(isPresented: $showPatternStartDatePicker) {
            VStack(spacing: 20) {
                DatePicker(
                    "Select Start Date",
                    selection: $patternStartDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)

                Button("Confirm") {
                    insertPattern(startDate: patternStartDate)
                    showPatternStartDatePicker = false
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }

        // PATTERN SETTINGS
        .sheet(isPresented: $showPatternSettings) {
            PatternSettingsView()
                .environment(\.modelContext, context)
        }

        // SETTINGS VIEW
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environment(\.modelContext, context)
        }
    }

    // MARK: - Calendar Row
    @ViewBuilder
    private func calendarRow(for date: Date) -> some View {
        let day = days.first { Calendar.current.isDate($0.date, inSameDayAs: date) }

        HStack {
            Text(date, style: .date)
                .frame(width: 110, alignment: .leading)

            if let day = day {
                VStack(alignment: .leading, spacing: 4) {
                    Text(day.shift.rawValue.capitalized)
                        .fontWeight(.semibold)

                    if !day.note.isEmpty {
                        Text(day.note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedDay = day
                }
                .swipeActions {
                    Button(role: .destructive) {
                        delete(day)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }

                Spacer()
            } else {
                Spacer()

                Button {
                    preselectedDate = date
                    showAddDay = true
                } label: {
                    Image(systemName: "plus")
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Circle().fill(Color.accentColor))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(6)
    }

    // MARK: - Pattern logic
    private func loadPattern() {
        if let pattern = patterns.first {
            currentPattern = pattern.pattern
        }
    }

    private func insertPattern(startDate: Date) {
        guard !currentPattern.isEmpty else { return }

        for i in 0..<currentPattern.count {
            guard let date = Calendar.current.date(byAdding: .day, value: i, to: startDate) else { continue }

            if days.contains(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
                continue
            }

            let newDay = ShiftDayModel(date: date, shift: currentPattern[i], note: "")
            context.insert(newDay)
        }

        try? context.save()
    }

    // MARK: - Delete
    private func delete(_ day: ShiftDayModel) {
        context.delete(day)
        try? context.save()
    }
}
