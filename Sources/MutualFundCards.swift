import SwiftUI

// The cards of a fund's page that node 541:10823 adds or redraws (Figma `sub7vIn6sMBlHb4SIWHyek`): the advisor's
// review over the chart, the fund's holdings as a map, its split by company size and by sector as rings, and
// its minimum investments. The chart, the charges, the managers and the fund house are the page's own
// (`MutualFundDetailView`, `FundGrowthChart`, `FundHouseCard`).

/// 541:15098: the advisor's review, 290 tall, on a ground of its own (#ECF1F6 with a soft light). A white card
/// with a tab over its leading end, "Advisor Review", carries what the advisor suggests, what it has cost, and a
/// meter (`FundMeter`); under the card, "by advisory research" over two lines.
///
/// All of it is the frame's, as written: it draws one state, the same for every fund. The round arrow does
/// nothing yet: no frame draws what it opens.
struct FundAdvisorReview: View {
    private static let ground = Color(hex: 0xECF1F6) // Gap: #ECF1F6, the review's ground, is unbound
    private static let light = Color(hex: 0xF3EDF3, opacity: 0.8) // Gap: #F3EDF3 80%, the light on that ground, is unbound
    private static let tabInk = Color(hex: 0x535944) // Gap: #535944, "Advisor Review", is unbound
    private static let cardShadow = Color.black.opacity(0.07) // Gap: black 7%, the white card's shadow, is unbound
    private static let arrowGround = Color.black // Gap: #000000, the round arrow, is unbound

    var body: some View {
        Surface(surface: nil, radius: .radius23, shadow: .token(.shadow1)) {
            ZStack(alignment: .topLeading) {
                Self.ground
                // 541:15099: a soft light, 6 in from the top and the leading side, 39 short of the trailing one
                RoundedRectangle(cornerRadius: 26.659, style: .continuous) // Gap: radius 26.66 has no radius token
                    .fill(Self.light)
                    .padding(.leading, 6) // Gap: 6 from the leading edge, no spacing token
                    .padding(.trailing, 39) // Gap: 39 from the trailing edge, no spacing token
                    .frame(height: 270)
                    .padding(.top, 6) // Gap: 6 from the top, no spacing token
                    .blur(radius: 11.197)
                VStack(spacing: 0) {
                    card
                        .padding(.leading, 10) // Gap: 10 from the leading edge, no spacing token
                        .padding(.trailing, 9) // Gap: 9 from the trailing edge, no spacing token
                        .padding(.top, 12) // Gap: the tab starts 12 down, no spacing token
                    // 541:15127. Gap: Merriweather Medium 12/17 in the frame, which the app does not have; Reckless
                    // Medium 12/17 here, which has no text style
                    GapText("by advisory\nresearch", family: .reckless, medium: true, size: 12, lineHeight: 17, color: ColorScale.contentPrimary)
                        .multilineTextAlignment(.center)
                        .fixedSize()
                        .padding(.top, 10.7) // Gap: 10.7 under the card, no spacing token
                }
            }
            .frame(height: 290, alignment: .top)
        }
        .accessibilityElement(children: .contain)
    }

    /// 541:15100, 541:15101: the white card, 196 tall, and the tab that stands 31 over its leading end, 183 across
    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 541:15106: the tab's mark and words, 17 in and 9 under the tab's top
            HStack(spacing: 3) { // Gap: 3 from the mark to the words, no spacing token
                Image(systemName: "atom")
                    .font(.system(size: 15, weight: .medium)) // ds-lint-ignore: no_hand_set_type
                    .foregroundStyle(Self.tabInk)
                    .frame(width: 19, height: 18)
                    .accessibilityHidden(true)
                // Gap: Merriweather Bold 15/25 in the frame; Reckless Medium 15/25 here, which has no text style
                GapText("Advisor Review", family: .reckless, medium: true, size: 15, lineHeight: 25, color: Self.tabInk)
                    .fixedSize()
                    .accessibilityAddTraits(.isHeader)
            }
            .padding(.leading, 17) // Gap: 17 inside the tab, no spacing token
            .frame(width: 183, height: 31, alignment: .bottomLeading)
            .padding(.bottom, -3) // Gap: the words' line runs 3 into the card, no spacing token
            .zIndex(1)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 3) { // Gap: 3 under the title, no spacing token
                        // 541:15102: H6, on two lines of 233
                        DsText("Start an SIP to increase your exposure to debt funds", variant: .h6, color: .contentPrimary)
                            .frame(width: 233, height: 46, alignment: .topLeading)
                        // 541:15105
                        GapText("Lost Rs49,202 in returns", family: .walsheim, medium: false, size: 15, lineHeight: 21, color: ColorScale.contentTertiary)
                            .fixedSize()
                    }
                    Spacer(minLength: 0)
                    // 541:15103: the round arrow, 30 × 31
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold)) // ds-lint-ignore: no_hand_set_type
                        .foregroundStyle(ColorScale.contentOnColor)
                        .frame(width: 30, height: 31)
                        .background(Circle().fill(Self.arrowGround))
                        .padding(.top, 4) // Gap: the arrow is 4 under the title's top, no spacing token
                        .accessibilityHidden(true)
                }
                // 541:15109
                FundMeter(share: 0.8, label: "Engagement")
                    .padding(.top, 8) // Gap: 8 under what it has cost, no spacing token
            }
            .padding(.horizontal, 17) // Gap: 17 inside the card, no spacing token
            .padding(.top, 17) // Gap: 17 over the title, no spacing token
            .frame(height: 196, alignment: .top)
        }
        .background(alignment: .top) {
            ZStack(alignment: .topLeading) {
                // The tab: rounded at its top, square where it meets the card
                UnevenRoundedRectangle(topLeadingRadius: RadiusToken.radius27.value, topTrailingRadius: RadiusToken.radius27.value, style: .continuous)
                    .fill(ColorScale.surfaceWidget)
                    .frame(width: 183, height: 58)
                RoundedRectangle(cornerRadius: RadiusToken.radius27.value, style: .continuous)
                    .fill(ColorScale.surfaceWidget)
                    .frame(height: 196)
                    .padding(.top, 31) // Gap: the tab stands 31 over the card, no spacing token
            }
            .compositingGroup()
            .shadow(color: Self.cardShadow, radius: 24.25, x: 0, y: 4) // Gap: 0 4 48.5 at 7%, not a Shadow style. ds-lint-ignore: no_raw_shadow
        }
    }
}

/// 541:15109 ("Meter/80"): a share of a hundred as a filled track with a thumb where it ends: the share and what
/// it is of over the track's trailing end, the track 36.6 tall with the thumb standing 8 over it, and the tens
/// from 0% to 100% under it
struct FundMeter: View {
    /// How much of the track is filled, 0 to 1
    var share: Double = 0.8
    var label = "Engagement"

    private static let fillFrom = Color(hex: 0xFFF1CC) // Gap: accent-yellow/50 has no semantic token
    private static let fill = Color(hex: 0xFFE4A7) // Gap: accent-yellow/100 has no semantic token
    private static let thumbEdge = Color(hex: 0xFFD77C) // Gap: #FFD77C, the thumb's edge, is unbound
    private static let thumbLine = Color(hex: 0xFEBD12) // Gap: #FEBD12, the thumb's line, is unbound

    /// Where the thumb's middle is in a track `across` wide: the frame has the 80% thumb 198.5 along its 311
    static func thumb(share: Double, across: CGFloat) -> CGFloat {
        // The frame's own measure for 80%, and in proportion either side of it
        across * CGFloat(min(max(share, 0), 1)) * (198.489 / 311 / 0.8)
    }

    var body: some View {
        VStack(spacing: 5.799) { // Gap: 5.8 between the meter's parts, no spacing token
            // 541:15046: the share and what it is of, 9.4 short of the trailing end
            HStack(alignment: .firstTextBaseline, spacing: 4.014) { // Gap: 4 between the two, no spacing token
                Spacer(minLength: 0)
                // Gap: Outfit Medium 12.04 at 9% tracking in the frame; GT Walsheim Medium here, which has no text style
                GapText("\(Int((share * 100).rounded()))% /", family: .walsheim, medium: true, size: 12.043, lineHeight: 12.935, trackingPercent: 9, color: ColorScale.contentPrimary)
                    .fixedSize()
                // Gap: Outfit Regular 8.48; GT Walsheim Regular here, which has no text style
                GapText(label, family: .walsheim, medium: false, size: 8.475, lineHeight: 12.043, color: ColorScale.contentQuaternary)
                    .fixedSize()
            }
            .padding(.trailing, 9.367) // Gap: 9.4 short of the trailing end, no spacing token
            .padding(.bottom, 3.122) // Gap: 3.1 under the words, no spacing token
            GeometryReader { geo in
                let at = Self.thumb(share: share, across: geo.size.width)
                ZStack(alignment: .bottomLeading) {
                    // 541:15050: the filled part, pale to full, its foot rounded where the thumb is
                    UnevenRoundedRectangle(bottomTrailingRadius: 6.691, style: .continuous) // Gap: radius 6.69 has no radius token
                        .fill(LinearGradient(stops: [.init(color: Self.fillFrom, location: 0), .init(color: Self.fill, location: 0.64), .init(color: Self.fill, location: 1)], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(at - 5.799, 0), height: 36.576)
                    // 541:15054: the rest, the fill going out into the sunken surface
                    UnevenRoundedRectangle(bottomLeadingRadius: 6.691, style: .continuous) // Gap: radius 6.69 has no radius token
                        .fill(LinearGradient(stops: [.init(color: Self.fill, location: 0), .init(color: Self.fill, location: 0.13), .init(color: ColorScale.surfaceSunken2, location: 1)], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(geo.size.width - at - 5.799, 0), height: 36.576)
                        .offset(x: at + 5.799)
                    // 541:15051: the thumb, an arch 11.6 across standing 8 over the track, with a short line in it
                    FundMeterThumb()
                        .stroke(Self.thumbEdge, style: StrokeStyle(lineWidth: 0.669, lineCap: .round)) // Gap: the thumb's edge is 0.67, not the hairline
                        .frame(width: 11.597, height: 14.273)
                        .offset(x: at - 5.799, y: -30.331)
                    Capsule()
                        .fill(Self.thumbLine)
                        .frame(width: 0.892, height: 15.166)
                        .offset(x: at - 0.446, y: -15.723)
                }
                .frame(width: geo.size.width, height: 44.604, alignment: .bottomLeading)
            }
            .frame(height: 44.604)
            // 541:15055: the tens
            HStack(spacing: 0) {
                ForEach(0..<6, id: \.self) { place in
                    if place > 0 { Spacer(minLength: 0) }
                    // Gap: Outfit Regular 6.69; GT Walsheim Regular here, which has no text style
                    GapText("\(place * 20)%", family: .walsheim, medium: false, size: 6.691, lineHeight: 9.367, color: ColorScale.contentQuaternary)
                        .fixedSize()
                }
            }
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label), \(Int((share * 100).rounded())) percent")
    }
}

/// The meter's thumb: an arch, open at its foot
private struct FundMeterThumb: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let round = rect.width / 2
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + round))
        path.addArc(center: CGPoint(x: rect.midX, y: rect.minY + round), radius: round, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return path
    }
}

/// A card of the page with a title and a few words at its leading side and a picture at its trailing side
/// (541:11943, 541:12061, 541:12093), 203 tall: the title 19 in and 17 down, the words in a column 130 across
/// under it, and the picture in the middle of the card's height, `trailing` from its trailing edge
struct FundPictureCard<Picture: View>: View {
    let title: String
    let words: String
    /// How far the picture is from the card's trailing edge
    let trailing: CGFloat
    @ViewBuilder let picture: () -> Picture

    private static var titleInk: Color { Color(hex: 0x212121) } // Gap: #212121, the titles' colour, is unbound

    var body: some View {
        Surface(surface: .surfaceWidget, radius: .radius23) {
            HStack(alignment: .center, spacing: 0) {
                VStack(alignment: .leading, spacing: 3) { // Gap: 3 under the title, no spacing token
                    // Gap: Md 19/27 in the unbound #212121 (H5's own face and line)
                    GapText(title, family: .walsheim, medium: true, size: 19, lineHeight: 27, color: Self.titleInk)
                        .fixedSize()
                        .accessibilityAddTraits(.isHeader)
                    // P5 on its 19 pt line, in the secondary ink
                    GapText(words, family: .walsheim, medium: false, size: 13, lineHeight: 19, color: ColorScale.contentSecondary)
                        .frame(width: 130, alignment: .leading)
                    Spacer(minLength: 0)
                }
                .padding(.leading, 19) // Gap: 19 inside the card, no spacing token
                .padding(.top, 17) // Gap: 17 over the title, no spacing token
                Spacer(minLength: 0)
                picture()
                    .padding(.trailing, trailing)
            }
            .frame(height: 203)
        }
    }
}

/// 541:11947: a fund's holdings as a map, 190 × 169: a cell for each holding, as large as its share of what is
/// shown, the largest first from the leading side, with the company's logo, its short name where there is room,
/// and its share. The frame's is 20 holdings; a fund's largest twenty are mapped.
struct FundHoldingsMap: View {
    let holdings: [MutualFund.Holding]

    static let size = CGSize(width: 190, height: 169)
    private static let shareInk = Color(hex: 0x00A800) // Gap: utility-green/500 has no semantic token
    private static let gapInk = Color(hex: 0x8C8886, opacity: 0.2) // Gap: #8C8886 20%, between the cells, is unbound

    /// Where each of `shares` goes in `room`, the largest first: laid in rows along the room's shorter side, each
    /// row taking holdings while that keeps its cells nearer to square (a squarified map)
    static func cells(for shares: [Double], in room: CGRect) -> [CGRect] {
        let total = shares.reduce(0, +)
        guard total > 0, room.width > 0, room.height > 0 else { return shares.map { _ in .zero } }
        let scale = Double(room.width * room.height) / total
        var areas = shares.map { $0 * scale }
        var cells: [CGRect] = []
        var left = room
        // How far from square the worst cell of a row is, the row laid along a side `side` long
        func worst(_ row: [Double], _ side: Double) -> Double {
            let sum = row.reduce(0, +)
            guard let most = row.max(), let least = row.min(), sum > 0, least > 0 else { return .infinity }
            return max(side * side * most / (sum * sum), sum * sum / (side * side * least))
        }
        while !areas.isEmpty {
            let side = Double(min(left.width, left.height))
            var row = [areas[0]]
            var next = 1
            while next < areas.count, worst(row + [areas[next]], side) <= worst(row, side) {
                row.append(areas[next])
                next += 1
            }
            let sum = row.reduce(0, +)
            let thick = CGFloat(sum / side)
            var along: CGFloat = 0
            for area in row {
                let long = CGFloat(area / sum * side)
                if left.width >= left.height {
                    // A column down the leading side
                    cells.append(CGRect(x: left.minX, y: left.minY + along, width: thick, height: long))
                } else {
                    cells.append(CGRect(x: left.minX + along, y: left.minY, width: long, height: thick))
                }
                along += long
            }
            if left.width >= left.height {
                left = CGRect(x: left.minX + thick, y: left.minY, width: max(left.width - thick, 0), height: left.height)
            } else {
                left = CGRect(x: left.minX, y: left.minY + thick, width: left.width, height: max(left.height - thick, 0))
            }
            areas.removeFirst(row.count)
        }
        return cells
    }

    var body: some View {
        let shown = Array(holdings.sorted { $0.share > $1.share }.prefix(20))
        let cells = Self.cells(for: shown.map(\.share), in: CGRect(origin: .zero, size: Self.size))
        ZStack(alignment: .topLeading) {
            Self.gapInk
            ForEach(Array(shown.enumerated()), id: \.element.id) { place, holding in
                let cell = cells[place]
                cellView(holding, in: cell)
                    .frame(width: max(cell.width - 0.555, 0), height: max(cell.height - 0.555, 0))
                    .background(ColorScale.surfaceWidget)
                    .offset(x: cell.minX + 0.277, y: cell.minY + 0.277)
            }
        }
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: RadiusToken.radius15.value, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: RadiusToken.radius15.value, style: .continuous).strokeBorder(ColorScale.borderSubtle, lineWidth: 0.555)) // Gap: the map's 0.555 edge is not the hairline
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Holdings: " + shown.prefix(5).map { "\($0.short) \(String(format: "%.2f", $0.share)) percent" }.joined(separator: ", "))
    }

    /// A cell: the logo, the short name and the share, in one of the frame's three sizes by the room there is;
    /// the smallest has no name
    @ViewBuilder private func cellView(_ holding: MutualFund.Holding, in cell: CGRect) -> some View {
        let least = min(cell.width, cell.height)
        // The frame's sizes, at the 190 the map is drawn at (its own is 178)
        let tier: (logo: CGFloat, name: CGFloat?, share: CGFloat, gap: CGFloat) = least >= 46 ? (14.2, 5.9, 6.5, 1.8) : least >= 28 ? (10.6, 4.7, 5.3, 1.2) : (8.3, nil, 4.7, 1.2)
        VStack(spacing: tier.gap) {
            Image(holding.logo)
                .resizable()
                .scaledToFit()
                .frame(width: tier.logo * 0.8, height: tier.logo * 0.8)
                .clipShape(RoundedRectangle(cornerRadius: tier.logo * 0.14, style: .continuous)) // Gap: a logo's own small radius
                .frame(width: tier.logo, height: tier.logo)
            if let name = tier.name {
                // Gap: Rg at the map's own small sizes, which have no text style
                GapText(holding.short, family: .walsheim, medium: false, size: name, lineHeight: name * 1.2, color: ColorScale.contentPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 1) // Gap: 1 from the cell's sides, no spacing token
            }
            GapText(String(format: "%.2f%%", holding.share), family: .walsheim, medium: false, size: tier.share, lineHeight: tier.share * 1.2, color: Self.shareInk)
                .fixedSize()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// 433:5344 ("Pie chart"): shares of a whole as a ring, 129 across: up to five parts, the largest first from
/// twelve o'clock, clockwise, with a little room between them. `centre` is what is written in its middle.
struct FundPie: View {
    /// The parts, in any order and of any sum: the five largest are drawn, as shares of those five
    let shares: [Double]
    var centre: (figure: String, under: String)?

    static let side: CGFloat = 129
    /// The ring is between 43 and 61 out from the middle, and its parts are 1.5 degrees apart
    static let ring = (inner: CGFloat(43), outer: CGFloat(61), apart: 1.5)
    /// The parts' colours, in turn. Gap: none of them has a semantic token
    static let inks: [UInt32] = [0x3FD519, 0xCC97D7, 0xFEBD12, 0xFF678F, 0x7B8AA0]

    /// Where each part starts and how far round it goes, in degrees from twelve o'clock: the five largest,
    /// the largest first
    static func parts(_ shares: [Double]) -> [(from: Double, sweep: Double)] {
        let drawn = Array(shares.filter { $0 > 0 }.sorted(by: >).prefix(5))
        let total = drawn.reduce(0, +)
        guard total > 0 else { return [] }
        var from = 0.0
        return drawn.map { share in
            let sweep = share / total * 360
            defer { from += sweep }
            return (from, sweep)
        }
    }

    var body: some View {
        let parts = Self.parts(shares)
        ZStack {
            ForEach(Array(parts.enumerated()), id: \.offset) { place, part in
                FundDial.Band(inner: Self.ring.inner, outer: Self.ring.outer, from: part.from + (parts.count > 1 ? Self.ring.apart / 2 : 0), sweep: max(part.sweep - (parts.count > 1 ? Self.ring.apart : 0), 0.02))
                    .fill(Color(hex: Self.inks[place % Self.inks.count])) // Gap: the ring's colours have no semantic token
            }
            if let centre {
                VStack(spacing: 0) {
                    // Gap: Md 16.43 at 9% tracking, which has no text style
                    GapText(centre.figure, family: .walsheim, medium: true, size: 16.429, lineHeight: 17.646, trackingPercent: 9, color: ColorScale.contentPrimary)
                        .fixedSize()
                    // Gap: Rg 7.91, which has no text style
                    GapText(centre.under, family: .walsheim, medium: false, size: 7.91, lineHeight: 11.561, color: ColorScale.contentSecondary)
                        .fixedSize()
                }
            }
        }
        .frame(width: Self.side, height: Self.side)
        .accessibilityHidden(true)
    }
}

/// 541:10982: "Minimum investments", 317 tall: the least for a first and a second investment in a box, and
/// under "SIP" the least for an SIP in a box of its own
struct FundMinimums: View {
    /// The least for an SIP, as the fund's facts have it ("Rs500")
    let sip: String

    private static var titleInk: Color { Color(hex: 0x212121) } // Gap: #212121, the titles' colour, is unbound
    private static let sipInk = Color(hex: 0xB47E00) // Gap: accent-yellow/500 has no semantic token
    /// The least for an investment that is not an SIP, as the frame writes it for both
    static let lumpSum = "Rs1,000"

    var body: some View {
        Surface(surface: .surfaceWidget, radius: .radius23) {
            VStack(alignment: .leading, spacing: 0) {
                // Gap: Md 19/27 in the unbound #212121 (H5's own face and line)
                GapText("Minimum investments", family: .walsheim, medium: true, size: 19, lineHeight: 27, color: Self.titleInk)
                    .fixedSize()
                    .padding(.leading, 4) // Gap: the title is 4 further in than the boxes, no spacing token
                    .accessibilityAddTraits(.isHeader)
                box {
                    line("Minimum for 1st investment", Self.lumpSum)
                        .frame(height: 57)
                    ColorScale.borderSubtle.frame(height: 1) // Gap: a 1 pt rule, not the hairline
                    line("Minimum for 2nd investment", Self.lumpSum)
                        .frame(height: 58)
                }
                .padding(.top, 17) // Gap: 17 under the title, no spacing token
                // 541:10995: P4 on this page's 21 pt line, in the charges' yellow
                GapText("SIP", family: .walsheim, medium: false, size: 15, lineHeight: 21, color: Self.sipInk)
                    .fixedSize()
                    .padding(.leading, 15) // Gap: 15 inside the boxes' edge, no spacing token
                    .padding(.top, 34) // Gap: 34 under the first box, no spacing token
                box {
                    line("Minimum for SIP", sip)
                        .frame(height: 61)
                }
                .padding(.top, 7) // Gap: 7 under "SIP", no spacing token
            }
            .padding(.horizontal, 15) // Gap: 15 inside the card, no spacing token
            .padding(.top, 17) // Gap: 17 over the title, no spacing token
            .padding(.bottom, 17) // Gap: 17 under the last box, no spacing token
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func box<Lines: View>(@ViewBuilder lines: () -> Lines) -> some View {
        VStack(spacing: 0, content: lines)
            .clipShape(RoundedRectangle(cornerRadius: RadiusToken.radius15.value, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: RadiusToken.radius15.value, style: .continuous).strokeBorder(ColorScale.borderSubtle, lineWidth: 1)) // Gap: a 1 pt edge, not the hairline
    }

    /// 541:10987, 541:10989: what it is the least for, and the least, in Md 21/27, both in the secondary ink
    private func line(_ name: String, _ least: String) -> some View {
        HStack(spacing: 0) {
            GapText(name, family: .walsheim, medium: false, size: 15, lineHeight: 21, color: ColorScale.contentSecondary)
                .lineLimit(1)
            Spacer(minLength: SpacingScale.spaceXs)
            // Gap: Md 21/27 has no text style
            GapText(least, family: .walsheim, medium: true, size: 21, lineHeight: 27, color: ColorScale.contentSecondary)
                .fixedSize()
        }
        .padding(.horizontal, 15) // Gap: 15 inside a box, no spacing token
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 23) { // Gap: 23 between the cards, no spacing token
            FundAdvisorReview()
            FundPictureCard(title: "Market cap split", words: "What the fund holds hybrid fund here in simple paragraph", trailing: 40) {
                FundPie(shares: [66, 24, 10], centre: ("₹4.82L", "Total value"))
            }
            FundMinimums(sip: "Rs500")
        }
        .padding(SpacingScale.spaceMdLg)
    }
}
