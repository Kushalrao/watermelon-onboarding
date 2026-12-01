import SwiftUI

/// A tab of a bar at the foot of a page (`FloatingTabBar`): its name, and its icon, an SF Symbol's name or an
/// image set's (drawn as a template, in the name's colour)
protocol BarTab: Hashable {
    var title: String { get }
    var icon: BarTabIcon { get }
}

enum BarTabIcon {
    case symbol(String)
    case image(String)
}

/// One of the app's three tabs. The profile was a fourth; it is now on the homepage, at its top trailing corner
/// (`ProfileButton`)
enum AppTab: String, CaseIterable, Identifiable, BarTab {
    case home = "Homepage"
    case portfolio = "Portfolio"
    case chats = "Chats"

    var id: String { rawValue }
    var title: String { rawValue }
    var icon: BarTabIcon { .symbol(symbol) }

    /// The tab's icon, an SF Symbol in outline
    var symbol: String {
        switch self {
        case .home: "house"
        case .portfolio: "chart.pie"
        case .chats: "bubble.left"
        }
    }

    /// The tab the app opens on: the first, or the one named after `-tab` ("portfolio", "chats")
    static let atLaunch: AppTab = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-tab"), i + 1 < args.count else { return .home }
        return allCases.first { "\($0)" == args[i + 1].lowercased() } ?? .home
    }()
}

/// The app under its three tabs: the homepage (`HomeV5View`), the portfolio (`AppPortfolioPage`: a card each for
/// the mutual funds and the fixed deposits, which open their own pages over the tabs) and the chats (`HomeView`,
/// the Chats page). The profile, which no frame draws yet, is
/// behind a round button at the homepage's top trailing corner, and is pushed in over the tabs.
/// The bar (`FloatingTabBar`) floats over the foot of whichever is up, and the advisor's pill ("Ask your advisor",
/// `advisorBar`) over the bar, on every tab. A page keeps its place while another is up: each is made when its tab
/// is first chosen and stays.
struct AppTabsView: View {
    /// The screen's safe area: the pages here are laid out over the whole screen, as the homepage is
    let insets: EdgeInsets
    var onOpenFund: () -> Void = {}
    /// The advisor's pill was tapped: the chat window opens out of where it is on screen
    var onOpenChat: (CGRect) -> Void = { _ in }

    @State private var tab = AppTab.atLaunch
    /// The tabs whose pages have been made
    @State private var made: Set<AppTab> = [AppTab.atLaunch]
    /// A page over the tabs has asked for the homepage
    @Environment(\.homeAsked) private var homeAsked
    /// The bar is being carried to or from the mutual funds' (`AppFootNav`), and this one is not drawn meanwhile
    @Environment(\.footCarried) private var footCarried
    /// The profile is pushed over the tabs
    @State private var showsProfile = false

    private static let push = Animation.spring(response: 0.45, dampingFraction: 0.92)
    /// How far above the foot of the screen the advisor's pill starts: the tabs' bar is 64 tall and 21 above the
    /// foot, and the pill, 53 tall, is 9 above the bar
    private static let pillRise: CGFloat = 147

    var body: some View {
        ZStack {
            ForEach(AppTab.allCases) { each in
                if made.contains(each) {
                    page(each)
                        .opacity(each == tab ? 1 : 0)
                        .allowsHitTesting(each == tab)
                        .accessibilityHidden(each != tab)
                }
            }
        }
        // The pages draw no bar of their own under the tabs
        .environment(\.underAppTabs, true)
        .environment(\.openProfile) {
            guard !showsProfile else { return }
            withAnimation(Self.push) { showsProfile = true }
        }
        // The advisor's pill is over the tabs on every one of them, between the bar's own edges, as Muse's message
        // field is over its tabs. A tap on it opens a new chat in the chat window, on these pages only: on the
        // pages under them it brings up the composer, as it did
        .advisorBar(pillRise: Self.pillRise, pillInset: SpacingScale.spaceXl, carried: footCarried, onPillTap: onOpenChat)
        .overlay(alignment: .bottom) {
            FloatingTabBar(tabs: AppTab.allCases, tab: tab, choose: choose)
                .padding(.horizontal, SpacingScale.spaceXl)
                .padding(.bottom, SpacingScale.spaceXl)
                .accessibilityHidden(showsProfile)
                .opacity(footCarried ? 0 : 1)
                .transaction(value: footCarried) { $0.animation = nil }
        }
        .preference(key: AppTabKey.self, value: tab)
        .onChange(of: homeAsked) {
            made.insert(.home)
            tab = .home
        }
        .overlay {
            ZStack {
                // iOS push: the profile comes in from the trailing edge, over the page and the bar, from the
                // homepage's button
                if showsProfile {
                    ProfilePage {
                        withAnimation(Self.push) { showsProfile = false }
                    }
                    .safeAreaPadding(insets)
                    .transition(.move(edge: .trailing))
                }
            }
        }
    }

    @ViewBuilder private func page(_ tab: AppTab) -> some View {
        switch tab {
        case .home:
            HomeV5View(onOpenFund: onOpenFund)
        case .portfolio:
            AppPortfolioPage()
                .safeAreaPadding(.top, insets.top)
        case .chats:
            HomeView(onOpenFund: onOpenFund)
        }
    }

    private func choose(_ each: AppTab) {
        guard each != tab else { return }
        Haptics.tabTop()
        made.insert(each)
        withAnimation(FloatingTabBar<AppTab>.slide) { tab = each }
    }
}

/// The app's tab bar, after the one in Meta's Muse app: a pale capsule floating over the foot of the page, 21 in
/// from the screen's sides and its foot, its tabs sharing its width, and the chosen one on a capsule that slides to
/// whichever is chosen next. Muse's tabs are icons alone, the chosen one on pale grey; here each has its name under
/// its icon, and the chosen one is in white on black. The mutual funds homepage has the same bar for its own
/// three tabs.
struct FloatingTabBar<Tab: BarTab>: View {
    let tabs: [Tab]
    let tab: Tab
    let choose: (Tab) -> Void

    @Namespace private var chosenGround

    /// The chosen tab's ground going from one tab to the next
    static var slide: Animation { .spring(response: 0.36, dampingFraction: 0.82) }

    var body: some View {
        Surface(surface: .surfaceWidget, shape: .capsule, border: .borderSubtle, shadow: .token(.shadow2)) {
            Stack(direction: .horizontal, gap: .spaceNone, padding: .spaceXs) {
                ForEach(tabs, id: \.self) { each in
                    slot(each)
                }
            }
            // One ground, under every tab's icon and name, which takes the chosen tab's place
            .background {
                Capsule()
                    .fill(ColorScale.surfaceInverse)
                    .matchedGeometryEffect(id: tab, in: chosenGround, isSource: false)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Tabs")
    }

    private func slot(_ each: Tab) -> some View {
        let chosen = each == tab
        return Stack(gap: .spaceNone, alignment: .center) {
            Group {
                switch each.icon {
                case .symbol(let name):
                    Image(systemName: name)
                        .font(.system(size: 20)) // ds-lint-ignore: no_hand_set_type (an SF Symbol's size)
                case .image(let name):
                    Image(name)
                        .renderingMode(.template)
                }
            }
            .foregroundStyle(chosen ? ColorScale.contentOnColor : ColorScale.contentPrimary)
            .frame(width: 28, height: 26)
            DsText(each.title, variant: .lb2, color: chosen ? .contentOnColor : .contentPrimary)
                .fixedSize()
        }
        .frame(maxWidth: .infinity)
        .frame(height: 54)
        .matchedGeometryEffect(id: each, in: chosenGround)
        .contentShape(Capsule())
        .onTapGesture { choose(each) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(each.title)
        .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
    }
}

/// The way to the profile, at the homepage's top trailing corner: a white round with the first letter of who the
/// app is talking to, since there is no picture of them
struct ProfileButton: View {
    @Environment(\.openProfile) private var openProfile

    var body: some View {
        Button {
            Haptics.tap()
            openProfile()
        } label: {
            Surface(surface: .surfaceWidget, shape: .capsule, border: .borderSubtle, shadow: .token(.shadow1)) {
                DsText(String(AppUser.name.prefix(1)), variant: .h6)
                    .frame(width: 41, height: 41)
            }
            // The tap target is 44
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Profile")
    }
}

/// The profile, which no frame draws yet: a back button, its name, and who the app is talking to
private struct ProfilePage: View {
    let onBack: () -> Void

    var body: some View {
        Stack(gap: .spaceNone, alignment: .leading) {
            // The chat window's back button (`ChatHeader`), in the same place: its drawing carries its own soft
            // shadow, 237.3 around the 45, with the round 3.7 above the drawing's middle
            Button {
                Haptics.tap()
                onBack()
            } label: {
                Image("ChatBack")
                    .resizable()
                    .frame(width: 237.302, height: 237.302)
                    .offset(y: 3.698)
                    .allowsHitTesting(false)
                    .frame(width: 45, height: 57)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")
            .frame(height: 63)
            .padding(.leading, SpacingScale.spaceMdLg)
            Stack(gap: .space3xl, alignment: .leading) {
                DsText("Profile", variant: .h2)
                    .accessibilityAddTraits(.isHeader)
                Surface(surface: .surfaceWidget, radius: .radius23, border: .borderSubtle) {
                    Stack(direction: .horizontal, gap: .spaceMdLg, padding: .spaceLg, alignment: .center) {
                        Surface(surface: .surfaceSunken2, shape: .capsule) {
                            DsText(String(AppUser.name.prefix(1)), variant: .h5)
                                .frame(width: 51, height: 51)
                        }
                        .accessibilityHidden(true)
                        DsText(AppUser.name, variant: .h5)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, SpacingScale.spaceLg)
            .padding(.top, SpacingScale.spaceMd)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(ColorScale.surfaceBase.ignoresSafeArea())
    }
}

private struct OpenProfileKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    /// Pushes the profile in over the app's tabs (the homepage's round button)
    var openProfile: () -> Void {
        get { self[OpenProfileKey.self] }
        set { self[OpenProfileKey.self] = newValue }
    }
}

private struct UnderAppTabsKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// The page is under the app's tabs, whose bar is at its foot in place of the page's own
    var underAppTabs: Bool {
        get { self[UnderAppTabsKey.self] }
        set { self[UnderAppTabsKey.self] = newValue }
    }
}
