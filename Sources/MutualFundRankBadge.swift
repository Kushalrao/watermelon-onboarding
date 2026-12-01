import SwiftUI
import UIKit

/// The fund's rank and score on a fund's page (Figma `sub7vIn6sMBlHb4SIWHyek` node 433:5154, which took the place
/// of the badge of discs, 379:19118), 200 × 218: a watch's dial. A white dial with a minute track round its rim
/// (a tick at every minute, and the minutes in fives in a squared, extended face), ten enamelled hour markers in
/// their own colours on polished frames (none at twelve or at three), "SWISS MADE" in small letters round its
/// foot, and a hole at its middle. On it: the fund's rank, a heavy slab numeral at twelve; its score under that;
/// and round a point a little under the dial's middle, a ring open at the top, white inside a grey edge, with
/// as much of it lime, from its leading end round its foot, as the score is of five.
///
/// The frame makes this of pictures (the dial and the rank's numeral) and vectors (the ring). Here all of it is
/// drawn: every part's place, size and colour is measured off the frame's picture of the dial (1254 px across)
/// and its render of the whole at four times its size, and the rank's "1" is the picture's own outline, traced.
/// The owner asked for the dial's lettering in GT Walsheim Medium: a rank other than 1, the score, "FUND RANK",
/// "SCORE" and "SWISS MADE".
///
/// As the page comes in, the dial comes in as the badge did, a ripple going inwards: the dial, then its markers,
/// then the ring, then the lime going round as the score rolls in, and last the rank, in the system's changing
/// numbers when it is more than the frame's "1". A light tick goes with each, and a firmer one with the rank.
///
/// A tap takes the ripple back to the bare dial and flips it to its other side, "by advisory" (375:17798); a tap
/// there flips it back and ripples in again. A sideways drag that starts inside the markers turns it over with
/// the finger.
///
/// The dial's outer part, its markers and minute track, is the rank, and its ring is the score. A drag round the
/// outer part turns through the ranks, one for every hour gone round (clockwise to the next rank down the list,
/// back to the one before), with a tick at each: the rank at twelve changes, and `onTurn` is told, for the page
/// to show the fund that stands there. The outer part goes round with the finger, the minute track and the
/// markers with it, and on letting go settles on the hour of the rank turned to; past the first or the last rank
/// it gives only a little, and goes back. The rank stays at twelve and the ring and score in their place: a
/// marker that comes round under the rank is not drawn while it is there.
///
/// The dial is shown three ways (`Showing`), and goes from one to another as one thing. The page's two tabs
/// show the first and the last; the middle one was the "For you" tab's, which the page no longer has:
/// - `rank`, under "Market": the dial above.
/// - `score` (454:10539, 218 × 218): the dial zoomed into its ring. The face grows about the
///   ring until its markers and its rank are past the rim and gone, leaving a plain disc; the ring grows to fill
///   that disc, turning as it does so that it is open at its foot; and a finer minute track, with nothing but
///   ticks on it, comes in round the rim. The frame makes the track of a picture of another watch's dial, of
///   which only the rim shows; here it is drawn.
/// - `parts`, under "Research" (454:10528, 364 × 321): the dial tilted back and taken apart, each part under the
///   last: the face with its markers and the rank, the minute track as a ring of ticks, the ring with its lime, a
///   glass disc carrying the score, and a base. The frame has this as one picture; here every part is one of the
///   dial's own, tilted, so that it is the same dial that comes apart. It comes apart in two goes: the whole dial
///   tilts back first, its ring and score still on its face, and then the parts under the face come out from
///   behind it one after the other, each sooner after the last and quicker to its place (`takeApart`).
struct FundRankBadge: View {
    /// What of the dial is shown
    enum Showing: Equatable {
        /// The whole dial: the rank at twelve, the score and its ring
        case rank
        /// Zoomed into the ring: the score alone
        case score
        /// Tilted back and taken apart
        case parts

        /// What the fund page's tabs show: "Market" and "Research", in that order. The page has no tab for
        /// `score` since "For you" was taken off it
        static func under(tab: Int) -> Showing {
            tab == 1 ? .parts : .rank
        }

        /// How tall the dial is, in its 364 across
        var height: CGFloat { self == .parts ? 321 : 218 }
    }

    var rank = "1"
    /// The fund's score, of five
    var score = 3.7
    /// How many ranks there are to turn through
    var ranks = 1
    var showing = Showing.rank
    /// A tap on the whole dial, where the page has something for it to open. Without it, a tap flips the dial
    var onTap: (() -> Void)?
    /// The dial has been turned to another rank
    var onTurn: (Int) -> Void = { _ in }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// How far the dial has come in: 0 nothing, 1 the dial, 2 its markers, 3 the ring, 4 the lime and the score,
    /// 5 the rank
    @State private var stage = 0
    /// How far the coin has turned about its upright, in degrees: half a turn each flip
    @State private var turn: Double = 0
    /// How far the coin is lifted off the page, 0 to 1: most when it is edge on, halfway through a flip
    @State private var lift: CGFloat = 0
    /// A sideways drag is turning the coin: where it was when the drag began
    @State private var dragFrom: Double?
    /// The drag has the coin past edge on, where it would land on its other side
    @State private var pastEdge = false
    /// A tap's ripple back, flip and ripple in are under way, and another tap waits for them
    @State private var busy = false
    /// How many of the rank's digits are in
    @State private var digitsShown = 0
    /// The coin shows its other side, "by advisory"
    @State private var onBack = false
    /// A drag round the outer part is turning through the ranks: the rank it began at, how far round the finger
    /// has gone since, in degrees, where round the dial it was last, and the rank last turned to
    @State private var turnFrom: Int?
    @State private var turnedBy: Double = 0
    @State private var turnLast: Double = 0
    @State private var turnedTo = 0
    /// How far round the outer part has been turned, in degrees, and where it was when the drag began
    @State private var spin: Double = 0
    @State private var spinFrom: Double = 0
    /// Taken apart, how many of the parts under the face are out from it (`FundDial.Places`); none while the dial
    /// is shown any other way, so that it is the tilted dial that the tab first brings
    @State private var apart = 0
    /// Which taking apart is under way, for one left unfinished to stop
    @State private var apartRun = 0

    /// The frame's picture of the dial is 200 × 200, 9 under the top of the frame's 218
    static let side: CGFloat = 200
    private static let headroom: CGFloat = 9
    /// The dial taken apart is 364 across (454:10528): the room the dial has, whichever way it is shown
    static let across: CGFloat = 364

    /// How far the ripple has come, for what is drawn: all of it when the dial is zoomed or apart
    private var reached: Int { showing == .rank ? stage : 5 }
    /// Where the dial's parts are, as it is shown
    private var places: FundDial.Places { FundDial.Places(showing, apart: apart) }

    private static let layerIn = Animation.spring(response: 0.55, dampingFraction: 0.68)
    private static let gaugeIn = Animation.spring(response: 0.8, dampingFraction: 0.86)
    private static let rankIn = Animation.spring(response: 0.5, dampingFraction: 0.82)
    /// How long after one layer the next starts
    private static let beat = 0.11

    var body: some View {
        CoinFaces(angle: turn, front: front, back: back)
            .frame(width: Self.side, height: Self.side)
            .scaleEffect(1 + 0.08 * lift)
            .rotation3DEffect(.degrees(turn), axis: (x: 0, y: 1, z: 0), anchor: UnitPoint(x: FundDial.middle.x / Self.side, y: FundDial.middle.y / Self.side), perspective: 0.45)
            .contentShape(Circle())
            .onTapGesture {
                if let onTap {
                    guard !busy, !onBack, stage == 5 else { return }
                    onTap()
                } else {
                    toss()
                }
            }
            // A sideways drag that starts inside the markers turns the coin over with the finger; a drag up or
            // down there is the page's scroll's
            .background(DialDragAttach(
                begins: { place, way in showing == .rank && !Self.onOuterPart(place) && abs(way.dx) > abs(way.dy) * 1.2 },
                onChanged: { _, across in dragged(across) },
                onEnded: letGo
            ))
            // A drag round the outer part turns through the ranks; one in or out across it is the page's scroll's
            .background(DialDragAttach(
                begins: { place, way in showing == .rank && Self.onOuterPart(place) && Self.goesRound(way, at: place) },
                onChanged: { place, _ in turned(to: place) },
                onEnded: { _, _ in turnLetGo() }
            ))
            // Only the whole dial is tapped, flipped and turned
            .allowsHitTesting(showing == .rank)
            .padding(.top, Self.headroom)
            // The dial's own 200 is at the top of its room; zoomed, it fills the 218, and apart, its parts go
            // down to 321
            .frame(width: Self.across, height: showing.height, alignment: .top)
            .onAppear(perform: comeIn)
            .onAppear {
                // A page that opens with the dial apart has all of it out
                if showing == .parts { apart = 4 }
            }
            .onChange(of: showing) {
                // Apart: the dial has tilted back, and its parts come out from under it; any other way, they are
                // back in it
                apartRun += 1
                if showing == .parts { takeApart() } else { apart = 0 }
            }
            .onChange(of: showing) {
                // Zoomed or apart, it is the dial's own side that is shown: a coin left on its other side is
                // turned back, with all of the dial in
                guard showing != .rank, onBack || stage < 5 else { return }
                onBack = false
                busy = false
                dragFrom = nil
                turn = (turn / 360).rounded() * 360
                lift = 0
                stage = 5
                digitsShown = rank.count
            }
            .onChange(of: rank) {
                // Turned to another rank while the dial is in: all of its digits are
                if stage == 5 { digitsShown = rank.count }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(onBack ? "By advisory" : showing == .score ? "Fund score \(String(format: "%.1f", score)) of 5" : "Fund rank \(rank) of \(ranks), score \(String(format: "%.1f", score)) of 5")
            .accessibilityAddTraits(showing == .rank ? .isButton : [])
            .accessibilityHint(showing == .rank ? (onTap == nil ? "Flips the dial." : "Opens the fund's rank and review.") + " Swipe up or down for the next or the last rank" : "")
            .accessibilityAdjustableAction { way in
                guard let now = Int(rank) else { return }
                let next = min(max(now + (way == .increment ? 1 : -1), 1), max(ranks, 1))
                guard next != now else { return }
                onTurn(next)
                withAnimation(Self.detent) { spin += Double(next - now) * Self.turnStep }
            }
    }

    /// 375:17798: the coin's other side, 188 across: a disc of #E5D3CD inside a rim of #CABFBB 3 thick, a disc of
    /// #DCD5D4 162 across on it with a faint shadow, and "by advisory" over two lines in the middle. It is a
    /// hair smaller than the dial (190); the coin changes size while it is edge on, where it cannot be seen.
    private var back: some View {
        ZStack {
            Self.backGround
            Self.backDisc
                .clipShape(Circle())
                .frame(width: 162, height: 162)
                .shadow(color: Color.black.opacity(0.05), radius: 50, x: 0, y: 4) // Gap: the frame's 0 4 100 at 5% inside the coin. ds-lint-ignore: no_raw_shadow
            // Gap: Merriweather Medium 27 in the frame, which the app does not have; Reckless Medium 27 on its
            // 34 pt line here, which has no text style
            GapText("by\nadvisory", family: .reckless, medium: true, size: 27, lineHeight: 34, color: Self.backInk)
                .multilineTextAlignment(.center)
                .fixedSize()
                .offset(x: 0.5)
        }
        .frame(width: 188, height: 188)
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(Self.backRim, lineWidth: 3)) // Gap: the rim is 3 thick, not the hairline
        .position(FundDial.middle)
    }

    private static let backGround = Color(hex: 0xE5D3CD) // Gap: #E5D3CD, the coin's back, is unbound
    private static let backDisc = Color(hex: 0xDCD5D4) // Gap: #DCD5D4, the disc on the coin's back, is unbound
    private static let backRim = Color(hex: 0xCABFBB) // Gap: #CABFBB, the back's rim, is unbound
    private static let backInk = Color(hex: 0x5C5755) // Gap: #5C5755, "by advisory", is unbound

    // MARK: The dial's side

    /// The dial, its markers, the ring with its lime, the score and the rank, each in once the ripple has
    /// reached it, and each where the way the dial is shown has it (`FundDial.Places`). Under them are the parts
    /// only the other two ways show: the base and the glass disc of the dial taken apart, and the finer minute
    /// track of the dial zoomed.
    private var front: some View {
        let at = places
        let middle = UnitPoint(x: FundDial.middle.x / Self.side, y: FundDial.middle.y / Self.side)
        return ZStack(alignment: .topLeading) {
            // The base, and the hole in it
            FundDial.Slab(radius: FundDial.base.radius, squash: at.base.squash, wall: at.base.wall, top: FundDial.Ink.base, hole: FundDial.base.hole)
                .scaleEffect(at.base.scale)
                .opacity(at.base.shown)
                .position(at.base.middle)
            // The glass disc the score is on
            FundDial.Slab(radius: FundDial.glass.radius, squash: at.glass.squash, wall: at.glass.wall, top: FundDial.Ink.glass, hole: nil)
                .scaleEffect(at.glass.scale)
                .opacity(at.glass.shown)
                .position(at.glass.middle)
            // The finer minute track: whole round the zoomed dial, and a ring of ticks, seen at its sides, in
            // the dial taken apart
            FundDial.Rim(ground: at.rimGround, sides: at.rimSides)
                .scaleEffect(x: at.rim.scale, y: at.rim.scale * at.rim.squash)
                .opacity(at.rim.shown)
                .position(at.rim.middle)
            // The plain disc the zoomed dial's ring is on, which is the face's own white under the face
            Ellipse()
                .fill(FundDial.Ink.disc)
                .frame(width: at.disc.width, height: at.disc.height)
                // 437:7894: the whole dial casts a soft shadow on the page
                .shadow(color: FundDial.Ink.dialShadow.opacity(at.faceShade), radius: 4, x: 0, y: 2) // Gap: the dial's 0 2 8 at 9%, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                .opacity(at.discShown)
                .modifier(Layer(shown: reached > 0))
                .position(at.disc.middle)
            // 541:11226, 541:11237: the line round the whole dial, and "FUND RANK" in its opening over the top
            FundDial.Bezel()
                .opacity(at.words)
                .modifier(Layer(shown: reached > 0))
                .position(x: Self.side / 2, y: Self.side / 2)
            // The face's edge, once it is tilted
            FundDial.Slab(radius: FundDial.radius, squash: at.face.squash, wall: at.faceWall, top: FundDial.Ink.dial, hole: nil)
                .scaleEffect(at.face.scale)
                .opacity(at.faceWall > 0.01 ? at.face.shown : 0)
                .position(at.face.middle)
            // The outer part, which goes round with a turn: the face as it is printed, and the markers, which
            // keep their light from the same side as they go; and the rank at twelve
            ZStack(alignment: .topLeading) {
                FundDial.Face(lettering: 1 - at.footCovered)
                    .rotationEffect(.degrees(spin), anchor: middle)
                    .modifier(Layer(shown: reached > 0))
                // 437:7894: the shade inside the dial's top edge, which stays at the top as the dial is turned
                FundDial.TopShade()
                    .opacity(at.faceShade)
                    .modifier(Layer(shown: reached > 0))
                // The enamelled hour markers (`FundDial.Markers`) are not drawn: the owner asked for the dial without
                // its coloured patches, the ring's lime its only colour
                // 541:11238: "SCORE" over the score, which comes with it and keeps its place as the dial is turned
                FundDial.ArcWord(word: FundDial.scoreWord.letters, at: FundDial.scoreWord.at, about: FundDial.scoreWord.about, out: FundDial.scoreWord.out, tall: FundDial.scoreWord.tall, face: FundDial.scoreWordFace)
                    .opacity(reached > 3 ? at.words : 0)
                rankView
            }
            .frame(width: Self.side, height: Self.side)
            // Zoomed, it grows about the ring until it is past the disc and gone
            .scaleEffect(at.faceZoom, anchor: UnitPoint(x: FundDial.ringMiddle.x / Self.side, y: FundDial.ringMiddle.y / Self.side))
            .opacity(at.face.shown)
            .scaleEffect(x: at.face.scale, y: at.face.scale * at.face.squash, anchor: middle)
            .position(x: Self.side / 2 + at.face.middle.x - FundDial.middle.x, y: Self.side / 2 + at.face.middle.y - FundDial.middle.y)
            .mask {
                Ellipse()
                    .frame(width: at.faceWindow.width, height: at.faceWindow.height)
                    .position(at.faceWindow.middle)
            }
            ring(at)
                .modifier(Layer(shown: reached > 2))
            scoreView(at)
        }
        .frame(width: Self.side, height: Self.side)
    }

    /// How long the dial is given to tilt back before its first part comes out, how long after that the next
    /// comes, and how much sooner each one after it does: each part is out quicker than the last
    private static let tiltTime = 0.46
    private static let partGap = 0.24
    private static let partQuickens = 0.7

    /// The dial is tilting back (the tab's own motion); once it has, the parts under its face come out one after
    /// the other, the ring of ticks, the ring, the glass disc with the score and the base, each sooner after the
    /// last and quicker to its place, with a tick that grows firmer
    private func takeApart() {
        let run = apartRun
        if reduceMotion {
            apart = 4
            return
        }
        Haptics.prepare()
        var at = Self.tiltTime, gap = Self.partGap
        for part in 1...4 {
            let quick = pow(Self.partQuickens, Double(part - 1))
            DispatchQueue.main.asyncAfter(deadline: .now() + at) {
                guard run == apartRun else { return }
                Haptics.beat(strength: 0.3 + 0.15 * Double(part))
                withAnimation(.spring(response: 0.3 + 0.26 * quick, dampingFraction: 0.76)) { apart = part }
            }
            at += gap
            gap *= Self.partQuickens
        }
    }

    /// A layer of the dial coming in: from a little small, about the dial's middle
    private struct Layer: ViewModifier {
        let shown: Bool

        func body(content: Content) -> some View {
            content
                .scaleEffect(shown ? 1 : 0.84, anchor: UnitPoint(x: FundDial.middle.x / FundRankBadge.side, y: FundDial.middle.y / FundRankBadge.side))
                .opacity(shown ? 1 : 0)
        }
    }

    /// 433:5160, 433:5161: the ring, white inside its grey edge and casting a shadow on the dial, and the lime in
    /// it, as much of the ring as the score is of five, which goes round as the score comes in. Zoomed
    /// (454:10542, 454:10543) it is wider and open at its foot, with the same share of it lime.
    private func ring(_ at: FundDial.Places) -> some View {
        let its = at.ring
        // The lime goes from the ring's leading end as far as the score has it; with none of it in yet, it is
        // at that end
        let lime = reached > 3 ? FundDial.limeSweep(score: score) : 0
        return ZStack {
            if FundDial.glowingRing {
                FundDial.GlowRing(
                    inner: its.inner, outer: its.outer, from: its.from, sweep: its.sweep, edgeTurn: its.edgeTurn,
                    limeInner: its.limeInner, limeOuter: its.limeOuter, limeAt: its.limeAt, growsBack: its.limeGrowsBack,
                    lime: lime, shadow: its.shadow
                )
            } else {
                // The ring in its edge's grey, casting its shadow, and the white inside the edge
                FundDial.Band(inner: its.inner, outer: its.outer, from: its.from, sweep: its.sweep)
                    .fill(FundDial.Ink.ringEdge)
                    .shadow(color: FundDial.Ink.ringShadow.opacity(its.shadow / 0.25), radius: 2, x: 0, y: 4) // Gap: the ring's 0 4 4 at 25%, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                FundDial.Band(inner: its.inner + FundDial.ringEdge, outer: its.outer - FundDial.ringEdge, from: its.from + its.edgeTurn, sweep: its.sweep - its.edgeTurn * 2)
                    .fill(FundDial.Ink.ring)
                FundDial.Band(inner: its.limeInner, outer: its.limeOuter, from: its.limeFrom(lime), sweep: lime)
                    .fill(FundDial.Ink.lime)
            }
        }
        .frame(width: Self.side, height: Self.side)
        .scaleEffect(x: its.place.scale, y: its.place.scale * its.place.squash)
        .position(its.place.middle)
    }

    /// 433:5159: the score, which rolls in from nothing as the lime goes round
    private func scoreView(_ at: FundDial.Places) -> some View {
        // Gap: in the rank's face, as the owner asked, its figures as tall as the frame's (14.2); no text style
        Text(verbatim: String(format: "%.1f", reached > 3 ? score : 0)) // ds-lint-ignore: no_raw_text
            .font(.custom(FundDial.rankFace, fixedSize: FundDial.scoreSize)) // ds-lint-ignore: no_hand_set_type
            .foregroundStyle(ColorScale.contentPrimary)
            .contentTransition(.numericText(value: reached > 3 ? score : 0))
            .fixedSize()
            .opacity(reached > 3 ? at.score.shown : 0)
            // Zoomed, it is gone before the ring has grown under it, and back once the ring is small again
            .animation(showing == .score ? .easeOut(duration: 0.14) : .easeOut(duration: 0.3).delay(0.2), value: showing == .score)
            // Zoomed, it goes out with the face; apart, it is on the glass disc
            .scaleEffect(x: at.score.scale, y: at.score.scale * at.score.squash)
            .position(at.score.middle)
    }

    /// 433:5158: the rank. The frame's "1" is its picture's own outline; any other rank is in the system's
    /// changing numbers (`numericText`), its digits coming one after the other as digits typed in do.
    private var rankView: some View {
        Group {
            if rank == "1" {
                FundDial.One()
                    .fill(FundDial.Ink.rank)
                    .frame(width: FundDial.rankSize.width, height: FundDial.rankSize.height)
                    // In with the ripple's last step, rising a little into its place
                    .scaleEffect(reached > 4 ? 1 : 0.7)
                    .offset(y: reached > 4 ? 0 : 10)
                    .opacity(reached > 4 ? 1 : 0)
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
            } else {
                // Gap: GT Walsheim Medium at `FundDial.rankSize`, its figures as tall as the frame's numeral (32.4),
                // which has no text style
                Text(verbatim: String(rank.prefix(showing == .rank ? digitsShown : rank.count))) // ds-lint-ignore: no_raw_text
                    .font(.custom(FundDial.rankFace, fixedSize: FundDial.rankSize(rank))) // ds-lint-ignore: no_hand_set_type
                    .foregroundStyle(FundDial.Ink.rank)
                    .contentTransition(.numericText(value: Double(Int(rank) ?? 0)))
                    .fixedSize()
                    .frame(height: FundDial.rankSize.height)
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }
        }
        .position(FundDial.rankMiddle)
    }

    /// The rank's digits in, one after the other
    private func showDigits() {
        if reduceMotion {
            digitsShown = rank.count
            return
        }
        for place in 0..<rank.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.digitLag * Double(place)) {
                guard stage == 5 else { return }
                if place > 0 { Haptics.tabInner() }
                withAnimation(Self.rankIn) { digitsShown = place + 1 }
            }
        }
    }

    /// How long after one digit of the rank the next comes
    private static let digitLag = 0.28

    private func comeIn() {
        guard stage == 0 else { return }
        if reduceMotion {
            stage = 5
            digitsShown = rank.count
            return
        }
        Haptics.prepare()
        // The page's push is under way; the ripple starts as it lands
        ripple(from: 0, after: 0.3)
    }

    /// The layers from `first` in, each in turn, and then the rank; the last of it is done `ripple(from:after:)`'s
    /// return in seconds after it starts
    @discardableResult
    private func ripple(from first: Int, after start: Double) -> Double {
        for place in first..<4 {
            DispatchQueue.main.asyncAfter(deadline: .now() + start + Self.beat * Double(place - first)) {
                Haptics.beat(strength: 0.25 * Double(place + 1))
                // The lime takes its time going round
                withAnimation(place == 3 ? Self.gaugeIn : Self.layerIn) { stage = place + 1 }
            }
        }
        let rankAt = start + Self.beat * Double(4 - first) + 0.12
        DispatchQueue.main.asyncAfter(deadline: .now() + rankAt) {
            Haptics.lift()
            withAnimation(Self.rankIn) { stage = 5 }
            showDigits()
        }
        return rankAt + 0.5
    }

    /// A tap on the dial: the ripple goes back (the rank, then the lime and the score, the ring and the markers,
    /// until only the bare dial is left, a coin), and the coin flips over to its other side, "by advisory". A tap
    /// on that side flips it back, and once it lands the ripple comes in again.
    private func toss() {
        guard !busy, onBack || stage == 5 else { return }
        busy = true
        Haptics.prepare()
        Haptics.tap()
        if reduceMotion {
            // No turn: the side changes in place
            onBack.toggle()
            turn += 180
            busy = false
            return
        }
        if onBack {
            // Over to the dial's side, and the ripple in once it lands
            flipOver()
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.flipTime) {
                Haptics.settle()
                onBack = false
                let done = ripple(from: 1, after: 0.02)
                DispatchQueue.main.asyncAfter(deadline: .now() + done) { busy = false }
            }
            return
        }
        // Back: the rank, then the lime, the ring and the markers, as the ripple came in but the other way
        let back = 0.08
        rippleBack(every: back)
        // The flip, once the dial is bare
        let flipAt = back * 4 + 0.12
        DispatchQueue.main.asyncAfter(deadline: .now() + flipAt) { flipOver() }
        DispatchQueue.main.asyncAfter(deadline: .now() + flipAt + Self.flipTime) {
            Haptics.settle()
            onBack = true
            busy = false
        }
    }

    /// The coin turns half a turn about its upright, lifting a little as it goes
    private func flipOver() {
        Haptics.expand()
        withAnimation(Self.flip) { turn += 180 }
        withAnimation(.easeOut(duration: Self.flipTime / 2)) { lift = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.flipTime / 2) {
            withAnimation(.easeIn(duration: Self.flipTime / 2)) { lift = 0 }
        }
    }

    // MARK: Turned through the ranks

    /// The outer part, where a drag turns through the ranks: from just outside the ring to a little past the
    /// dial's edge, for a finger
    private static let outerPart: ClosedRange<CGFloat> = 56...108
    /// How far round the finger goes for one rank: an hour
    private static let turnStep = 30.0

    /// A place on the dial's 200 × 200 is on its outer part
    static func onOuterPart(_ place: CGPoint) -> Bool {
        outerPart.contains(hypot(place.x - FundDial.middle.x, place.y - FundDial.middle.y))
    }

    /// The finger, there, is going round the dial more than in or out across it
    static func goesRound(_ way: CGVector, at place: CGPoint) -> Bool {
        let out = CGVector(dx: place.x - FundDial.middle.x, dy: place.y - FundDial.middle.y)
        let far = max(hypot(out.dx, out.dy), 1)
        let across = abs(way.dx * out.dx + way.dy * out.dy) / far
        let round = abs(way.dx * out.dy - way.dy * out.dx) / far
        return round > across * 0.8
    }

    /// How far round the dial a place is, in degrees from the top, clockwise
    static func round(_ place: CGPoint) -> Double {
        Double(atan2(place.x - FundDial.middle.x, -(place.y - FundDial.middle.y))) * 180 / .pi
    }

    /// The rank a turn of `degrees` from `rank` comes to, among `ranks`: one for every hour, and no further than
    /// the first or the last
    static func rank(from rank: Int, turnedBy degrees: Double, of ranks: Int) -> Int {
        min(max(rank + Int((degrees / turnStep).rounded()), 1), max(ranks, 1))
    }

    /// How far the outer part goes for a turn of `degrees` from `rank`: with the finger between the first rank
    /// and the last, and only a fifth as far past either
    static func resisted(_ degrees: Double, from rank: Int, of ranks: Int) -> Double {
        let low = Double(1 - rank) * turnStep, high = Double(max(ranks, 1) - rank) * turnStep
        if degrees < low { return low + (degrees - low) * 0.2 }
        if degrees > high { return high + (degrees - high) * 0.2 }
        return degrees
    }

    private static let detent = Animation.spring(response: 0.36, dampingFraction: 0.72)

    /// The finger is at `place` in a drag round the outer part: the outer part goes round with it, and the dial
    /// is turned to the rank that far round from where the drag began, with a tick as each rank goes by
    private func turned(to place: CGPoint) {
        let now = Self.round(place)
        guard let from = turnFrom else {
            guard !busy, !onBack, stage == 5, let rank = Int(rank) else { return }
            turnFrom = rank
            turnedTo = rank
            turnedBy = 0
            turnLast = now
            spinFrom = spin
            Haptics.prepare()
            return
        }
        // The shorter way round from where the finger last was
        var moved = now - turnLast
        if moved > 180 { moved -= 360 } else if moved < -180 { moved += 360 }
        turnedBy += moved
        turnLast = now
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) { spin = spinFrom + Self.resisted(turnedBy, from: from, of: ranks) }
        let rank = Self.rank(from: from, turnedBy: turnedBy, of: ranks)
        guard rank != turnedTo else { return }
        turnedTo = rank
        Haptics.tabInner()
        onTurn(rank)
    }

    /// The drag round the outer part let go: it settles on the hour of the rank it was turned to
    private func turnLetGo() {
        guard let from = turnFrom else { return }
        turnFrom = nil
        Haptics.settle()
        withAnimation(Self.detent) { spin = spinFrom + Double(turnedTo - from) * Self.turnStep }
    }

    // MARK: Dragged over

    /// How far a drag goes for half a turn: the coin's width
    private static let dragHalfTurn: CGFloat = 190

    /// A sideways drag on the coin, `dx` from where it began: the coin turns with the finger, half a turn for the
    /// coin's width, either way, and no further than its other side. On the dial's side the ripple goes back as
    /// the drag begins, so that it is the bare dial that turns.
    private func dragged(_ dx: CGFloat) {
        if dragFrom == nil {
            guard !busy, onBack || stage == 5 else { return }
            busy = true
            dragFrom = turn
            pastEdge = false
            Haptics.prepare()
            Haptics.tap()
            if !onBack { rippleBack(every: 0.04) }
        }
        guard let from = dragFrom else { return }
        let share = Double(max(-1, min(1, dx / Self.dragHalfTurn)))
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) {
            turn = from + 180 * share
            lift = CGFloat(sin(abs(share) * .pi))
        }
        // A tick as the coin goes past edge on, either way
        let past = abs(share) > 0.5
        if past != pastEdge {
            pastEdge = past
            Haptics.tabInner()
        }
    }

    /// The drag let go, `velocity` in points a second: past edge on (or flicked on far enough) the coin lands on
    /// its other side; short of it, it goes back. On the dial's side, the ripple comes in again once it lands.
    private func letGo(_ dx: CGFloat, _ velocity: CGFloat) {
        guard let from = dragFrom else { return }
        dragFrom = nil
        let share = (turn - from) / 180
        let thrown = share + Double(velocity / Self.dragHalfTurn) * 0.18
        let over = abs(thrown) >= 0.5
        let target = over ? from + (thrown > 0 ? 180 : -180) : from
        let landsOnBack = over ? !onBack : onBack
        withAnimation(Self.dragLand) {
            turn = target
            lift = 0
        } completion: {
            Haptics.settle()
            onBack = landsOnBack
            if landsOnBack {
                busy = false
            } else {
                let done = ripple(from: 1, after: 0.02)
                DispatchQueue.main.asyncAfter(deadline: .now() + done) { busy = false }
            }
        }
    }

    /// The ripple back: the rank, then the lime and the score, the ring, and the markers, `every` seconds apart
    private func rippleBack(every: Double) {
        for (step, left) in [4, 3, 2, 1].enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + every * Double(step)) {
                if step > 0 { Haptics.beat(strength: 0.25 * Double(left + 1)) }
                withAnimation(Self.rippleBack) {
                    stage = left
                    // The rank's digits roll out together as the ripple starts back
                    digitsShown = 0
                }
            }
        }
    }

    private static let dragLand = Animation.spring(response: 0.45, dampingFraction: 0.82)

    private static let rippleBack = Animation.spring(response: 0.32, dampingFraction: 0.9)
    private static let flipTime = 0.75
    private static let flip = Animation.timingCurve(0.45, 0, 0.25, 1, duration: flipTime)
}

// MARK: - The dial, drawn

/// The dial's parts and where they are in its 200 × 200, all measured off the frame: the picture of the dial
/// (433:5157, 1254 px across, the dial 1190 of them, so 94.9 here) and the render of the whole frame at four times
/// its size.
enum FundDial {
    /// The dial's middle, where its hole is: the picture's is a little off the middle of its 200
    static let middle = CGPoint(x: 99.6, y: 98.5)
    /// How far out the dial goes
    static let radius: CGFloat = 94.9
    /// A hundredth of the dial's radius, which the picture's measures are in
    static let unit: CGFloat = radius / 100

    // The minute track
    /// A tick: 6.3 hundredths long, from 90.3 out (a hundredth further at the top), 0.6 thick
    static let tick = (inner: 90.3 * unit, long: 6.3 * unit, width: CGFloat(0.6))
    /// Where the picture's ticks are, in degrees round from the top: four between one numeral and the next, not
    /// quite evenly, and further from the "60", which is wide, than a minute's six degrees
    static let ticks: [Double] = [
        9.0, 14.9, 20.6, 26.3, 38.1, 43.7, 49.4, 55.2, 67.2, 72.9, 78.6, 84.3, 96.1, 101.9, 107.8, 113.7,
        125.6, 131.3, 136.9, 142.5, 155.4, 161.1, 166.9, 172.7, 187.1, 192.9, 198.7, 204.4, 217.4, 223.0, 228.6, 234.3,
        246.5, 252.4, 258.2, 264.0, 275.7, 281.6, 287.3, 293.1, 305.0, 310.8, 316.5, 322.1, 334.0, 339.7, 345.5, 351.4,
    ]
    /// The minutes' numerals: 6.05 hundredths tall, a line of 0.8, their middles 93.55 out and a little further
    /// at the top than at the foot
    static let numeral = (height: 6.05 * unit, wide: 6.3 * unit, one: 2.3 * unit, gap: 1.45 * unit, line: CGFloat(0.8), out: 93.55 * unit, lean: 0.65 * unit)
    /// The owner asked for the dial without its numbers: `true` puts the minutes' numerals back
    static let numbered = false
    /// Without the numbers there is nothing in the gaps the picture's ticks leave for them, so the ticks go all
    /// the way round, one every minute's six degrees, which is as far apart as the picture's are
    static let evenTicks: [Double] = stride(from: 0.0, to: 360, by: 6).map { $0 }
    /// Where the picture's numerals are, 60 first, in degrees round from the top
    static let numerals: [Double] = [0.25, 31.9, 61.5, 90.0, 119.3, 148.9, 179.9, 210.6, 240.3, 269.9, 299.0, 328.1]
    /// "SWISS" and "MADE": letters 2.8 hundredths tall, 84.4 out, their middles 14.3 degrees either side of the
    /// foot, over 9.7 and 8.7 degrees
    static let lettering = (out: 84.4 * unit, size: CGFloat(3.4), rankSize: CGFloat(3.4), swiss: (at: 194.35, over: 10.6), made: (at: 165.75, over: 9.5))
    /// An experiment the owner asked for, off a picture they shared: the dial's middle lifted off it as a knob
    /// is, a plain disc inside the minute track casting a soft shadow down onto the track, which stays as it is
    /// to say the dial turns. `false` puts back the flat dial.
    static let liftedMiddle = true
    /// The lifted middle: as far out as leaves the ticks clear, lit from above, with a close shadow and a wide one
    static let lifted = (radius: CGFloat(82.4), close: (radius: CGFloat(1.2), down: CGFloat(1)), wide: (radius: CGFloat(6.5), down: CGFloat(6)))
    /// The hole: 6.4 hundredths across its radius, with a rim
    static let hole = (radius: 6.4 * unit, rim: CGFloat(0.4))

    // The markers
    /// The hours that have one: all but twelve, where the rank is, and three
    static let hours = [1, 2, 4, 5, 6, 7, 8, 9, 10, 11]
    /// A marker's frame, round its enamel
    static let markerFrame: CGFloat = 1.15
    /// Each hour's marker as the picture has it, which is not quite the same for any two: how far out its middle
    /// is and how far round, which way it points, and how long and wide its enamel is (in hundredths of the
    /// dial's radius, and degrees)
    static let markers: [Int: (out: CGFloat, at: Double, points: Double, long: CGFloat, wide: CGFloat)] = [
        1: (76.3, 31.6, 31.6, 24.0, 6.6), 2: (76.3, 60.9, 60.1, 22.9, 7.0), 4: (75.6, 119.4, 121.0, 22.5, 6.8),
        5: (74.4, 148.7, 149.4, 23.5, 6.5), 6: (74.4, 180.0, 180.0, 23.5, 6.6), 7: (74.8, 212.0, 210.3, 23.8, 6.5),
        8: (75.5, 241.2, 238.6, 22.6, 6.6), 9: (76.3, 270.3, 270.0, 22.5, 6.9), 10: (76.1, 299.4, 299.7, 23.0, 7.0),
        11: (76.5, 328.5, 329.1, 23.5, 6.7),
    ]
    /// Each hour's enamel as the picture has it: its colour, and that colour where the light catches it and
    /// where it is in shade
    static let enamels: [Int: (base: UInt32, lit: UInt32, shade: UInt32)] = [
        1: (0x8100CB, 0xA64AD4, 0x7700BA), 2: (0xFDB874, 0xFED8B1, 0xF5AC63), 4: (0xF9F0B5, 0xFCF6C5, 0xECE4A7),
        5: (0x56CCFB, 0x64D1FD, 0x42C3F5), 6: (0x0088FD, 0x088DFE, 0x0078E9), 7: (0x0058FD, 0x0775FE, 0x0051F3),
        8: (0x0000F5, 0x4F4DF9, 0x0000E3), 9: (0xFA2CD1, 0xFD6BE1, 0xE615BB), 10: (0xE50101, 0xE70707, 0xCD0000),
        11: (0xBB0B86, 0xC32391, 0xB2047F),
    ]

    // The ring (541:11235, 541:11236; 433:5160 before them), about a point 32.7 under the dial's middle, where it
    // is over the markers at the dial's foot
    static let ringMiddle = CGPoint(x: 99.5, y: 131.2)
    /// The glowing ring is thicker, as the owner's picture is: it goes further in, to 27
    static let ringInner: CGFloat = glowingRing ? 27 : 31.6
    static let ringOuter: CGFloat = 43.0
    /// The grey edge inside the ring's outline, and how far round that is at the ring's ends, in degrees
    static let ringEdge: CGFloat = 1.53
    static let ringEdgeTurn = 2.35
    /// The ring goes from 41.5 degrees past the top round to 317.5, clockwise: it is open over 84 at the top
    static let ringStart = 41.5
    static let ringSweep = 276.0
    /// An experiment the owner asked for, off a picture they shared: the ring as a white rim round a channel, the
    /// score a green band in it with rounded corners, lit toward its outside, its light going on along the
    /// channel past its end. `false` puts back the frame's ring, its lime flat inside a grey edge.
    static let glowingRing = true
    /// The lime, inside the ring's edge
    static let limeInner: CGFloat = 32.6
    static let limeOuter: CGFloat = 41.8
    /// The lime starts inside the edge at the ring's leading end, 315.2 degrees round, and goes back round the foot
    static let limeStart = 315.2
    /// How far round the lime goes for a score: 282.7 degrees for five of five (the frame's 3.7 is 209.2, to 106
    /// degrees round), and no further than the ring has inside its far end
    static func limeSweep(score: Double) -> Double { min(271.3, max(0, score / 5 * 282.7)) }

    // The dial zoomed into its ring (454:10539), measured off the frame at four times its size. Its 218 is the
    // dial's 200 with 9 more all round, so its middle is the 200's own
    /// The plain disc the ring is on (454:10541), 167 across
    static let zoomedDisc = (middle: CGPoint(x: 99.5, y: 99.5), radius: CGFloat(83.5))
    /// The ring (454:10542): wider, about a point a little over the disc's middle, and open over 84 degrees at
    /// its foot, from 220.3 degrees round, clockwise, to 136.8
    static let zoomedRing = (middle: CGPoint(x: 99.9, y: 98.4), inner: CGFloat(48.7), outer: CGFloat(81.9), start: 220.3, sweep: 276.5, edgeTurn: 2.2)
    /// The lime in it (454:10543), from inside the edge at the ring's leading end
    static let zoomedLime = (inner: CGFloat(50.4), outer: CGFloat(80.2), start: 222.5)
    /// How far the face grows about the ring as the dial is zoomed: as the ring's outside does
    static let zoom: CGFloat = 1.9
    /// The finer minute track round the zoomed dial's rim (the rim of the picture 454:10540), in the 218: its
    /// white out to 96.3 about a point 1.4 over the middle, a thin line where it steps down to the disc, and a
    /// tick every two degrees from 88.3 out: to 92.4, to 94.4 at each minute, and to 95.7, heavier, at each
    /// five. In the dial taken apart only the minutes' ticks are left of it, each `apart` long
    static let rim = (
        side: CGFloat(218), middle: CGPoint(x: 109, y: 107.6), radius: CGFloat(96.3), step: CGFloat(84.7),
        inner: CGFloat(88.3), fine: CGFloat(92.4), minute: CGFloat(94.4), five: CGFloat(95.7), apart: CGFloat(2.6)
    )

    // The dial taken apart (454:10528), measured off the frame's picture (1336 px across its 364). Each part is
    // tilted back, the ones under the face more than the face is, as the picture has them
    /// The glass disc the score is on, and the base, with its hole a little towards the front
    static let glass = (radius: CGFloat(84.7), squash: CGFloat(0.42), wall: CGFloat(1.2))
    static let base = (radius: CGFloat(96.7), squash: CGFloat(0.412), wall: CGFloat(5.7), hole: (down: CGFloat(11), across: CGFloat(8.2), deep: CGFloat(4)))

    /// Where each of the dial's parts is, in the dial's own 200 × 200, for each way it is shown
    struct Places {
        /// A part's middle, how large it is drawn, how far it is tilted back (the share of its height left),
        /// and how much of it is seen
        struct Part {
            var middle: CGPoint
            var scale: CGFloat = 1
            var squash: CGFloat = 1
            var shown: Double = 1
        }

        /// The ring: where it is, its radii and how far round it goes, and the lime in it
        struct Ring {
            var place: Part
            var inner: CGFloat
            var outer: CGFloat
            var from: Double
            var sweep: Double
            var edgeTurn: Double
            var limeInner: CGFloat
            var limeOuter: CGFloat
            /// Where the lime is fixed: its further end round, when it grows back from there (the whole dial's),
            /// or the end it starts from (the zoomed dial's)
            var limeAt: Double
            var limeGrowsBack: Bool
            /// How dark its shadow is: the ring taken off the dial casts next to none
            var shadow: Double = 0.25

            /// Where a lime going `sweep` degrees round starts
            func limeFrom(_ sweep: Double) -> Double { limeGrowsBack ? limeAt - sweep : limeAt }
        }

        var face: Part
        /// How far the face has grown about the ring
        var faceZoom: CGFloat = 1
        /// How thick the face's edge is seen to be, tilted
        var faceWall: CGFloat = 0
        /// How much of the whole dial's shadows is there: the shade inside its top edge, and the one it casts
        var faceShade: Double = 0
        /// How much of the whole dial's words is there: "FUND RANK" and the line round the dial, and "SCORE"
        var words: Double = 0
        /// How far the dial's foot is covered, its markers and "SWISS MADE" not drawn there: while the ring is
        /// on the dial
        var footCovered: Double = 1
        /// What of the face is let through: the dial's own round, the zoomed dial's disc, or the tilted face
        var faceWindow: (middle: CGPoint, width: CGFloat, height: CGFloat)
        var disc: (middle: CGPoint, width: CGFloat, height: CGFloat)
        var discShown: Double
        var ring: Ring
        var score: Part
        var rim: Part
        /// How much of the track's white is drawn, and how far its ticks are kept to its two sides
        var rimGround: Double
        var rimSides: Double
        var glass: (middle: CGPoint, scale: CGFloat, squash: CGFloat, wall: CGFloat, shown: Double)
        var base: (middle: CGPoint, scale: CGFloat, squash: CGFloat, wall: CGFloat, shown: Double)

        /// The dial's places as it is shown. Taken apart, `apart` is how many of the parts under the face are out
        /// from it: none, with the dial only tilted back, its ring and score still on its face; then the ring of
        /// ticks, the ring, the glass disc with the score, and the base, each from behind the part over it
        init(_ showing: FundRankBadge.Showing, apart: Int = 4) {
            let whole = Ring(
                place: Part(middle: ringMiddle), inner: ringInner, outer: ringOuter, from: ringStart, sweep: ringSweep, edgeTurn: ringEdgeTurn,
                limeInner: limeInner, limeOuter: limeOuter, limeAt: limeStart, limeGrowsBack: true
            )
            switch showing {
            case .rank:
                face = Part(middle: middle)
                faceShade = 1
                words = 1
                faceWindow = (middle, (radius + 2) * 2, (radius + 2) * 2)
                disc = (middle, (radius - 0.4) * 2, (radius - 0.4) * 2)
                discShown = 1
                ring = whole
                score = Part(middle: scoreMiddle)
                // Out of sight, and a little small, behind the dial
                rim = Part(middle: CGPoint(x: 100, y: 100), scale: 0.92, shown: 0)
                rimGround = 0
                rimSides = 0
                glass = (scoreMiddle, 0.3, 1, 0, 0)
                base = (middle, 0.8, 1, 0, 0)
            case .score:
                // The face has grown about the ring, which is now at the zoomed ring's middle, and is gone
                face = Part(middle: CGPoint(x: zoomedRing.middle.x - (ringMiddle.x - middle.x), y: zoomedRing.middle.y - (ringMiddle.y - middle.y)), shown: 0)
                faceZoom = zoom
                faceWindow = (zoomedDisc.middle, zoomedDisc.radius * 2, zoomedDisc.radius * 2)
                disc = (zoomedDisc.middle, zoomedDisc.radius * 2, zoomedDisc.radius * 2)
                discShown = 1
                ring = Ring(
                    place: Part(middle: zoomedRing.middle), inner: zoomedRing.inner, outer: zoomedRing.outer, from: zoomedRing.start, sweep: zoomedRing.sweep, edgeTurn: zoomedRing.edgeTurn,
                    limeInner: zoomedLime.inner, limeOuter: zoomedLime.outer, limeAt: zoomedLime.start, limeGrowsBack: false
                )
                // Out with the face, which carries it up past the rim
                score = Part(middle: CGPoint(x: zoomedRing.middle.x + (scoreMiddle.x - ringMiddle.x) * zoom, y: zoomedRing.middle.y + (scoreMiddle.y - ringMiddle.y) * zoom), scale: zoom, shown: 0)
                rim = Part(middle: CGPoint(x: 100, y: 100))
                rimGround = 1
                rimSides = 0
                glass = (zoomedRing.middle, 0.3, 1, 0, 0)
                base = (zoomedDisc.middle, 0.8, 1, 0, 0)
            case .parts:
                // 454:10528, each part's middle in the picture's 364 × 321, which starts 82 before the dial's
                // 200 and 9 over it
                let tilted = Part(middle: CGPoint(x: 98.7, y: 81.5), scale: 1.312, squash: 0.571)
                // Where a point of the dial's 200 is on the tilted face
                func onFace(_ point: CGPoint) -> CGPoint {
                    CGPoint(x: tilted.middle.x + (point.x - middle.x) * tilted.scale, y: tilted.middle.y + (point.y - middle.y) * tilted.scale * tilted.squash)
                }
                // How far over its place a part waits, behind the part over it, before it is out
                let wait: CGFloat = 42
                face = tilted
                faceWall = 2.9
                faceWindow = (tilted.middle, 254, 146)
                disc = (tilted.middle, 248, 141.6)
                discShown = 0
                var apartRing = whole
                if apart >= 2 {
                    apartRing.place = Part(middle: CGPoint(x: 97.0, y: 188.8), scale: 1.572, squash: 0.445)
                    apartRing.shadow = 0.06
                    // The ring is off the dial, and what was under it is seen
                    footCovered = 0
                } else {
                    apartRing.place = Part(middle: onFace(ringMiddle), scale: tilted.scale, squash: tilted.squash)
                }
                ring = apartRing
                // The picture has the score nearly upright on its disc; until the disc is out it is on the face
                score = apart >= 3
                    ? Part(middle: CGPoint(x: 98.4, y: 235.4), scale: 1.3, squash: 0.89)
                    : Part(middle: onFace(scoreMiddle), scale: tilted.scale, squash: tilted.squash)
                rim = apart >= 1
                    ? Part(middle: CGPoint(x: 97.8, y: 157.2), scale: 1.068, squash: 0.42, shown: 0.6)
                    : Part(middle: CGPoint(x: 97.8, y: 157.2 - wait), scale: 0.9, squash: 0.42, shown: 0)
                rimGround = 0
                rimSides = 1
                glass = apart >= 3
                    ? (CGPoint(x: 95.4, y: 223.6), 1, FundDial.glass.squash, FundDial.glass.wall, 1)
                    : (CGPoint(x: 95.4, y: 223.6 - wait), 0.85, FundDial.glass.squash, FundDial.glass.wall, 0)
                base = apart >= 4
                    ? (CGPoint(x: 96.5, y: 257.5), 1, FundDial.base.squash, FundDial.base.wall, 1)
                    : (CGPoint(x: 96.5, y: 257.5 - wait), 0.85, FundDial.base.squash, FundDial.base.wall, 0)
            }
        }
    }

    // The rank and the score
    /// The rank's numeral: 22.6 × 32.4, its middle here: up against the top of the dial, over the "60" (541:11228).
    /// With the middle lifted the rank is on it, under the "60", and not over the minute track
    static let rankSize = CGSize(width: 22.6, height: 32.4)
    static let rankMiddle = CGPoint(x: 99.7, y: liftedMiddle ? 38.5 : 20.3)
    /// The score, over the dial's middle (541:11229)
    static let scoreMiddle = CGPoint(x: 99.9, y: 96.6)
    /// Where the three were before 541:11225, which the dial as a picture still has (437:7139): the ring higher,
    /// with the score over it and the rank under the "60"
    static let pictured = (ring: CGPoint(x: 100.3, y: 108.2), rank: CGPoint(x: 100.56, y: liftedMiddle ? 36 : 31.8), score: CGPoint(x: 100.4, y: 73.5))

    // The words on the dial (541:11237, 541:11238) and the line round it (541:11226), measured off the frame's
    // render at four times its size and brought to the dial's own 200 (the frame has the dial at 196.25)
    /// "FUND RANK" over the top of the dial, outside it: each letter where the frame has it, in degrees round
    /// from the top about a point 1.6 over the dial's middle, its foot 101.3 out and its capitals 11 tall
    static let rankWord = (
        letters: Array("FUNDRANK"), at: [-31.6, -23.4, -14.7, -5.8, 7.3, 15.8, 24.5, 33.4],
        about: CGPoint(x: 100, y: 96.9), out: CGFloat(101.3), tall: CGFloat(11)
    )
    /// "SCORE" over the score, inside the dial: about a point a little over the ring's middle, its foot 49.8 out
    static let scoreWord = (
        letters: Array("SCORE"), at: [-35.0, -18.4, 0, 18.4, 35.0],
        about: CGPoint(x: 100, y: 128.4), out: CGFloat(49.8), tall: CGFloat(11.1)
    )
    /// The line round the dial: an ellipse a hair taller than wide, open over the top where "FUND RANK" is,
    /// 39.5 degrees either side
    static let bezel = (middle: CGPoint(x: 100.6, y: 100.8), across: CGFloat(106.2), down: CGFloat(107.3), open: 39.5, line: CGFloat(1.05))
    /// The faces the words are in: the owner asked for all of the dial's lettering in the rank's own face
    static let rankWordFace = UIFont(name: rankFace, size: 100) ?? UIFont.systemFont(ofSize: 100, weight: .medium)
    static let scoreWordFace = rankWordFace
    /// The score's size in the rank's face: its figures as tall as the frame's (14.2)
    static let scoreSize: CGFloat = 20
    /// The dial's one face, for a rank other than 1 and all its lettering: GT Walsheim Medium, as the owner asked
    static let rankFace = "GTWalsheimTrial-Md"
    /// A rank's size: one figure as tall as the picture's numeral (32.4), two at 34 to go between the markers
    /// either side of twelve as the one figure does
    static func rankSize(_ rank: String) -> CGFloat { rank.count > 1 ? 34 : 46 }

    /// The dial's own colours, none of which has a token
    enum Ink {
        static let dial = Color(hex: 0xF8F8F8) // Gap: #F8F8F8, the dial, is unbound
        static let dialEdge = Color(hex: 0xD6D6D6) // Gap: #D6D6D6, the dial's edge, is unbound
        static let track = Color(hex: 0x111111) // Gap: #111111, the ticks and numerals, is unbound
        static let holeFill = Color(hex: 0xFEFEFE) // Gap: #FEFEFE, the hole, is unbound
        static let liftedTop = Color(hex: 0xFFFFFF) // Gap: white, the lifted middle where the light is on it, is unbound
        static let liftedFoot = Color(hex: 0xF4F4F4) // Gap: #F4F4F4, the lifted middle at its foot, is unbound
        static let liftedEdge = Color.white.opacity(0.9) // Gap: white 90%, the light line round the lifted middle, is unbound
        static let liftedShadow = Color.black.opacity(0.2) // Gap: black 20%, the wide shadow under the lifted middle, is unbound
        static let liftedClose = Color.black.opacity(0.14) // Gap: black 14%, the close shadow round the lifted middle, is unbound
        static let holeRim = Color(hex: 0xB0B0B0) // Gap: #B0B0B0, the hole's rim, is unbound
        static let rank = Color(hex: 0x1A1A1A) // Gap: #1A1A1A, the rank's numeral, is unbound
        static let ring = Color(hex: 0xFFFFFF) // Gap: the ring's white is the picture's, not the widget surface
        static let ringEdge = Color(hex: 0xBBBBBB) // Gap: #BBBBBB, the ring's edge, is unbound
        static let ringShadow = Color.black.opacity(0.25) // Gap: black 25%, the ring's shadow, is unbound
        static let lime = Color(hex: 0xB1FD00) // Gap: #B1FD00, the ring's lime, is unbound
        static let glowDeep = Color(hex: 0x38C26C) // Gap: #38C26C, the glowing ring's green at its inside, is unbound
        static let glowMid = Color(hex: 0x47E05A) // Gap: #47E05A, the glowing ring's green, is unbound
        static let glowBright = Color(hex: 0x58EE58) // Gap: #58EE58, the glowing ring's green at its outside, is unbound
        static let glowTip = Color(hex: 0xA5FFA0) // Gap: #A5FFA0, the light at the glowing ring's end, is unbound
        static let channel = Color(hex: 0xF2F2F3) // Gap: #F2F2F3, the channel the glowing ring is in, is unbound
        static let channelShade = Color.black.opacity(0.42) // Gap: black 42%, the shadow the rim casts into the channel, is unbound
        static let channelWall = Color.black.opacity(0.3) // Gap: black 30%, the shade at the channel's walls, is unbound
        static let channelLight = Color.white // Gap: white, which a shadow laid over the channel is cast on, is unbound
        static let channelTick = Color(hex: 0xB4B6B4) // Gap: #B4B6B4, the marks along the channel, is unbound
        static let frameLit = Color(hex: 0xFFFFFF) // Gap: a marker's frame where the light catches it, unbound
        static let frameMid = Color(hex: 0xE9EBEE) // Gap: a marker's frame, unbound
        static let frameShade = Color(hex: 0xA4A9B0) // Gap: a marker's frame in shade, unbound
        static let frameLine = Color(hex: 0x5E636A).opacity(0.75) // Gap: the line round a marker's frame, unbound
        static let markerShadow = Color.black.opacity(0.38) // Gap: black 38%, a marker's shadow, is unbound
        static let enamelLine = Color.black.opacity(0.16) // Gap: black 16%, the frame's shade on the enamel, is unbound
        static let disc = Color(hex: 0xF7F7F7) // Gap: #F7F7F7, the zoomed dial's disc, is unbound
        static let word = Color(hex: 0x9F9F9F) // Gap: #9F9F9F, the words on the dial, is unbound
        static let bezel = Color(hex: 0xD9D9D9) // Gap: #D9D9D9, the line round the dial, is unbound
        static let dialShadow = Color.black.opacity(0.09) // Gap: black 9%, the shadow the dial casts, is unbound
        static let dialShade = Color.black.opacity(0.07) // Gap: black 7%, the shade inside the dial's top edge, is unbound
        static let rim = Color(hex: 0xFCFCFC) // Gap: #FCFCFC, the zoomed dial's minute track, is unbound
        static let rimEdge = Color(hex: 0xE3E3E5) // Gap: #E3E3E5, that track's edge, is unbound
        static let rimStep = Color(hex: 0xC6C6CA) // Gap: #C6C6CA, the line where that track steps down, is unbound
        static let base = Color(hex: 0xFDFDFD) // Gap: #FDFDFD, the base of the dial taken apart, is unbound
        static let glass = Color.white.opacity(0.88) // Gap: white 88%, the glass disc, is unbound
        static let slabSide = Color(hex: 0xE4E4E4) // Gap: #E4E4E4, a tilted part's edge, is unbound
        static let slabLine = Color(hex: 0xB9B9B9) // Gap: #B9B9B9, the line round a tilted part, is unbound
    }

    /// Where a point is: `out` from the dial's middle, `degrees` round from its top, clockwise
    static func point(out: CGFloat, degrees: Double, about: CGPoint = middle) -> CGPoint {
        let turn = degrees * .pi / 180
        return CGPoint(x: about.x + out * CGFloat(sin(turn)), y: about.y - out * CGFloat(cos(turn)))
    }

    // MARK: The face

    /// The dial itself: its white, its edge, the minute track, "SWISS MADE" and the hole
    struct Face: View, Animatable {
        /// How much of "SWISS MADE" is drawn: none where the ring is over the dial's foot (541:11233, 541:11234)
        var lettering: Double = 1

        var animatableData: Double {
            get { lettering }
            set { lettering = newValue }
        }

        var body: some View {
            Canvas { context, _ in
                let disc = CGRect(x: middle.x - radius, y: middle.y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: disc), with: .color(Ink.dial))
                context.stroke(Path(ellipseIn: disc.insetBy(dx: 0.3, dy: 0.3)), with: .color(Ink.dialEdge), lineWidth: 0.6) // Gap: the dial's edge is 0.6 thick, not the hairline

                // Four ticks between one numeral and the next, where the picture has them
                var marks = Path()
                for degrees in numbered ? ticks : evenTicks {
                    let inner = tick.inner + unit * CGFloat(max(0, cos(degrees * .pi / 180)))
                    marks.move(to: point(out: inner, degrees: degrees))
                    marks.addLine(to: point(out: inner + tick.long, degrees: degrees))
                }
                context.stroke(marks, with: .color(Ink.track), style: StrokeStyle(lineWidth: tick.width, lineCap: .butt))

                // 60 at the top, then 5 to 55: upright to the rim over the top half and at three and nine, and
                // turned to be read over the foot
                for five in 0..<12 where numbered {
                    let degrees = numerals[five]
                    let overFoot = degrees > 95 && degrees < 265
                    var place = context
                    let at = point(out: numeral.out + numeral.lean * CGFloat(cos(degrees * .pi / 180)), degrees: degrees)
                    place.translateBy(x: at.x, y: at.y)
                    place.rotate(by: .degrees(overFoot ? degrees - 180 : degrees))
                    let figures = Numerals.path(five == 0 ? "60" : String(five * 5))
                    place.stroke(figures, with: .color(Ink.track), style: StrokeStyle(lineWidth: numeral.line, lineCap: .butt, lineJoin: .round))
                }

                // The middle, lifted: its shadows fall on the track under it, wide and soft below and close all
                // round, and it is lit from above with a light line round its edge
                if liftedMiddle {
                    let knob = Path(ellipseIn: CGRect(x: middle.x - lifted.radius, y: middle.y - lifted.radius, width: lifted.radius * 2, height: lifted.radius * 2))
                    var wide = context
                    wide.addFilter(.shadow(color: Ink.liftedShadow, radius: lifted.wide.radius, x: 0, y: lifted.wide.down)) // Gap: the picture's wide shadow under the lifted middle, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                    wide.fill(knob, with: .color(Ink.liftedFoot))
                    var close = context
                    close.addFilter(.shadow(color: Ink.liftedClose, radius: lifted.close.radius, x: 0, y: lifted.close.down)) // Gap: the close shadow round the lifted middle, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                    close.fill(knob, with: .color(Ink.liftedFoot))
                    context.fill(
                        knob,
                        with: .linearGradient(
                            Gradient(colors: [Ink.liftedTop, Ink.liftedFoot]),
                            startPoint: CGPoint(x: middle.x, y: middle.y - lifted.radius), endPoint: CGPoint(x: middle.x, y: middle.y + lifted.radius)
                        )
                    )
                    context.stroke(knob, with: .color(Ink.liftedEdge), lineWidth: 0.7) // Gap: the light line round the lifted middle is 0.7 thick, not the hairline
                }

                // "SWISS" and "MADE", either side of the foot, each letter turned to be read
                let face = UIFont(name: FundDial.rankFace, size: FundDial.lettering.rankSize) ?? UIFont.systemFont(ofSize: FundDial.lettering.rankSize, weight: .medium)
                for (word, its) in [("SWISS", FundDial.lettering.swiss), ("MADE", FundDial.lettering.made)] where lettering > 0.01 {
                    let letters = Array(word)
                    // Each letter as wide as it is, and the room between them such that the word goes as far
                    // round as the picture's
                    let widths = letters.map { (String($0) as NSString).size(withAttributes: [.font: face]).width }
                    let whole = CGFloat(its.over * .pi / 180) * FundDial.lettering.out
                    let between = (whole - widths.reduce(0, +)) / CGFloat(max(letters.count - 1, 1))
                    for (place, letter) in letters.enumerated() {
                        // From the word's leading end, which over the foot is the further round
                        let along = widths[..<place].reduce(0, +) + between * CGFloat(place) + widths[place] / 2 - whole / 2
                        let degrees = its.at - Double(along / FundDial.lettering.out) * 180 / .pi
                        var spot = context
                        spot.opacity = lettering
                        let at = point(out: FundDial.lettering.out, degrees: degrees)
                        spot.translateBy(x: at.x, y: at.y)
                        spot.rotate(by: .degrees(degrees - 180))
                        // In the rank's face, its capitals as tall as the system face's were (2.4)
                        let drawn = Text(verbatim: String(letter)) // ds-lint-ignore: no_raw_text
                            .font(.custom(FundDial.rankFace, fixedSize: FundDial.lettering.rankSize)) // ds-lint-ignore: no_hand_set_type
                            .foregroundStyle(Ink.track)
                        spot.draw(drawn, at: .zero, anchor: .center)
                    }
                }

                // The hole: lighter than the dial, in a thin rim
                let bore = CGRect(x: middle.x - hole.radius, y: middle.y - hole.radius, width: hole.radius * 2, height: hole.radius * 2)
                context.fill(Path(ellipseIn: bore), with: .color(Ink.holeFill))
                context.stroke(Path(ellipseIn: bore), with: .color(Ink.holeRim), lineWidth: hole.rim)
            }
            .frame(width: FundRankBadge.side, height: FundRankBadge.side)
            .accessibilityHidden(true)
        }
    }

    // MARK: The dial as a picture

    /// The whole dial as a picture, for where it is shown and not used: its face, the shade inside its top edge,
    /// its markers, the ring with as much lime as the score has, the score and the rank, all in at once, with
    /// nothing to tap or turn. `cast` is the shadow it casts: how dark, and how soft. `worded` is the dial as it
    /// now stands (541:11225), with its words, the line round it and the ring over its foot; without it, the
    /// dial as the explore page's top has it (437:7139). `spin` is how far its outer part has been turned
    struct Still: View {
        var rank = "1"
        var score = 3.7
        var cast: (shade: Double, soft: CGFloat) = (0.09, 4)
        var worded = false
        var spin: Double = 0
        /// Its score is on it: the ring, the lime and the figure. Without it, it is the dial and its rank; given
        /// in an animation, the ring comes in and the lime goes round as the figure rolls in
        var scored = true

        var body: some View {
            let lime = scored ? limeSweep(score: score) : 0
            let ringAt = worded ? ringMiddle : pictured.ring
            ZStack(alignment: .topLeading) {
                if worded {
                    Bezel()
                        .position(x: FundRankBadge.side / 2, y: FundRankBadge.side / 2)
                }
                Circle()
                    .fill(Ink.disc)
                    .frame(width: (radius - 0.4) * 2, height: (radius - 0.4) * 2)
                    .shadow(color: Color.black.opacity(cast.shade), radius: cast.soft, x: 0, y: 2) // Gap: the dial's own shadow, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                    .position(middle)
                Face(lettering: worded ? 0 : 1)
                    .rotationEffect(.degrees(spin), anchor: UnitPoint(x: middle.x / FundRankBadge.side, y: middle.y / FundRankBadge.side))
                TopShade()
                // No hour markers: the dial's only colour is its lime
                if worded {
                    ArcWord(word: scoreWord.letters, at: scoreWord.at, about: scoreWord.about, out: scoreWord.out, tall: scoreWord.tall, face: scoreWordFace)
                }
                ZStack {
                    if glowingRing {
                        GlowRing(
                            inner: ringInner, outer: ringOuter, from: ringStart, sweep: ringSweep, edgeTurn: ringEdgeTurn,
                            limeInner: limeInner, limeOuter: limeOuter, limeAt: limeStart, growsBack: true, lime: lime
                        )
                    } else {
                        Band(inner: ringInner, outer: ringOuter, from: ringStart, sweep: ringSweep)
                            .fill(Ink.ringEdge)
                            .shadow(color: Ink.ringShadow, radius: 2, x: 0, y: 4) // Gap: the ring's 0 4 4 at 25%, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                        Band(inner: ringInner + ringEdge, outer: ringOuter - ringEdge, from: ringStart + ringEdgeTurn, sweep: ringSweep - ringEdgeTurn * 2)
                            .fill(Ink.ring)
                        Band(inner: limeInner, outer: limeOuter, from: limeStart - lime, sweep: lime)
                            .fill(Ink.lime)
                    }
                }
                .frame(width: FundRankBadge.side, height: FundRankBadge.side)
                .scaleEffect(scored ? 1 : 0.84)
                .opacity(scored ? 1 : 0)
                .position(ringAt)
                // Gap: in the rank's face, as on a fund's page
                Text(verbatim: String(format: "%.1f", scored ? score : 0)) // ds-lint-ignore: no_raw_text
                    .font(.custom(FundDial.rankFace, fixedSize: FundDial.scoreSize)) // ds-lint-ignore: no_hand_set_type
                    .foregroundStyle(ColorScale.contentPrimary)
                    .contentTransition(.numericText(value: scored ? score : 0))
                    .fixedSize()
                    .opacity(scored ? 1 : 0)
                    .position(worded ? scoreMiddle : pictured.score)
                Group {
                    if rank == "1" {
                        One()
                            .fill(Ink.rank)
                            .frame(width: rankSize.width, height: rankSize.height)
                    } else {
                        Text(verbatim: rank) // ds-lint-ignore: no_raw_text
                            .font(.custom(rankFace, fixedSize: rankSize(rank))) // ds-lint-ignore: no_hand_set_type
                            .foregroundStyle(Ink.rank)
                            .fixedSize()
                            .frame(height: rankSize.height)
                    }
                }
                .position(worded ? rankMiddle : pictured.rank)
            }
            .frame(width: FundRankBadge.side, height: FundRankBadge.side)
        }
    }

    // MARK: The words on the dial

    /// A word round a circle, each letter upright to the circle where it is given: `at` degrees round from the
    /// top about `about`, its foot `out` from it and its capitals `tall`. Drawn in the dial's own 200 × 200
    struct ArcWord: View {
        let word: [Character]
        let at: [Double]
        let about: CGPoint
        let out: CGFloat
        let tall: CGFloat
        let face: UIFont
        /// How far outside the dial's 200 there is room to draw
        var margin: CGFloat = 0

        var body: some View {
            Canvas { context, _ in
                Self.draw(word, at: at, about: about, out: out, tall: tall, face: face, in: &context, moved: margin)
            }
            .frame(width: FundRankBadge.side + margin * 2, height: FundRankBadge.side + margin * 2)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }

        /// The letters, in a drawing whose origin is `moved` before the dial's
        static func draw(_ word: [Character], at: [Double], about: CGPoint, out: CGFloat, tall: CGFloat, face: UIFont, in context: inout GraphicsContext, moved: CGFloat) {
            // The size at which the face's capitals are `tall`, and how far over a letter's foot the middle
            // of its line is
            let size = tall / max(face.capHeight / face.pointSize, 0.1)
            let rise = (face.ascender + face.descender) / 2 / face.pointSize * size
            for (letter, degrees) in zip(word, at) {
                var spot = context
                let place = point(out: out + rise, degrees: degrees, about: about)
                spot.translateBy(x: place.x + moved, y: place.y + moved)
                spot.rotate(by: .degrees(degrees))
                let drawn = Text(verbatim: String(letter)) // ds-lint-ignore: no_raw_text
                    .font(Font(face.withSize(size))) // ds-lint-ignore: no_hand_set_type
                    .foregroundStyle(Ink.word)
                spot.draw(drawn, at: .zero, anchor: .center)
            }
        }
    }

    /// 541:11226, 541:11237: the thin line round the dial, open over the top, and "FUND RANK" in the opening.
    /// Both are outside the dial's 200, so it is drawn with room round it
    struct Bezel: View {
        static let margin: CGFloat = 26

        var body: some View {
            Canvas { context, _ in
                var line = Path()
                // Round from one side of the opening, by the foot, to the other
                let steps = 180
                for step in 0...steps {
                    let degrees = bezel.open + (360 - bezel.open * 2) * Double(step) / Double(steps)
                    let turn = degrees * .pi / 180
                    let place = CGPoint(x: bezel.middle.x + bezel.across * CGFloat(sin(turn)) + Self.margin, y: bezel.middle.y - bezel.down * CGFloat(cos(turn)) + Self.margin)
                    if step == 0 { line.move(to: place) } else { line.addLine(to: place) }
                }
                context.stroke(line, with: .color(Ink.bezel), style: StrokeStyle(lineWidth: bezel.line, lineCap: .butt, lineJoin: .round)) // Gap: the line round the dial is 1.05, not the hairline
                ArcWord.draw(rankWord.letters, at: rankWord.at, about: rankWord.about, out: rankWord.out, tall: rankWord.tall, face: rankWordFace, in: &context, moved: Self.margin)
            }
            .frame(width: FundRankBadge.side + Self.margin * 2, height: FundRankBadge.side + Self.margin * 2)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    // MARK: The shade inside the dial's edge

    /// 437:7894's inner shadow, 0 8 2 at 7%: a soft shade inside the top of the dial's edge, 8 deep at the top
    /// and thinning to nothing at the dial's two sides, as if the dial were sunk a little into its case
    struct TopShade: View {
        /// How far down the shade comes, and how soft its edge is
        static let depth: CGFloat = 8
        static let soft: CGFloat = 1

        var body: some View {
            Canvas { context, _ in
                let disc = CGRect(x: middle.x - radius, y: middle.y - radius, width: radius * 2, height: radius * 2)
                context.clip(to: Path(ellipseIn: disc))
                // All of the dial but the same round `depth` lower: what is left is the shade
                var shade = Path(disc.insetBy(dx: -12, dy: -12))
                shade.addEllipse(in: disc.offsetBy(dx: 0, dy: Self.depth))
                context.addFilter(.blur(radius: Self.soft))
                context.fill(shade, with: .color(Ink.dialShade), style: FillStyle(eoFill: true))
            }
            .frame(width: FundRankBadge.side, height: FundRankBadge.side)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    // MARK: The minutes' numerals

    /// The minute track's figures, drawn as lines: the picture's are in a squared, extended face (as Eurostile
    /// Extended is), every figure as wide as the nought but the 1. Only 0 to 6 are on the dial.
    enum Numerals {
        /// The figures of `number` side by side, their middle at the origin
        static func path(_ number: String) -> Path {
            let figures = Array(number)
            let widths = figures.map { $0 == "1" ? numeral.one : numeral.wide }
            let whole = widths.reduce(0, +) + numeral.gap * CGFloat(figures.count - 1)
            var all = Path()
            var x = -whole / 2
            for (figure, width) in zip(figures, widths) {
                all.addPath(one(figure, width: width).applying(CGAffineTransform(translationX: x, y: -numeral.height / 2)))
                x += width + numeral.gap
            }
            return all
        }

        /// One figure in a box `width` by the numerals' height, from its top leading corner
        static func one(_ figure: Character, width: CGFloat) -> Path {
            let half = numeral.line / 2
            let left = half, right = width - half, top = half, foot = numeral.height - half
            let mid = numeral.height / 2
            let round: CGFloat = 1.5
            // A short way down a side, where a figure's stroke ends
            let stub: CGFloat = 1.15
            var path = Path()
            switch figure {
            case "0":
                path.addRoundedRect(in: CGRect(x: left, y: top, width: right - left, height: foot - top), cornerSize: CGSize(width: round, height: round))
            case "1":
                path.move(to: CGPoint(x: 0, y: 1.5))
                path.addLine(to: CGPoint(x: right, y: top))
                path.addLine(to: CGPoint(x: right, y: numeral.height))
            case "2":
                line(&path, [(left, top + stub), (left, top), (right, top), (right, mid), (left, mid), (left, foot), (width, foot)], round)
            case "3":
                line(&path, [(left, top + stub), (left, top), (right, top), (right, foot), (left, foot), (left, foot - stub)], round)
                path.move(to: CGPoint(x: left + 1.7, y: mid))
                path.addLine(to: CGPoint(x: right, y: mid))
            case "4":
                let stem = right - 1.25
                line(&path, [(stem, 0), (left, mid + 1.05), (width, mid + 1.05)], 0.3)
                path.move(to: CGPoint(x: stem, y: 0))
                path.addLine(to: CGPoint(x: stem, y: numeral.height))
            case "5":
                line(&path, [(right, top), (left, top), (left, mid - 0.25), (right, mid - 0.25), (right, foot), (left, foot), (left, foot - stub)], round, first: 0.35)
            case "6":
                line(&path, [(right, top + stub), (right, top), (left, top), (left, foot), (right, foot), (right, mid), (left, mid)], round)
            default:
                break
            }
            return path
        }

        /// A line through the points, its corners rounded (the first corner by `first`, when it is given)
        private static func line(_ path: inout Path, _ points: [(CGFloat, CGFloat)], _ round: CGFloat, first: CGFloat? = nil) {
            let all = points.map { CGPoint(x: $0.0, y: $0.1) }
            path.move(to: all[0])
            for place in 1..<all.count - 1 {
                let here = all[place], next = all[place + 1], last = all[place - 1]
                let reach = min(hypot(here.x - last.x, here.y - last.y), hypot(next.x - here.x, next.y - here.y)) / 2
                path.addArc(tangent1End: here, tangent2End: next, radius: min(place == 1 ? first ?? round : round, reach))
            }
            path.addLine(to: all[all.count - 1])
        }
    }

    // MARK: The markers

    /// How much of a marker is drawn when it is `degrees` round from the top: none of it under the rank at twelve
    /// (within 12 degrees), all of it from 26 degrees away, where the markers either side of the rank are
    ///
    /// With `foot` at 1 none of it is drawn at the dial's foot either, where the ring is over the markers
    /// (541:11230 … 541:11234 cover those at five, six and seven): none within 40 degrees of the foot, all of
    /// it from 54 away, where the markers at four and eight are
    static func markerShows(at degrees: Double, foot: Double = 0) -> Double {
        let away = abs((degrees.truncatingRemainder(dividingBy: 360) + 540).truncatingRemainder(dividingBy: 360) - 180)
        let atTop = min(1, max(0, (away - 12) / 14))
        let atFoot = min(1, max(0, (180 - away - 40) / 14))
        return atTop * (1 - foot * (1 - atFoot))
    }

    /// The ten hour markers: enamel in a polished frame, lit from the top leading side, each with a small shadow.
    /// `spin` turns them about the dial's middle, as the outer part is turned; the light stays where it is.
    struct Markers: View, Animatable {
        var spin: Double = 0
        /// How far the markers at the dial's foot are hidden, where the ring is over them
        var foot: Double = 0

        var animatableData: AnimatablePair<Double, Double> {
            get { AnimatablePair(spin, foot) }
            set {
                spin = newValue.first
                foot = newValue.second
            }
        }

        /// Where the light comes from, and how a marker's shadow falls
        private static let light = CGVector(dx: -0.6, dy: -0.8)
        private static let cast = CGVector(dx: 0.45, dy: 0.95)

        var body: some View {
            Canvas { context, _ in
                for hour in hours {
                    guard let enamel = enamels[hour], let its = markers[hour] else { continue }
                    let marker = (long: its.long * unit, wide: its.wide * unit, frame: markerFrame)
                    let shows = markerShows(at: its.at + spin, foot: foot)
                    guard shows > 0.01 else { continue }
                    let turn = (its.points + spin) * .pi / 180
                    let at = point(out: its.out * unit, degrees: its.at + spin)
                    var spot = context
                    spot.opacity = shows
                    spot.translateBy(x: at.x, y: at.y)
                    spot.rotate(by: .radians(turn))
                    // The light and the shadow's fall, as this marker, which is turned, has them
                    let lit = Self.turned(Self.light, by: -turn)
                    let fall = Self.turned(Self.cast, by: -turn)

                    let glass = CGRect(x: -marker.wide / 2, y: -marker.long / 2, width: marker.wide, height: marker.long)
                    let rim = glass.insetBy(dx: -marker.frame, dy: -marker.frame)
                    let rimShape = Path(roundedRect: rim, cornerSize: CGSize(width: 1.2, height: 1.2))
                    let glassShape = Path(roundedRect: glass, cornerSize: CGSize(width: 0.6, height: 0.6))
                    let reach = marker.long / 2 + marker.frame

                    // Its shadow on the dial, and the frame: polished, light to shade across it
                    var under = spot
                    under.addFilter(.shadow(color: Ink.markerShadow, radius: 0.7, x: fall.dx, y: fall.dy)) // Gap: a marker's own small shadow, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                    under.fill(rimShape, with: .color(Ink.frameMid))
                    spot.fill(rimShape, with: .linearGradient(
                        Gradient(stops: [.init(color: Ink.frameLit, location: 0), .init(color: Ink.frameLit, location: 0.35), .init(color: Ink.frameMid, location: 0.6), .init(color: Ink.frameShade, location: 1)]),
                        startPoint: CGPoint(x: lit.dx * reach, y: lit.dy * reach), endPoint: CGPoint(x: -lit.dx * reach, y: -lit.dy * reach)
                    ))
                    spot.stroke(rimShape, with: .color(Ink.frameLine), lineWidth: 0.3) // Gap: the line round the frame is 0.3, not the hairline

                    // The enamel: its colour, lighter where the light catches its edge, in shade at the other
                    spot.fill(glassShape, with: .linearGradient(
                        Gradient(stops: [.init(color: Color(hex: enamel.lit), location: 0), .init(color: Color(hex: enamel.base), location: 0.3), .init(color: Color(hex: enamel.base), location: 0.72), .init(color: Color(hex: enamel.shade), location: 1)]), // Gap: the enamels' colours are the picture's
                        startPoint: CGPoint(x: lit.dx * marker.long * 0.42, y: lit.dy * marker.long * 0.42), endPoint: CGPoint(x: -lit.dx * marker.long * 0.42, y: -lit.dy * marker.long * 0.42)
                    ))
                    // The enamel's edge, where it rounds up to the frame: lighter towards the light, in shade away
                    // from it
                    spot.stroke(Path(roundedRect: glass.insetBy(dx: 0.3, dy: 0.3), cornerSize: CGSize(width: 0.45, height: 0.45)), with: .linearGradient(
                        Gradient(colors: [Color(hex: enamel.lit).opacity(0.95), Color(hex: enamel.lit).opacity(0.35), Color(hex: enamel.shade).opacity(0.9)]), // Gap: the enamels' colours are the picture's
                        startPoint: CGPoint(x: lit.dx * reach, y: lit.dy * reach), endPoint: CGPoint(x: -lit.dx * reach, y: -lit.dy * reach)
                    ), lineWidth: 0.6) // Gap: the enamel's edge is 0.6, not the hairline
                    spot.stroke(glassShape, with: .color(Ink.enamelLine), lineWidth: 0.25) // Gap: the frame's shade on the enamel is 0.25, not the hairline
                }
            }
            .frame(width: FundRankBadge.side, height: FundRankBadge.side)
            .accessibilityHidden(true)
        }

        private static func turned(_ vector: CGVector, by turn: Double) -> CGVector {
            CGVector(dx: vector.dx * CGFloat(cos(turn)) - vector.dy * CGFloat(sin(turn)), dy: vector.dx * CGFloat(sin(turn)) + vector.dy * CGFloat(cos(turn)))
        }
    }

    // MARK: The ring

    /// A part of a ring about the middle of its frame: between two radii, from `from` degrees round from the top
    /// and on, clockwise, for `sweep`, its ends cut straight across. All of it moves from one ring to another
    struct Band: Shape {
        var inner: CGFloat
        var outer: CGFloat
        var from: Double
        var sweep: Double

        var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, AnimatablePair<Double, Double>> {
            get { AnimatablePair(AnimatablePair(inner, outer), AnimatablePair(from, sweep)) }
            set {
                inner = newValue.first.first
                outer = newValue.first.second
                from = newValue.second.first
                sweep = newValue.second.second
            }
        }

        func path(in rect: CGRect) -> Path {
            var path = Path()
            guard sweep > 0.01, outer > inner else { return path }
            let about = CGPoint(x: rect.midX, y: rect.midY)
            // Degrees round from the top, clockwise, as an angle from the trailing side
            let start = Angle.degrees(from - 90), end = Angle.degrees(from + sweep - 90)
            path.addArc(center: about, radius: outer, startAngle: start, endAngle: end, clockwise: false)
            path.addArc(center: about, radius: inner, startAngle: end, endAngle: start, clockwise: true)
            path.closeSubpath()
            return path
        }
    }

    // MARK: The glowing ring (an experiment)

    /// The ring as the owner's picture has it: a white rim raised off the dial, casting a wide soft shadow, a
    /// channel sunk in it that the rim casts into, small marks along the channel, and the score as a green band with rounded corners,
    /// deeper at its inside and brighter at its outside, lighter still at its end, whose light goes on along the
    /// channel past that end and dies away. Each part goes round with the score as the lime did.
    struct GlowRing: View {
        var inner: CGFloat
        var outer: CGFloat
        var from: Double
        var sweep: Double
        var edgeTurn: Double
        var limeInner: CGFloat
        var limeOuter: CGFloat
        var limeAt: Double
        var growsBack: Bool
        var lime: Double
        var shadow: Double = 0.25

        /// How far round the light goes past the band's end, and how far back along the band its end is lighter
        private static let glow = 64.0
        private static let lit = 46.0
        /// How far short of the channel's ends the band stops, in degrees
        private static let short = 0.8

        var body: some View {
            // The band's end that moves with the score, and which way round from it the channel is empty
            // The rim outside the channel is thick, as the picture's is: a sixth of the ring across
            let rim = max(ringEdge, (outer - inner) * 0.16)
            let channel = Band(inner: inner + ringEdge, outer: outer - rim, from: from + edgeTurn, sweep: sweep - edgeTurn * 2)
            // The band is in the channel, wall to wall, and stops just short of the channel's ends
            let limeInner = inner + ringEdge, limeOuter = outer - rim
            let first = max(growsBack ? limeAt - lime : limeAt, from + edgeTurn + Self.short)
            let last = min(growsBack ? limeAt : limeAt + lime, from + sweep - edgeTurn - Self.short)
            let tip = growsBack ? first : last
            // The light past the band's end dies away within what is left of the channel
            let glow = min(Self.glow, max(0.01, growsBack ? tip - from - edgeTurn : from + sweep - edgeTurn - tip))
            let band = RoundBand(inner: limeInner, outer: limeOuter, from: first, sweep: lime > 0.01 ? max(0, last - first) : 0, corner: (limeOuter - limeInner) * 0.11)
            // The picture's depth is in shadows as wide as the ring is, so they are set by its width
            let wide = outer - inner
            ZStack {
                // The rim, raised: its shadow falls wide and soft on the dial under it
                Band(inner: inner, outer: outer, from: from, sweep: sweep)
                    .fill(Ink.ring)
                    .shadow(color: Ink.ringShadow.opacity(shadow / 0.25 * 0.5), radius: wide * 0.1, x: 0, y: wide * 0.08) // Gap: the rim's close shadow, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                    .shadow(color: Ink.ringShadow.opacity(shadow / 0.25 * 0.7), radius: wide * 0.34, x: 0, y: wide * 0.3) // Gap: the picture's wide soft shadow under the rim, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                    // Not into the ring's middle, which is as high as the rim is
                    .mask(Outside(hole: inner).fill(style: FillStyle(eoFill: true)))
                channel.fill(Ink.channel)
                // The band's light going on past its end, drawn from the top and turned to the end
                Band(inner: limeInner, outer: limeOuter, from: -glow, sweep: glow)
                    .fill(
                        AngularGradient(
                            stops: [
                                .init(color: Ink.glowMid.opacity(0), location: 0), .init(color: Ink.glowMid.opacity(0.16), location: 0.45),
                                .init(color: Ink.glowMid.opacity(0.62), location: 1),
                            ],
                            center: .center, startAngle: .degrees(-90 - glow), endAngle: .degrees(-90)
                        )
                    )
                    .scaleEffect(x: growsBack ? 1 : -1)
                    .rotationEffect(.degrees(tip))
                    .opacity(lime > 0.01 ? 1 : 0)
                    .mask(channel)
                ChannelMarks(inner: inner + ringEdge, outer: outer - rim, from: from + edgeTurn, sweep: sweep - edgeTurn * 2)
                    .fill(Ink.channelTick)
                band.fill(
                    RadialGradient(
                        stops: [.init(color: Ink.glowDeep, location: 0), .init(color: Ink.glowMid, location: 0.55), .init(color: Ink.glowBright, location: 1)],
                        center: .center, startRadius: limeInner, endRadius: limeOuter
                    )
                )
                // Lighter toward the end that moves
                Band(inner: limeInner, outer: limeOuter, from: 0, sweep: Self.lit)
                    .fill(
                        AngularGradient(
                            stops: [.init(color: Ink.glowTip.opacity(0.6), location: 0), .init(color: Ink.glowTip.opacity(0), location: 1)],
                            center: .center, startAngle: .degrees(-90), endAngle: .degrees(-90 + Self.lit)
                        )
                    )
                    .scaleEffect(x: growsBack ? 1 : -1)
                    .rotationEffect(.degrees(tip))
                    .mask(band)
                // The channel is sunk under the rim, which casts into it over the band too: a soft shadow under
                // the edge above, and a finer one all the way round where the channel's walls are
                channel
                    .fill(
                        Ink.channelLight
                            .shadow(.inner(color: Ink.channelShade, radius: wide * 0.17, x: 0, y: wide * 0.13)) // Gap: the picture's shadow in the channel, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                            .shadow(.inner(color: Ink.channelWall, radius: wide * 0.05, x: 0, y: 0)) // Gap: the channel's walls, which is not a Shadow style. ds-lint-ignore: no_raw_shadow
                    )
                    .blendMode(.multiply)
            }
        }
    }

    /// Everything but a round hole about the middle: what a shadow is let fall on
    struct Outside: Shape {
        var hole: CGFloat

        var animatableData: CGFloat {
            get { hole }
            set { hole = newValue }
        }

        func path(in rect: CGRect) -> Path {
            var path = Path(rect.insetBy(dx: -rect.width, dy: -rect.height))
            path.addEllipse(in: CGRect(x: rect.midX - hole, y: rect.midY - hole, width: hole * 2, height: hole * 2))
            return path
        }
    }

    /// A band of a ring with its four corners rounded
    struct RoundBand: Shape {
        var inner: CGFloat
        var outer: CGFloat
        var from: Double
        var sweep: Double
        var corner: CGFloat

        var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, AnimatablePair<Double, AnimatablePair<Double, CGFloat>>> {
            get { AnimatablePair(AnimatablePair(inner, outer), AnimatablePair(from, AnimatablePair(sweep, corner))) }
            set {
                inner = newValue.first.first
                outer = newValue.first.second
                from = newValue.second.first
                sweep = newValue.second.second.first
                corner = newValue.second.second.second
            }
        }

        func path(in rect: CGRect) -> Path {
            var path = Path()
            guard sweep > 0.01, outer > inner, inner > 0 else { return path }
            let about = CGPoint(x: rect.midX, y: rect.midY)
            // No rounder than half the band's width, or half its length along its inside
            let round = min(corner, (outer - inner) / 2, CGFloat(sweep * .pi / 180) * inner / 2)
            let turnOut = Double(round / outer) * 180 / .pi, turnIn = Double(round / inner) * 180 / .pi
            let end = from + sweep
            func at(_ out: CGFloat, _ degrees: Double) -> CGPoint { FundDial.point(out: out, degrees: degrees, about: about) }
            path.move(to: at(outer, from + turnOut))
            path.addArc(center: about, radius: outer, startAngle: .degrees(from + turnOut - 90), endAngle: .degrees(end - turnOut - 90), clockwise: false)
            path.addArc(tangent1End: at(outer, end), tangent2End: at(outer - round, end), radius: round)
            path.addLine(to: at(inner + round, end))
            path.addArc(tangent1End: at(inner, end), tangent2End: at(inner, end - turnIn), radius: round)
            path.addArc(center: about, radius: inner, startAngle: .degrees(end - turnIn - 90), endAngle: .degrees(from + turnIn - 90), clockwise: true)
            path.addArc(tangent1End: at(inner, from), tangent2End: at(inner + round, from), radius: round)
            path.addLine(to: at(outer - round, from))
            path.addArc(tangent1End: at(outer, from), tangent2End: at(outer, from + turnOut), radius: round)
            path.closeSubpath()
            return path
        }
    }

    /// The small square marks along the middle of the channel, one every thirty degrees round from the top, each
    /// turned to the ring
    struct ChannelMarks: Shape {
        var inner: CGFloat
        var outer: CGFloat
        var from: Double
        var sweep: Double

        var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, AnimatablePair<Double, Double>> {
            get { AnimatablePair(AnimatablePair(inner, outer), AnimatablePair(from, sweep)) }
            set {
                inner = newValue.first.first
                outer = newValue.first.second
                from = newValue.second.first
                sweep = newValue.second.second
            }
        }

        func path(in rect: CGRect) -> Path {
            var path = Path()
            guard outer > inner else { return path }
            let about = CGPoint(x: rect.midX, y: rect.midY)
            let side = (outer - inner) * 0.085
            for degrees in stride(from: 0.0, to: 360, by: 30) {
                // Only those well inside the channel's ends
                let along = (degrees - from).truncatingRemainder(dividingBy: 360)
                let round = along < 0 ? along + 360 : along
                guard round > 10, round < sweep - 10 else { continue }
                let at = FundDial.point(out: (inner + outer) / 2, degrees: degrees, about: about)
                let mark = Path(CGRect(x: -side / 2, y: -side / 2, width: side, height: side))
                path.addPath(mark.applying(CGAffineTransform(translationX: at.x, y: at.y).rotated(by: CGFloat(degrees * .pi / 180))))
            }
            return path
        }
    }

    // MARK: The zoomed dial's minute track

    /// The finer minute track (the rim of 454:10540): its white, the line where it steps down, and a tick every
    /// two degrees, longer at each minute and longer and heavier at each five. `ground` is how much of its white
    /// is drawn; with `sides` at 1 only the ticks at its two sides are, fading towards its top and its foot, as
    /// the ring of ticks in the dial taken apart is seen
    struct Rim: View, Animatable {
        var ground: Double
        var sides: Double

        var animatableData: AnimatablePair<Double, Double> {
            get { AnimatablePair(ground, sides) }
            set {
                ground = newValue.first
                sides = newValue.second
            }
        }

        /// How much of a tick `degrees` round is seen in the dial taken apart: all of it within 24 degrees of
        /// the track's two sides (a little under the level), none beyond 40
        static func atSide(_ degrees: Double) -> Double {
            let from = min(abs(degrees - 98), abs(degrees - 262))
            return min(1, max(0, (40 - from) / 16))
        }

        var body: some View {
            Canvas { context, _ in
                let about = rim.middle
                if ground > 0.01 {
                    var under = context
                    under.opacity = ground
                    let disc = CGRect(x: about.x - rim.radius, y: about.y - rim.radius, width: rim.radius * 2, height: rim.radius * 2)
                    under.fill(Path(ellipseIn: disc), with: .color(Ink.rim))
                    under.stroke(Path(ellipseIn: disc.insetBy(dx: 0.25, dy: 0.25)), with: .color(Ink.rimEdge), lineWidth: 0.5) // Gap: the track's edge is 0.5, not the hairline
                    let step = CGRect(x: about.x - rim.step, y: about.y - rim.step, width: rim.step * 2, height: rim.step * 2)
                    under.stroke(Path(ellipseIn: step), with: .color(Ink.rimStep), lineWidth: 0.7) // Gap: the step's line is 0.7, not the hairline
                }
                for place in 0..<180 {
                    let degrees = Double(place) * 2
                    let five = place % 15 == 0, minute = place % 3 == 0
                    // Apart, only the minutes' ticks at the two sides are left, all of one short length and
                    // one weight
                    let shows = (1 - sides * (1 - Self.atSide(degrees))) * (minute ? 1 : 1 - sides)
                    guard shows > 0.01 else { continue }
                    let whole = five ? rim.five : minute ? rim.minute : rim.fine
                    let out = whole + (rim.inner + rim.apart - whole) * CGFloat(sides)
                    let weight = (five ? 1.7 : minute ? 0.9 : 0.75) * (1 - sides) + 0.7 * sides
                    var mark = Path()
                    mark.move(to: point(out: rim.inner, degrees: degrees, about: about))
                    mark.addLine(to: point(out: out, degrees: degrees, about: about))
                    var spot = context
                    spot.opacity = shows
                    spot.stroke(mark, with: .color(Ink.track), style: StrokeStyle(lineWidth: weight, lineCap: .butt)) // Gap: the ticks' own weights
                }
            }
            .frame(width: rim.side, height: rim.side)
            .accessibilityHidden(true)
        }
    }

    // MARK: A tilted part

    /// A disc tilted back, as the parts of the dial taken apart are: its top, an ellipse `squash` of the disc's
    /// height, and under it its edge, `wall` deep, in a line. Flat (`squash` 1, `wall` 0) it is a plain disc. A
    /// `hole` is drawn in its top, `down` from its middle.
    struct Slab: View {
        let radius: CGFloat
        var squash: CGFloat
        var wall: CGFloat
        let top: Color
        let hole: (down: CGFloat, across: CGFloat, deep: CGFloat)?

        var body: some View {
            ZStack {
                SlabSide(squash: squash, wall: wall)
                    .fill(Ink.slabSide)
                SlabSide(squash: squash, wall: wall)
                    .stroke(Ink.slabLine, lineWidth: 0.4) // Gap: the line round a tilted part is 0.4, not the hairline
                SlabSide(squash: squash, wall: 0)
                    .fill(top)
                SlabSide(squash: squash, wall: 0)
                    .stroke(Ink.slabLine.opacity(0.7), lineWidth: 0.4) // Gap: the line round a tilted part is 0.4, not the hairline
                if let hole {
                    Ellipse()
                        .fill(Ink.holeFill)
                        .overlay(Ellipse().stroke(Ink.holeRim, lineWidth: 0.4)) // Gap: the hole's rim is 0.4, not the hairline
                        .frame(width: hole.across * 2, height: hole.deep * 2)
                        .offset(y: hole.down)
                }
            }
            .frame(width: radius * 2, height: radius * 2)
            .accessibilityHidden(true)
        }
    }

    /// A tilted disc's outline with its edge: the ellipse of its top about the middle of the frame, and the same
    /// ellipse `wall` lower, joined down their sides
    struct SlabSide: Shape {
        var squash: CGFloat
        var wall: CGFloat

        var animatableData: AnimatablePair<CGFloat, CGFloat> {
            get { AnimatablePair(squash, wall) }
            set {
                squash = newValue.first
                wall = newValue.second
            }
        }

        func path(in rect: CGRect) -> Path {
            let across = rect.width / 2, deep = across * squash
            let top = CGRect(x: rect.midX - across, y: rect.midY - deep, width: across * 2, height: deep * 2)
            guard wall > 0.01 else { return Path(ellipseIn: top) }
            var path = Path()
            // Over the top's far half, down the trailing side, back under the lower ellipse's near half, and up
            path.addArc(center: .zero, radius: 1, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false, transform: CGAffineTransform(translationX: rect.midX, y: rect.midY).scaledBy(x: across, y: deep))
            path.addLine(to: CGPoint(x: rect.midX + across, y: rect.midY + wall))
            path.addArc(center: .zero, radius: 1, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false, transform: CGAffineTransform(translationX: rect.midX, y: rect.midY + wall).scaledBy(x: across, y: deep))
            path.closeSubpath()
            return path
        }
    }

    // MARK: The rank's "1"

    /// The frame's numeral (433:5158), as its picture has it: a slab-footed 1 with a straight flag, traced round
    /// its outline in 29 places
    struct One: Shape {
        private static let outline: [(CGFloat, CGFloat)] = [
            (0.542, 0.000), (0.696, 0.000), (0.701, 0.003), (0.696, 0.087), (0.696, 0.827), (0.701, 0.851), (0.722, 0.880),
            (0.767, 0.898), (0.800, 0.903), (0.998, 0.904), (1.000, 0.997), (0.995, 1.000), (0.214, 1.000), (0.002, 1.000),
            (0.000, 0.908), (0.005, 0.903), (0.214, 0.903), (0.249, 0.898), (0.283, 0.886), (0.306, 0.866), (0.314, 0.853),
            (0.321, 0.825), (0.321, 0.219), (0.314, 0.213), (0.297, 0.216), (0.007, 0.337), (0.000, 0.335), (0.002, 0.219),
            (0.347, 0.076),
        ]

        func path(in rect: CGRect) -> Path {
            var path = Path()
            for (place, spot) in Self.outline.enumerated() {
                let point = CGPoint(x: rect.minX + spot.0 * rect.width, y: rect.minY + spot.1 * rect.height)
                if place == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            path.closeSubpath()
            return path
        }
    }
}

/// A coin's two sides as it turns about its upright by `angle` degrees (turned by the caller): the front while it
/// faces forward, the back once it has turned past edge on. The back is drawn mirrored, so that the turn shows it
/// the right way round.
private struct CoinFaces<Front: View, Back: View>: View, Animatable {
    var angle: Double
    let front: Front
    let back: Back

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    var body: some View {
        let facing = (angle.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        let showsBack = facing >= 90 && facing < 270
        ZStack {
            front.opacity(showsBack ? 0 : 1)
            back
                .scaleEffect(x: -1, y: 1, anchor: UnitPoint(x: FundDial.middle.x / FundRankBadge.side, y: FundDial.middle.y / FundRankBadge.side))
                .opacity(showsBack ? 1 : 0)
        }
    }
}

/// A drag on the view it is behind, from a pan on the page's scroll view (as the cards' swipe is,
/// `RightSwipeAttach`). It begins only on the view, and only when `begins` says so of where the finger is on the
/// view and the way it is going; otherwise the drag is the page's scroll's. Gives where the finger is on the view
/// and how far across it has gone, and on letting go how far across and its speed across.
private struct DialDragAttach: UIViewRepresentable {
    let begins: (CGPoint, CGVector) -> Bool
    let onChanged: (CGPoint, CGFloat) -> Void
    let onEnded: (CGFloat, CGFloat) -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> AnchorView {
        let view = AnchorView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        view.coordinator = context.coordinator
        return view
    }

    func updateUIView(_ view: AnchorView, context: Context) {
        context.coordinator.begins = begins
        context.coordinator.onChanged = onChanged
        context.coordinator.onEnded = onEnded
    }

    final class AnchorView: UIView {
        weak var coordinator: Coordinator?
        override func didMoveToWindow() {
            super.didMoveToWindow()
            coordinator?.attach(to: self)
        }
        override func layoutSubviews() {
            super.layoutSubviews()
            coordinator?.attach(to: self)
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var begins: (CGPoint, CGVector) -> Bool = { _, _ in false }
        var onChanged: (CGPoint, CGFloat) -> Void = { _, _ in }
        var onEnded: (CGFloat, CGFloat) -> Void = { _, _ in }
        private weak var anchor: UIView?
        private var pan: UIPanGestureRecognizer?

        func attach(to anchor: UIView) {
            guard pan == nil, anchor.window != nil else { return }
            var v: UIView? = anchor.superview
            while let view = v, !(view is UIScrollView) { v = view.superview }
            let scrollView = v as? UIScrollView
            guard let host = scrollView ?? anchor.window else { return }
            self.anchor = anchor
            let pan = UIPanGestureRecognizer(target: self, action: #selector(handle(_:)))
            pan.delegate = self
            host.addGestureRecognizer(pan)
            scrollView?.panGestureRecognizer.require(toFail: pan)
            self.pan = pan
        }

        @objc private func handle(_ pan: UIPanGestureRecognizer) {
            let dx = pan.translation(in: pan.view).x
            switch pan.state {
            case .began, .changed: onChanged(anchor.map { pan.location(in: $0) } ?? .zero, dx)
            case .ended, .cancelled, .failed: onEnded(dx, pan.velocity(in: pan.view).x)
            default: break
            }
        }

        func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
            guard let pan = gesture as? UIPanGestureRecognizer, let anchor, !WidgetGestures.suspended else { return false }
            let place = pan.location(in: anchor)
            guard anchor.bounds.insetBy(dx: -12, dy: -12).contains(place) else { return false }
            // Which way the finger is going: by how far it has gone, or, when that still reads nothing as the pan
            // asks to begin, by its speed
            let t = pan.translation(in: pan.view)
            let way = t == .zero ? pan.velocity(in: pan.view) : t
            return begins(place, CGVector(dx: way.x, dy: way.y))
        }

        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            false
        }
    }
}

#Preview {
    FundRankBadge()
        .padding()
}
