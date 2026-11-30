import SwiftUI

/// What is under "For you" on a fund's page (Figma `sub7vIn6sMBlHb4SIWHyek` node 274:7041, on the page 274:7001):
/// the advisor's suggestion to switch funds, as one tall card (the fund to sell, the fund to buy in its place and
/// "How to execute?"), and under it three cards of reasons, each a title over three lines with a small drawing.
///
/// Everything is the frame's own, as written: it draws one state, the same for every fund, and so the fund to sell
/// is the frame's (LIC MF Small Cap Fund) whatever fund's page this is, two of the cards of reasons have the same
/// title, and all three have the same lines. "How to execute?" does nothing yet: no frame draws what it opens.
struct FundForYou: View {
    private static let switchInk = Color(hex: 0xB47E00) // Gap: accent-yellow/500 has no semantic token
    private static let switchGround = Color(hex: 0xFEBD12) // Gap: accent-yellow/300 has no semantic token
    private static let downInk = Color(hex: 0xF0453A) // Gap: utility-red/500 has no semantic token
    private static let upInk = Color(hex: 0x3FD519) // Gap: utility-green/400 has no semantic token

    var body: some View {
        VStack(spacing: 23) { // Gap: 23 between the cards, no spacing token
            suggestion
            // 274:7098, 277:7800, 277:7828: the titles as the frame writes them
            FundReasons(title: "Axis Pru Large cap")
            FundReasons(title: "Axis Pru Large cap")
            FundReasons(title: "Tax implications of change")
        }
    }

    /// 277:7633: the card, 760 tall
    private var suggestion: some View {
        Surface(surface: .surfaceWidget, radius: .radius23) {
            VStack(spacing: 0) {
                // 277:7678: two arrows going round, on a yellow round 45 across
                Image(systemName: "repeat")
                    .font(.system(size: 19, weight: .semibold)) // ds-lint-ignore: no_hand_set_type (an SF Symbol's size)
                    .foregroundStyle(ColorScale.contentOnColor)
                    .frame(width: 45, height: 45)
                    .background(Circle().fill(Self.switchGround))
                    .accessibilityHidden(true)
                // 277:7681. Gap: P4 on the 21 pt line this file gives it (the token's line is 23)
                GapText("Switch Fund", family: .walsheim, medium: false, size: 15, lineHeight: 21, color: Self.switchInk)
                    .fixedSize()
                    .padding(.top, SpacingScale.spaceMd)
                // 277:7634, 285 across. Gap: H4 on the 29 pt line this file gives it (the token's line is 35)
                GapText("Fund has underperformed, we suggest changing", family: .walsheim, medium: true, size: 23, lineHeight: 29, color: ColorScale.contentPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: 285)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, SpacingScale.spaceSm)
                // 277:7636
                FundSwitchBox(
                    heading: "Sell your fund", edge: .borderSubtle,
                    logo: "LIC Mutual Fund", rank: "49/50 rank in Small cap", name: "LIC MF Small Cap Fund", large: false,
                    rating: "5.6", filled: 2, tone: .yellow, kind: "Direct • Equity • Small cap",
                    moved: "-0.90%", movedInk: Self.downInk
                )
                .padding(.top, 27) // Gap: 27 under the title, no spacing token
                // 277:7635. Gap: P3 on the 23 pt line this file gives it (the token's line is 25)
                GapText("Your advisor’s recommendation", family: .walsheim, medium: false, size: 17, lineHeight: 23, color: ColorScale.contentPrimary)
                    .fixedSize()
                    .padding(.top, 41) // Gap: 41 under the box, no spacing token
                // 277:7682. Gap: P5 on the 19 pt line this file gives it (the token's line is 21)
                GapText("Matches your risk profile and portfolio goals", family: .walsheim, medium: false, size: 13, lineHeight: 19, color: ColorScale.contentTertiary)
                    .fixedSize()
                    .padding(.top, 3) // Gap: 3 under the line over it, no spacing token
                // 277:7657: the box's edge is the success border
                FundSwitchBox(
                    heading: "Buy new fund", edge: .statusSuccessBorder,
                    logo: "Axis Mutual Fund", rank: "1/50 Best rank in Small cap", name: "Axis Pru Large Cap", large: true,
                    rating: "9.7", filled: 5, tone: .green, kind: "Direct • Equity • Large cap",
                    moved: "18.7%", movedInk: Self.upInk
                )
                .padding(.top, 28) // Gap: 28 under the line over it, no spacing token
                // 277:7824: the pill, 45 tall, with Shadow/3
                Button {
                    Haptics.tap()
                } label: {
                    Surface(surface: .surfaceInverse, shape: .capsule, shadow: .token(.shadow3)) {
                        Stack(direction: .horizontal, gap: .spaceSm, alignment: .center) {
                            DsText("How to execute?", variant: .h6, color: .contentOnColor)
                                .fixedSize()
                            Image("MFRegularChevron")
                                .accessibilityHidden(true)
                        }
                        .padding(.horizontal, SpacingScale.spaceXl)
                        .padding(.vertical, 11) // Gap: 11 over and under the words, no spacing token
                    }
                }
                .buttonStyle(.plain)
                .padding(.top, 19) // Gap: 19 under the box, no spacing token
            }
            .padding(.horizontal, SpacingScale.spaceLg)
            .padding(.top, SpacingScale.spaceXl)
            .padding(.bottom, 26) // Gap: 26 under the pill, no spacing token
            .frame(maxWidth: .infinity)
        }
    }
}

/// One of the suggestion's two boxes (277:7636, 277:7657), 184 tall: a heading over a line, and under it a fund:
/// its house's logo, where it ranks in its kind, its name, its rating and its kind, with how it has moved at the
/// trailing edge. The fund to buy has its name a size up and its words 4 further in, as the frame draws them.
private struct FundSwitchBox: View {
    let heading: String
    let edge: BorderColor
    /// The fund house, by the name the catalogue has its logo under
    let logo: String
    let rank: String
    let name: String
    /// The name is P3 and the words start 66 in (the fund to buy); P4 and 62 in without it
    let large: Bool
    let rating: String
    let filled: Int
    let tone: MutualFundsHomeV2View.Tone
    let kind: String
    let moved: String
    let movedInk: Color

    var body: some View {
        Surface(radius: .radius15, border: edge, shadow: .none) {
            VStack(alignment: .leading, spacing: 0) {
                DsText(heading, variant: .h6, color: .contentSecondary)
                    .fixedSize()
                    .padding(.leading, 16) // Gap: 16 inside the box, no spacing token
                    .frame(height: 56)
                Hairline()
                HStack(alignment: .top, spacing: 0) {
                    FundHouseLogo(name: MutualFundCatalogue.logos[logo] ?? "", side: 51, house: logo)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        // Gap: Reckless Regular 15/21 has no text style
                        GapText(rank, family: .reckless, medium: false, size: 15, lineHeight: 21, color: ColorScale.contentTertiary)
                            .fixedSize()
                        HStack(alignment: .top, spacing: 0) {
                            Group {
                                if large {
                                    // Gap: P3 on the 23 pt line this file gives it (the token's line is 25)
                                    GapText(name, family: .walsheim, medium: false, size: 17, lineHeight: 23, color: ColorScale.contentPrimary)
                                } else {
                                    // Gap: P4 on the 21 pt line this file gives it (the token's line is 23)
                                    GapText(name, family: .walsheim, medium: false, size: 15, lineHeight: 21, color: ColorScale.contentPrimary)
                                }
                            }
                            .lineLimit(1)
                            Spacer(minLength: 0)
                            // Gap: H6 in a colour that is unbound
                            GapText(moved, family: .walsheim, medium: true, size: 17, lineHeight: 23, color: movedInk)
                                .fixedSize()
                        }
                        .padding(.top, 3) // Gap: 3 under the rank, no spacing token
                        FundRatingMark(rating: rating, filled: filled, tone: tone)
                            .padding(.top, 3) // Gap: 3 under the name, no spacing token
                        // Gap: P5 on the 19 pt line this file gives it (the token's line is 21)
                        GapText(kind, family: .walsheim, medium: false, size: 13, lineHeight: 19, color: ColorScale.contentTertiary)
                            .fixedSize()
                            .padding(.top, SpacingScale.spaceXs)
                    }
                    .padding(.leading, large ? SpacingScale.spaceLg : 11) // Gap: 11 from the logo to the words of the fund to sell, no spacing token
                }
                .padding(.horizontal, SpacingScale.spaceLg)
                .padding(.top, SpacingScale.spaceLg)
                Spacer(minLength: 0)
            }
            .frame(height: 184)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(heading): \(name), \(rank), rated \(rating), \(moved)")
    }
}

/// A card of reasons (274:7098), 314 tall: its title over a line, and three lines, each after a small drawing
private struct FundReasons: View {
    let title: String

    private static let titleInk = Color.black.opacity(0.93) // Gap: black 93%, the card's title, is unbound
    private static let lineInk = Color.black // Gap: black, the reasons' ink, is unbound
    private static let rule = Color.black.opacity(0.07) // Gap: black 7%, the line under the title, is unbound
    // Gap: the four bars' colours are unbound
    private static let bars: [(Color, CGFloat)] = [
        (Color(hex: 0xF53B3E), 24), (Color(hex: 0xD56719), 20), (Color(hex: 0xD56719), 20), (Color(hex: 0xFF7C5C), 14), // Gap: unbound
    ]

    var body: some View {
        Surface(surface: .surfaceWidget, radius: .radius23) {
            VStack(alignment: .leading, spacing: 0) {
                // 277:7797. Gap: P3 in the unbound black 93%
                GapText(title, family: .walsheim, medium: false, size: 17, lineHeight: 25, color: Self.titleInk)
                    .lineLimit(1)
                    .padding(.leading, 17) // Gap: 17 inside the card, no spacing token
                    .frame(height: 53)
                    .accessibilityAddTraits(.isHeader)
                // 277:7798: a line 2 thick. Gap: not the hairline
                Self.rule.frame(height: 2)
                VStack(alignment: .leading, spacing: 31) { // Gap: 31 between the reasons, no spacing token
                    reason("High risk for your appetite") {
                        // 277:7761
                        Image("SummaryRiskIcon")
                    }
                    reason("Your goals stretch by 2 years with this fund") {
                        // 277:7769
                        Image("SummaryGoalsIcon")
                    }
                    reason("Fund performance has gone down") {
                        // 277:7754: four bars 7 across, standing on one line
                        HStack(alignment: .bottom, spacing: SpacingScale.spaceXs) {
                            ForEach(Array(Self.bars.enumerated()), id: \.offset) { _, bar in
                                Capsule().fill(bar.0).frame(width: 7, height: bar.1)
                            }
                        }
                        .frame(width: 43, height: 24)
                    }
                }
                .padding(.leading, SpacingScale.spaceXl)
                .padding(.trailing, 18) // Gap: 18 from the card's trailing edge, no spacing token
                .padding(.top, 51) // Gap: 51 under the line, no spacing token
                .padding(.bottom, 41) // Gap: 41 under the last reason, no spacing token
            }
        }
    }

    /// 277:7759: a drawing in a column 45 across, and a line of P3 in black starting 58 in, on as many lines as
    /// it needs
    private func reason<Drawing: View>(_ line: String, @ViewBuilder drawing: () -> Drawing) -> some View {
        HStack(alignment: .center, spacing: SpacingScale.spaceMdLg) {
            drawing()
                .frame(width: 45, alignment: .leading)
                .accessibilityHidden(true)
            // Gap: P3 in black, which is unbound
            GapText(line, family: .walsheim, medium: false, size: 17, lineHeight: 25, color: Self.lineInk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
