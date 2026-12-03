//
//  CDropDown.swift
//  Lookout
//

import SwiftUI

struct CDropDown: View {
    let options: [String]

    @Binding var selection: String?

    // MARK: - Internal State

    @State private var isExpanded: Bool = false

    // MARK: - Callback

    var onSelectionChange: ((String) -> Void)? = nil

    // MARK: - Customization

    var placeholder: String = "Select an option"

    var primaryColor: Color = .primary
    var secondaryColor: Color = .secondary
    var borderColor: Color = .gray.opacity(0.3)
    var backgroundColor: Color = Color(
        uiColor: .systemBackground
    )
    var selectedOptionColor: Color = .gray.opacity(0.1)
    var dividerColor: Color = .gray.opacity(0.2)

    var cornerRadius: CGFloat = 12
    var borderWidth: CGFloat = 1.5

    var horizontalPadding: CGFloat = 16
    var verticalPadding: CGFloat = 14
    var dropdownSpacing: CGFloat = 6
    var maxDropdownHeight: CGFloat = 250
    var chevronSize: CGFloat = 14

    var font: Font = .body
    var isDisabled: Bool = false
    var showDividers: Bool = true

    @ScaledMetric(relativeTo: .body)
    private var optionHeight: CGFloat = 44

    // MARK: - Computed Properties

    private var availableOptions: [String] {
        var seen = Set<String>()

        return options.filter {
            seen.insert($0).inserted
        }
    }

    private var canExpand: Bool {
        !isDisabled && !availableOptions.isEmpty
    }

    private var dropdownHeight: CGFloat {
        min(
            CGFloat(availableOptions.count) * optionHeight,
            maxDropdownHeight
        )
    }

    // MARK: - Body

    var body: some View {
        selectionButton
            .overlay(alignment: .bottom) {
                if isExpanded && canExpand {
                    dropdownMenu
                        .alignmentGuide(.bottom) { dimensions in
                            dimensions[.top] - dropdownSpacing
                        }
                        .transition(
                            .opacity.combined(
                                with: .offset(y: -4)
                            )
                        )
                }
            }
            .zIndex(isExpanded ? 100 : 0)
            .onChange(of: isDisabled) { disabled in
                if disabled {
                    closeDropdown()
                }
            }
            .onChange(of: options) { newOptions in
                if newOptions.isEmpty {
                    closeDropdown()
                }
            }
    }

    // MARK: - Selection Button

    private var selectionButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                isExpanded.toggle()
            }
        } label: {
            HStack(spacing: 12) {
                Text(selection ?? placeholder)
                    .font(font)
                    .foregroundStyle(
                        selection == nil
                        ? secondaryColor
                        : primaryColor
                    )
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                Image(systemName: "chevron.down")
                    .font(
                        .system(
                            size: chevronSize,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(secondaryColor)
                    .rotationEffect(
                        .degrees(isExpanded ? 180 : 0)
                    )
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(backgroundColor)
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(
                        borderColor,
                        lineWidth: borderWidth
                    )
            }
            .contentShape(
                RoundedRectangle(cornerRadius: cornerRadius)
            )
        }
        .buttonStyle(.plain)
        .disabled(!canExpand)
        .opacity(canExpand ? 1 : 0.5)
        .accessibilityLabel(placeholder)
        .accessibilityValue(selection ?? "No selection")
        .accessibilityHint(
            isExpanded
            ? "Closes available options"
            : "Shows available options"
        )
    }

    // MARK: - Dropdown Menu

    private var dropdownMenu: some View {
        ScrollView(.vertical, showsIndicators: true) {
            LazyVStack(spacing: 0) {
                ForEach(availableOptions, id: \.self) { option in
                    optionRow(option)
                }
            }
        }
        .frame(height: dropdownHeight)
        .frame(maxWidth: .infinity)
        .background(backgroundColor)
        .clipShape(
            RoundedRectangle(cornerRadius: cornerRadius)
        )
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(
                    borderColor,
                    lineWidth: borderWidth
                )
                .allowsHitTesting(false)
        }
        .shadow(
            color: .black.opacity(0.1),
            radius: 8,
            x: 0,
            y: 4
        )
    }

    // MARK: - Option Row

    private func optionRow(_ option: String) -> some View {
        Button {
            selectOption(option)
        } label: {
            HStack(spacing: 12) {
                Text(option)
                    .font(font)
                    .foregroundStyle(primaryColor)
                    .lineLimit(1)

                Spacer(minLength: 0)

                if selection == option {
                    Image(systemName: "checkmark")
                        .font(
                            .system(
                                size: 12,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(Color.lookoutAccent)
                }
            }
            .padding(.horizontal, horizontalPadding)
            .frame(height: optionHeight)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                selection == option
                ? selectedOptionColor
                : Color.clear
            )
            .overlay(alignment: .bottom) {
                if showDividers &&
                    option != availableOptions.last {

                    Rectangle()
                        .fill(dividerColor)
                        .frame(height: 1)
                        .padding(.horizontal, horizontalPadding)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            selection == option ? .isSelected : []
        )
    }

    // MARK: - Selection Management

    private func selectOption(_ option: String) {
        let selectionChanged = selection != option

        withAnimation(.easeInOut(duration: 0.2)) {
            selection = option
            isExpanded = false
        }

        if selectionChanged {
            onSelectionChange?(option)
        }
    }

    private func closeDropdown() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isExpanded = false
        }
    }
}

#Preview {
    @Previewable @State var value: String? = ""
    var options = ["one", "two", "three", "four"]
    CDropDown(options: options, selection: $value)
}
