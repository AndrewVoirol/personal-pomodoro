import SwiftUI

public struct BreakTaskCardView: View {
    @ObservedObject var timer: TimerManager
    @State private var showingAddTaskSheet: Bool = false
    @State private var newTitle: String = ""
    @State private var newInstruction: String = ""
    @State private var newCategory: BreakCategory = .stretch
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header Row
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "sparkles")
                        .foregroundColor(.orange)
                        .font(.system(size: 13))
                    Text("Break Activity")
                        .font(.system(size: 13, weight: .bold))
                }
                
                Spacer()
                
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        timer.shuffleBreakTask()
                    }
                }) {
                    HStack(spacing: 3) {
                        Image(systemName: "shuffle")
                            .font(.system(size: 10))
                        Text("Shuffle")
                            .font(.system(size: 10, weight: .medium))
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(4)
                }
                .buttonStyle(.plain)
                
                Button(action: { showingAddTaskSheet = true }) {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .semibold))
                        .padding(4)
                        .background(Color.secondary.opacity(0.1))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            
            // Main Task Card
            if let task = timer.activeBreakTask {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        // Category Pill
                        HStack(spacing: 4) {
                            Image(systemName: task.category.iconName)
                                .font(.system(size: 10))
                            Text(task.category.rawValue)
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundColor(task.category.color)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(task.category.color.opacity(0.12))
                        .cornerRadius(4)
                        
                        Spacer()
                        
                        Text("~\(task.estimatedSeconds)s")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    Text(task.title)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text(task.instruction)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    // Task Action Button
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            timer.completeBreakTask()
                        }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: timer.breakTaskCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 13))
                            Text(timer.breakTaskCompleted ? "Completed! Well done." : "Mark Task as Done")
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(
                            timer.breakTaskCompleted ?
                            Color.green.opacity(0.2) :
                            task.category.color.opacity(0.15)
                        )
                        .foregroundColor(timer.breakTaskCompleted ? .green : task.category.color)
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                    .disabled(timer.breakTaskCompleted)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.secondary.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(timer.breakTaskCompleted ? Color.green.opacity(0.4) : Color.secondary.opacity(0.1), lineWidth: 1)
                        )
                )
            }
        }
        .sheet(isPresented: $showingAddTaskSheet) {
            AddBreakTaskSheet(
                isPresented: $showingAddTaskSheet,
                onAdd: { title, instruction, category in
                    timer.addCustomBreakTask(title: title, instruction: instruction, category: category)
                }
            )
        }
    }
}

public struct AddBreakTaskSheet: View {
    @Binding var isPresented: Bool
    var onAdd: (String, String, BreakCategory) -> Void
    
    @State private var title: String = ""
    @State private var instruction: String = ""
    @State private var category: BreakCategory = .stretch
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add Custom Break Task")
                .font(.system(size: 14, weight: .bold))
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Task Title")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                TextField("e.g. Eye Drops & Blink", text: $title)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Instructions")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                TextField("e.g. Apply eye drops and rest with eyes closed.", text: $instruction)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Category")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                Picker("", selection: $category) {
                    ForEach(BreakCategory.allCases) { cat in
                        Text(cat.rawValue).tag(cat)
                    }
                }
                .pickerStyle(.menu)
            }
            
            HStack {
                Button("Cancel") {
                    isPresented = false
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Button("Add Task") {
                    guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                    onAdd(title, instruction, category)
                    isPresented = false
                }
                .buttonStyle(PrimaryAccentButtonStyle(backgroundColor: .orange))
                .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.top, 6)
        }
        .padding(16)
        .frame(width: 280)
    }
}
