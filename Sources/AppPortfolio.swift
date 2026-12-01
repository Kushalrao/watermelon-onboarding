import SwiftUI

/// A part of the app that is pushed in over its tabs (`AppRoot`)
enum AppArea {
    /// The mutual funds' homepage, on what is held ("Portfolio") or on everything ("All")
    case mutualFunds(held: Bool)
    /// The fixed deposits' page, on "Your deposits" or on everything
    case fixedDeposits(held: Bool)
}

/// The app's Portfolio tab, which no frame draws: its name, and a card for each kind of thing held, mutual funds
/// and fixed deposits. A tap on a card pushes that kind's own page in over the tabs, on what is held there. The
/// figures on the cards are those pages' own, as their frames write them.
struct AppPortfolioPage: View {
    @Environment(\.openArea) private var openArea

    var body: some View {
        Stack(gap: .space3xl, alignment: .leading) {
            DsText("Portfolio", variant: .h2)
                .accessibilityAddTraits(.isHeader)
            Stack(gap: .spaceLg) {
                // 137:28193: the mutual funds' portfolio writes "12 Funds", Rs3,42,300 and 13.8% up
                HeldCard(art: "HomePlant", artWidth: 196, name: "Mutual funds", count: "12 Funds", worth: "Rs3,42,300", note: "▲ 13.8%", noteUp: true) {
                    openArea(.mutualFunds(held: true))
                }
                // 733:2075: "Your deposits" writes ₹1,292.03 under "Total deposits", over three deposits
                HeldCard(art: "HomeBank", artWidth: 310, name: "Fixed deposits", count: "3 deposits", worth: "₹1,292.03", note: "Total deposits", noteUp: false) {
                    openArea(.fixedDeposits(held: true))
                }
            }
        }
        .padding(.horizontal, SpacingScale.spaceLg)
        .padding(.top, SpacingScale.spaceXs)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(ColorScale.surfaceBase.ignoresSafeArea())
    }
}

/// A card for one kind of thing held: its picture, its name over how many there are, what it comes to over a
/// note, and a chevron. The whole card opens that kind's page.
private struct HeldCard: View {
    /// The card's picture, and how wide it is drawn: each drawing has a different amount of air around its object
    let art: String
    let artWidth: CGFloat
    let name: String
    let count: String
    let worth: String
    let note: String
    /// The note is a gain, in the success ink; a plain note is in the tertiary ink
    let noteUp: Bool
    let onOpen: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            onOpen()
        } label: {
            Surface(surface: .surfaceWidget, radius: .radius23, border: .borderSubtle) {
                Stack(direction: .horizontal, gap: .spaceMd, paddingHorizontal: .spaceLg, paddingVertical: .spaceXl, alignment: .center) {
                    Image(art)
                        .resizable()
                        .scaledToFit()
                        .frame(width: artWidth)
                        .frame(width: 66, height: 66)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    Stack(gap: .space2xs, alignment: .leading) {
                        DsText(name, variant: .h6)
                            .fixedSize()
                        DsText(count, variant: .p4, color: .contentSecondary)
                            .fixedSize()
                    }
                    Spacer(minLength: 0)
                    Stack(gap: .space2xs, alignment: .trailing) {
                        DsText(worth, variant: .h6)
                            .fixedSize()
                        DsText(note, variant: .p5, color: noteUp ? .statusSuccessText : .contentTertiary)
                            .fixedSize()
                    }
                    Image("MFHouseChevron")
                        .padding(.leading, SpacingScale.spaceXs)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name), \(count), \(worth)")
        .accessibilityAddTraits(.isButton)
    }
}

private struct OpenAreaKey: EnvironmentKey {
    static let defaultValue: (AppArea) -> Void = { _ in }
}

private struct HomeAskedKey: EnvironmentKey {
    static let defaultValue = 0
}

extension EnvironmentValues {
    /// Pushes a part of the app in over its tabs (`AppRoot`)
    var openArea: (AppArea) -> Void {
        get { self[OpenAreaKey.self] }
        set { self[OpenAreaKey.self] = newValue }
    }

    /// Counts the times a page over the tabs has asked for the homepage (its home button): the tabs go to their
    /// first when it changes
    var homeAsked: Int {
        get { self[HomeAskedKey.self] }
        set { self[HomeAskedKey.self] = newValue }
    }
}
