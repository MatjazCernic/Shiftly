import SwiftUI
import SwiftData

struct ContentView: View {

    @Environment(\.modelContext) private var context
    @Query(sort: \ShiftDayModel.date) private var days: [ShiftDayModel]
    @Query private var patterns: [UserPattern]

    @State private var selectedDay: ShiftDayModel?
    @State private var showAddDay = false
    @State private var preselectedDate: Date? = nil
    @State private var currentMonth: Date = Date()

    @State private var showPatternStartDatePicker = false
    @State private var patternStartDate: Date = Date()
    @State private var showPatternSettings = false
    @State private var showSettings = false

    @State private var currentPattern: [ShiftType] = []

    var body: some View {
        NavigationStack {
            List {
                ForEach(currentMonth.daysInMonth(), id: \.self) { date in
                    if let day = days.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
                        calendarRow(for: day, date: date)
                    } else {
                        calendarRow(for: nil, date: date)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("My Shifts")
            .onAppear { createDefaultPatternIfNeeded() }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button { preselectedDate = Date(); showAddDay = true } label: { Image(systemName: "plus") }
                    Button { showPatternStartDatePicker = true } label: { Image(systemName: "square.grid.3x2") }
                    Button { showPatternSettings = true } label: { Image(systemName: "slider.horizontal.3") }
                    Button { showSettings = true } label: { Image(systemName: "gear") }
                }
            }
        }
        // AddShiftView sheet
        .sheet(isPresented: $showAddDay) {
            AddShiftView(preselectedDate: preselectedDate)
                .environment(\.modelContext, context)
        }
        // EditShiftView sheet
        .sheet(item: $selectedDay) { day in
            EditShiftView(shiftDay: day)
                .environment(\.modelContext, context)
        }
        // Pattern Start Date sheet
        .sheet(isPresented: $showPatternStartDatePicker) {
            VStack(spacing: 20) {
                DatePicker("Select Start Date", selection: $patternStartDate, displayedComponents: [.date])
                    .datePickerStyle(.compact)
                    .labelsHidden()

                Button("Confirm") {
                    addPattern(startDate: patternStartDate, pattern: currentPattern)
                    showPatternStartDatePicker = false
                }
                .buttonStyle(.borderedProminent)
                .padding(.bottom)
            }
            .padding()
        }
        // PatternSettingsView sheet
        .sheet(isPresented: $showPatternSettings) {
            PatternSettingsView()
                .environment(\.modelContext, context)
        }
        // SettingsView sheet
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environment(\.modelContext, context)
        }
    }

    @ViewBuilder
    private func calendarRow(for day: ShiftDayModel?, date: Date) -> some View {
        HStack {
            Text(date, style: .date).frame(width: 110, alignment: .leading)
            if let day {
                VStack(alignment: .leading, spacing: 4) {
                    Text(day.shift.rawValue.capitalized).fontWeight(.semibold)
                    if !day.note.isEmpty {
                        Text(day.note).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { selectedDay = day }
                Spacer()
            } else {
                Spacer()
                Button {
                    preselectedDate = date
                    showAddDay = true
                } label: {
                    HStack {
                        Spacer()
                        Image(systemName: "plus")
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Circle().fill(Color.accentColor))
                    }
                }
                .buttonStyle(.plain)
                Spacer()
            }
        }
        .padding(8)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(6)
        .ifLet(day) { view, day in
            view.swipeActions(edge: .trailing) {
                Button(role: .destructive) { delete(day: day) } label: { Label("Delete", systemImage: "trash") }
            }
        }
    }

    private func delete(day: ShiftDayModel) { context.delete(day); try? context.save() }

    private func addPattern(startDate: Date, pattern: [ShiftType]) {
        guard !pattern.isEmpty else { return }
        for i in 0..<pattern.count {
            if let date = Calendar.current.date(byAdding: .day, value: i, to: startDate) {
                if days.contains(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) { continue }
                let newDay = ShiftDayModel(date: date, shift: pattern[i], note: "")
                context.insert(newDay)
            }
        }
        try? context.save()
    }

    private func createDefaultPatternIfNeeded() {
        if patterns.isEmpty {
            let defaultPattern = UserPattern(pattern: [.morning, .afternoon, .night, .off, .morning, .afternoon, .night])
            context.insert(defaultPattern)
            try? context.save()
            currentPattern = defaultPattern.pattern
        } else if currentPattern.isEmpty {
            currentPattern = patterns.first!.pattern
        }
    }
    
}

// Optional helper
extension View {
    @ViewBuilder
    func ifLet<T>(_ value: T?, transform: (Self, T) -> some View) -> some View {
        if let value = value { transform(self, value) } else { self }
    }
}

// Date+Helpers.swift
