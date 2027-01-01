import HADashboardUIKit
import SwiftUI

/// The options of a dropdown helper (`ha-input_select-form`): each in a row that moves up or down
/// and is removed after asking, over the field that adds one. The frontend drags the rows and
/// moves them with Alt and the arrow keys; here each has the two moves as buttons.
struct RegistriesHelperOptionsEditor: View {
    @Environment(\.registriesStrings) private var strings
    @Binding var options: [String]
    @State private var newOption = ""
    @State private var removing: Int?

    var body: some View {
        let words = strings.helpers
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Text("\(words.selectOptions):")
                .haTextStyle(.primary)
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                RegistriesHelperOutlinedRow {
                    Text(option)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    iconButton(.arrowUpIcon, label: words.moveUp, isDisabled: index == 0) {
                        move(index, to: index - 1)
                    }
                    iconButton(.arrowDownIcon, label: words.moveDown, isDisabled: index == options.count - 1) {
                        move(index, to: index + 1)
                    }
                    iconButton(.deleteIcon, label: words.selectRemoveOption) {
                        removing = index
                    }
                }
            }
            HStack(alignment: .bottom, spacing: DesignSystem.Spaces.oneAndHalf) {
                HAInput(label: words.selectAddOption, text: $newOption)
                    .onSubmit(add)
                Button(action: add) {
                    HStack(spacing: DesignSystem.Spaces.half) {
                        MaterialDesignIconsImage(icon: .plusIcon, size: 18)
                        Text(words.selectAdd)
                    }
                }
                .buttonStyle(.primaryQuietButton)
            }
        }
        .alert(
            words.selectDeleteTitle,
            isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
            presenting: removing
        ) { index in
            Button(strings.ok, role: .destructive) {
                if options.indices.contains(index) {
                    options.remove(at: index)
                }
            }
            Button(strings.cancel, role: .cancel) {}
        } message: { _ in
            Text(words.selectDeletePrompt)
        }
    }

    private func iconButton(
        _ icon: MaterialDesignIcons,
        label: String,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .haTextStyle(.secondary, unless: isDisabled ? Color.haDisabledText : nil)
                .frame(width: DesignSystem.Spaces.four, height: DesignSystem.Spaces.five)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .accessibilityLabel(label)
    }

    /// `_moveOption`.
    private func move(_ index: Int, to newIndex: Int) {
        guard options.indices.contains(index), options.indices.contains(newIndex) else {
            return
        }
        var moved = options
        moved.insert(moved.remove(at: index), at: newIndex)
        options = moved
    }

    /// `_addOption`: nothing for an empty field.
    private func add() {
        guard !newOption.isEmpty else {
            return
        }
        options += [newOption]
        newOption = ""
    }
}

#Preview {
    RegistriesHelperOptionsEditor(options: .constant(["Home", "Away", "Night"]))
        .padding()
}
