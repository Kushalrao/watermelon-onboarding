import UIKit
import XCTest
@testable import MutualFundsPrototype

/// The bundled list of active mutual funds reads, is whole, and can be searched and sorted into its classes.
final class MutualFundCatalogueTests: XCTestCase {
    func testTheListIsWhole() {
        XCTAssertEqual(MutualFundCatalogue.funds.count, 1150)
        XCTAssertEqual(Set(MutualFundCatalogue.funds.map(\.id)).count, 1150, "scheme codes are unique")
        XCTAssertEqual(MutualFundCatalogue.assetClasses, ["Equity", "Debt", "Hybrid", "Solution oriented", "Life cycle"])
        XCTAssertEqual(MutualFundCatalogue.amcs.count, 54)
        XCTAssertEqual(MutualFundCatalogue.categories().count, 43, "44 class-and-category pairs; \"Sectoral Fund\" is in two classes")
    }

    func testNamesDropTheirPlanAndOption() {
        for fund in MutualFundCatalogue.funds {
            XCTAssertFalse(fund.name.localizedCaseInsensitiveContains("direct"), fund.name)
            XCTAssertFalse(fund.name.isEmpty)
        }
        XCTAssertEqual(MutualFundCatalogue.fund(code: 119835)?.name, "SBI Contra Fund")
        XCTAssertEqual(MutualFundCatalogue.fund(code: 119835)?.house, "SBI")
    }

    func testFilters() {
        XCTAssertEqual(MutualFundCatalogue.funds(assetClass: "Equity").count, 576)
        XCTAssertEqual(MutualFundCatalogue.funds(category: "Small Cap Fund").count, 37)
        XCTAssertEqual(MutualFundCatalogue.funds(assetClass: "Debt", category: "Liquid Fund").count, 40)
        XCTAssertEqual(MutualFundCatalogue.funds(amc: "ICICI Prudential Mutual Fund").count, 64)
        XCTAssertEqual(MutualFundCatalogue.categories(in: "Hybrid").first, "Arbitrage Fund")
    }

    func testSearch() {
        XCTAssertEqual(MutualFundCatalogue.search("hdfc small cap").first?.name, "HDFC Small Cap Fund")
        XCTAssertEqual(MutualFundCatalogue.search("parag flexi").first?.name, "Parag Parikh Flexi Cap Fund")
        XCTAssertTrue(MutualFundCatalogue.search("liquid").allSatisfy { $0.category.contains("Liquid") || $0.name.localizedCaseInsensitiveContains("liquid") })
        XCTAssertTrue(MutualFundCatalogue.search("").isEmpty)
        XCTAssertTrue(MutualFundCatalogue.search("zzzz").isEmpty)
        XCTAssertLessThanOrEqual(MutualFundCatalogue.search("fund", limit: 10).count, 10)
    }

    func testEveryCategoryHasFundsAndADrawing() {
        let categories: [FundCategory] = [.equity, .debt, .hybrid, .smallCap, .midCap, .largeCap, .liquid, .banking, .technology, .realEstate, .performingSmallCap,
                                          .infrastructure, .pharma, .fmcg, .energy, .automobile, .commodities]
        for category in categories {
            XCTAssertFalse(category.funds.isEmpty, "\(category.title) has no funds")
            XCTAssertNotNil(UIImage(named: category.art), "\(category.art) is not an image set")
            // The page's line and its pill's question are the category's own, not its count of funds
            XCTAssertNotEqual(category.invests, category.noun, "\(category.id) has no line of its own")
            XCTAssertFalse(category.asks.isEmpty)
        }
        XCTAssertEqual(FundCategory.smallCap.funds.count, 37)
        XCTAssertEqual(FundCategory.performingSmallCap.invests, "smaller companies")
        XCTAssertEqual(FundCategory.performingSmallCap.asks, "small cap")
        for image in ["MFCatTop", "MFCatAsk", "MFExploreChevronDown", "MFExploreGrid"] {
            XCTAssertNotNil(UIImage(named: image), "\(image) is not an image set")
        }
        XCTAssertEqual(FundCategory.banking.funds.count, 27, "funds of Bank of India are not banking funds for their house's name")
        // The better three-year return comes first, and funds too young to have one come last
        let ranked = FundCategory.equity.funds
        let returns = ranked.compactMap(\.threeYear)
        XCTAssertEqual(returns, returns.sorted(by: >))
        XCTAssertNil(ranked.last?.threeYear)
        for kind in ["Equity", "Banking", "Small cap", "Debt", "Real estate", "Mid cap", "Liquid", "Large cap", "Technology", "Equity funds", "Hybrid funds"] {
            XCTAssertNotNil(FundCategory.named(kind), "\(kind) opens no category")
        }
    }

    func testScoresAndRows() {
        XCTAssertTrue(MutualFundCatalogue.funds.allSatisfy { (1...5).contains($0.score) })
        XCTAssertEqual(MutualFundCatalogue.fund(code: 119835)?.kindLine, "Direct • Equity • Contra")
        XCTAssertEqual(MutualFundCatalogue.funds(category: "ELSS").first?.kindLine, "Direct • Equity • ELSS")
        let page = MutualFund.listed(MutualFundCatalogue.fund(code: 119835)!)
        XCTAssertEqual(page.name, "SBI Contra Fund")
        XCTAssertEqual(page.facts.first?.value, "Rs427.90")
        XCTAssertEqual(page.series.count, 141)
    }

    func testTheHomepageListsRealFunds() {
        let lists = [MutualFundsHomeV2View.ranked, MutualFundsHomeV2View.midCaps, MutualFundsHomeV2View.infrastructure, MutualFundsHomeV2View.rising]
        for list in lists {
            XCTAssertEqual(list.count, 3)
            XCTAssertTrue(list.allSatisfy { MutualFundCatalogue.fund(code: $0.id) != nil })
        }
        XCTAssertEqual(Set(lists.joined().map(\.id)).count, 12, "no fund is in two of the homepage's short lists")
        // "All mutual funds" is the top of the small caps' page
        XCTAssertEqual(MutualFundsHomeV2View.all, Array(FundCategory.smallCap.funds.prefix(8)))
        XCTAssertEqual(MutualFundsHomeV2View.ranked, Array(FundCategory.smallCap.funds.prefix(3)), "the ranked card is the top of the page it opens")
        XCTAssertTrue(MutualFundsHomeV2View.midCaps.allSatisfy { $0.category == "Mid Cap Fund" })
        XCTAssertTrue(MutualFundsHomeV2View.infrastructure.allSatisfy { $0.name.localizedCaseInsensitiveContains("infra") })
        XCTAssertEqual(FundCategory.infrastructure.funds.count, 19)
    }

    func testAFundsPage() {
        // The frame's chart runs from about Rs37.2 to Rs41.7 and is marked at 37, 39, (41,) 43
        let drawn = MutualFund.scale(low: 37.24, high: 41.67)
        XCTAssertEqual(drawn.base, 37)
        XCTAssertEqual(drawn.step, 2)
        XCTAssertEqual(drawn.decimals, 0)
        let wide = MutualFund.scale(low: 301, high: 537.11)
        XCTAssertEqual(wide.base, 300)
        XCTAssertEqual(wide.step, 100)
        let fine = MutualFund.scale(low: 10.412, high: 10.451)
        XCTAssertLessThanOrEqual(fine.base, 10.412)
        XCTAssertGreaterThan(fine.decimals, 0)
        // The drawn fund is as the frame writes it
        XCTAssertEqual(MutualFund.kotak.rating, 4.7)
        XCTAssertEqual(MutualFund.kotak.charges.map(\.value), ["0.51%", "None", "0.005%", "0.005%"])
        XCTAssertEqual(MutualFund.kotak.span, "3Y")
        // Any other fund's charges take their expense ratio from Basics, and every sector has a drawing
        for listed in MutualFundCatalogue.funds.prefix(200) {
            let page = MutualFund.listed(listed)
            XCTAssertEqual(page.charges.first?.value, page.fact("Expense ratio"))
            XCTAssertEqual(page.sectors.count, 5)
            // The pop-up of holdings lists all twenty, each with a logo and a sector, the largest first
            XCTAssertEqual(page.holdings.count, 20)
            XCTAssertTrue(page.holdings.allSatisfy { !$0.sector.isEmpty && UIImage(named: $0.logo) != nil })
            XCTAssertEqual(page.holdings.map(\.share), page.holdings.map(\.share).sorted(by: >))
            for sector in page.sectors {
                XCTAssertNotNil(MutualFund.sectorArt[sector.name].flatMap { UIImage(named: $0) }, "\(sector.name) has no drawing")
            }
            XCTAssertEqual(page.rating, listed.score)
            XCTAssertEqual(page.series.count, 141)
            XCTAssertEqual(page.span, listed.threeYear != nil ? "3Y" : listed.oneYear != nil ? "1Y" : "All")
        }
        for image in ["MFDetailBack", "MFDetailUp", "MFDetailExpand", "MFDetailAvatar"] {
            XCTAssertNotNil(UIImage(named: image), "\(image) is not an image set")
        }
    }

    func testAFundsCardsAreWidgets() {
        // A card on a fund's page can be held and sent to the advisor: it knows its fund, its title and its questions
        let listed = MutualFundCatalogue.fund(code: 119835)!
        let sections: [FundContext.FundSection] = [.growth, .basics, .holdings, .sectors, .charges, .managers]
        for section in sections {
            let card = FundContext.fundCard(listed.name, section)
            XCTAssertEqual(card.fund?.name, "SBI Contra Fund")
            XCTAssertEqual(card.title, section.title)
            XCTAssertEqual(card.subtitle, "SBI Contra Fund")
            XCTAssertEqual(card.questions.count, 2)
            XCTAssertNotNil(UIImage(named: card.icon), "\(card.icon) is not an image set")
        }
        XCTAssertEqual(FundContext.fundCard(MutualFund.kotak.name, .holdings).fund?.house, "Kotak Mahindra")
        XCTAssertNil(FundContext.fundCard("No such fund", .holdings).fund)
        // The sectors' pop-up names the holdings in each sector
        XCTAssertEqual(MutualFund.kotak.companies(in: "Banking"), "HDFC Bank, ICICI Bank, SBI")
        XCTAssertEqual(MutualFund.kotak.companies(in: "Nowhere"), "Equity")
        // The bar's pill writes the fund's name without the house it has just written over it
        XCTAssertEqual(MutualFund.kotak.shortName, "Cap - Direct Growth")
        XCTAssertEqual(MutualFund.listed(listed).shortName, "Contra Fund")
        XCTAssertEqual(MutualFund.listed(MutualFundCatalogue.search("parag flexi").first!).shortName, "Parag Parikh Flexi Cap Fund")
    }

    func testTheExplorePagesKindsAndSearch() {
        // The kinds the page's chips and search offer open pages with funds on them
        for kind in MutualFundsHomeV2View.kinds {
            XCTAssertNotNil(FundCategory.named(kind.title), "\(kind.title) opens no category")
            XCTAssertNotNil(UIImage(named: kind.orb))
        }
        // A category's page narrows its funds by every word typed, in the name or the house
        let small = FundCategory.smallCap.funds
        XCTAssertEqual(small.filter { $0.matches("") }.count, small.count)
        XCTAssertEqual(small.filter { $0.matches("hdfc") }.map(\.name), ["HDFC Small Cap Fund"])
        XCTAssertEqual(small.filter { $0.matches("  SMALL  bandhan ") }.map(\.name), ["Bandhan Small Cap Fund"])
        XCTAssertTrue(small.filter { $0.matches("zzzz") }.isEmpty)
    }

    func testEveryLogoIsInTheApp() {
        for (amc, logo) in MutualFundCatalogue.logos {
            XCTAssertTrue(MutualFundCatalogue.amcs.contains(amc), "\(amc) is not a fund house in the list")
            XCTAssertNotNil(UIImage(named: logo), "\(logo) is not an image set")
        }
        // Every house in the list has one, and so do the frame's two that the list has no fund from
        for amc in MutualFundCatalogue.amcs {
            XCTAssertNotNil(MutualFundCatalogue.logos[amc], "\(amc) has no logo")
        }
        for extra in ["MFHomeAngelOne", "MFHomeILFS"] {
            XCTAssertNotNil(UIImage(named: extra), "\(extra) is not an image set")
        }
    }

    /// A list's returns over the stretch picked: the catalogue's own where it has them, the headline at three
    /// years, and the same sample figure every time for the two stretches it has none for
    func testReturnsOverAPeriod() throws {
        let fund = try XCTUnwrap(MutualFundCatalogue.funds.first { $0.threeYear != nil && $0.fiveYear != nil && $0.oneYear != nil })
        XCTAssertEqual(fund.returned(over: .threeYears), fund.headline)
        XCTAssertEqual(fund.returned(over: .oneYear), fund.oneYear)
        XCTAssertEqual(fund.returned(over: .fiveYears), fund.fiveYear)
        XCTAssertEqual(fund.returned(over: .all), fund.sinceInception)
        XCTAssertEqual(fund.returned(over: .oneMonth), fund.returned(over: .oneMonth))
        XCTAssertNotNil(fund.returned(over: .sixMonths))
        let young = try XCTUnwrap(MutualFundCatalogue.funds.first { $0.fiveYear == nil })
        XCTAssertNil(young.returned(over: .fiveYears))
        XCTAssertEqual(FundPeriod.allCases.map(\.rawValue), ["1M", "6M", "1Y", "3Y", "5Y", "ALL"])
    }

    /// Search finds Direct plans, and Regular ones where "regular" is typed: the same funds, each costing more,
    /// with a page that says so and leads to the Direct plan's
    func testRegularPlansThroughSearch() throws {
        let direct = MutualFundCatalogue.search("hdfc small")
        XCTAssertFalse(direct.isEmpty)
        XCTAssertTrue(direct.allSatisfy { !$0.regular && $0.kindLine.hasPrefix("Direct • ") })
        for typed in ["hdfc small regular", "regular hdfc small", "hdfc small reg"] {
            let regular = MutualFundCatalogue.search(typed)
            XCTAssertEqual(regular.map(\.id), direct.map(\.id), typed)
            XCTAssertTrue(regular.allSatisfy { $0.regular && $0.kindLine.hasPrefix("Regular • ") }, typed)
        }
        XCTAssertEqual(MutualFundCatalogue.search("regular", limit: 50).count, 50)
        XCTAssertTrue(MutualFundCatalogue.search("re").allSatisfy { !$0.regular })

        let plan = try XCTUnwrap(direct.first { $0.threeYear != nil }).regularPlan
        let listed = try XCTUnwrap(MutualFundCatalogue.fund(code: plan.id))
        XCTAssertTrue((0.2...1.1).contains(listed.regularCost))
        XCTAssertEqual(try XCTUnwrap(plan.threeYear), try XCTUnwrap(listed.threeYear) - listed.regularCost, accuracy: 0.0001)
        XCTAssertEqual(plan.regularPlan, plan)

        let page = MutualFund.listed(plan)
        XCTAssertTrue(page.regular)
        XCTAssertEqual(page.title, listed.name)
        XCTAssertNotEqual(page.id, MutualFund.listed(listed).id)
        let directPage = try XCTUnwrap(page.directPlan)
        XCTAssertFalse(directPage.regular)
        XCTAssertEqual(directPage.name, page.name)
        XCTAssertNil(directPage.directPlan)
        let cost = { (fund: MutualFund) in Double(fund.fact("Expense ratio").dropLast()) ?? 0 }
        XCTAssertEqual(cost(page), cost(directPage) + listed.regularCost, accuracy: 0.011)
        XCTAssertTrue(page.returning(12).regular)
        for image in ["MFRegularClose", "MFRegularChevron"] {
            XCTAssertNotNil(UIImage(named: image), "\(image) is not an image set")
        }
    }

    /// The portfolio page (137:28193): the frame's eight funds, each with its house's logo, and the list's own fund
    /// behind every one the list has
    func testThePortfolioPage() throws {
        let holdings = MutualFundPortfolioView.holdings
        XCTAssertEqual(holdings.count, 8)
        XCTAssertEqual(Set(holdings.map(\.id)).count, 8)
        for holding in holdings {
            let logo = try XCTUnwrap(MutualFundCatalogue.logos[holding.house], holding.house)
            XCTAssertNotNil(UIImage(named: logo), logo)
            XCTAssertFalse(holding.name.contains("\n"))
            if holding.code != nil {
                let fund = try XCTUnwrap(holding.listed, holding.name)
                XCTAssertEqual(fund.name, holding.name)
                XCTAssertEqual(fund.amc, holding.house)
            }
        }
        // Two of the frame's funds are not in the list of active funds
        XCTAssertEqual(holdings.filter { $0.code == nil }.map(\.name), ["Motilal Oswal Midcap Fund", "Kotak Nifty Midcap 150 Momentum 50 Index Fund"])
        for drawing in ["MFHome2Search", "MFExploreGrid", "MFInvestChevron", "MFDetailMore", "MFDetailAvatar", "MFCatBack"] {
            XCTAssertNotNil(UIImage(named: drawing), drawing)
        }
        // The chart's two lines, from the frame's own: the same number of readings, and worth over what was put in
        // at the end
        XCTAssertEqual(PortfolioHistory.worth.count, 199)
        XCTAssertEqual(PortfolioHistory.invested.count, 199)
        XCTAssertGreaterThan(try XCTUnwrap(PortfolioHistory.worth.last), try XCTUnwrap(PortfolioHistory.invested.last))
        // What is held of a fund (232:18617): what its row says, and from that what was put in and the gain
        XCTAssertEqual(MutualFundPortfolioView.rupees(342_300), "Rs3,42,300")
        XCTAssertEqual(MutualFundPortfolioView.rupees(98_760), "Rs98,760")
        XCTAssertEqual(MutualFundPortfolioView.rupees(-10_382), "-Rs10,382")
        XCTAssertEqual(MutualFundPortfolioView.rupees(950), "Rs950")
        let kotak = holdings[2]
        XCTAssertEqual(kotak.rupees, 142_300)
        XCTAssertEqual(kotak.invested, 152_682)
        XCTAssertEqual(kotak.returns, -10_382)
        for holding in holdings {
            XCTAssertEqual(MutualFundPortfolioView.rupees(holding.rupees), holding.worth)
            XCTAssertEqual(holding.returns >= 0, holding.up, holding.name)
        }
        // The tabs, in the bar's order
        XCTAssertEqual(MutualFundsHomeV2View.Tab.allCases.map(\.rawValue), ["All", "Portfolio", "For you"])
    }

    /// The app's three tabs, in their order, each with its name and an icon there is
    func testTheAppsTabs() {
        XCTAssertEqual(AppTab.allCases.map(\.rawValue), ["Homepage", "Portfolio", "Chats"])
        for tab in AppTab.allCases {
            XCTAssertNotNil(UIImage(systemName: tab.symbol), "\(tab.rawValue) has no icon")
        }
        XCTAssertEqual(Set(AppTab.allCases.map(\.symbol)).count, 3)
    }

    /// The chat window's drawings are there, and its seeded chat is the frame's: the question, then the answer
    func testTheChatWindow() {
        for name in ["ChatBack", "ChatTitleAvatar", "ChatTailPale", "ChatTailPaleInner", "UserBubbleTail", "MicButton", "PlusIcon"] {
            XCTAssertNotNil(UIImage(named: name), "\(name) is missing")
        }
        XCTAssertEqual(ChatMessage.seed.map(\.fromAgent), [false, true])
    }

    /// The homepage's advisory actions: three, each with a picture there is, a title, a line and a button
    func testTheAdvisoryActions() {
        XCTAssertEqual(AdvisoryAction.all.count, 3)
        XCTAssertEqual(Set(AdvisoryAction.all.map(\.id)).count, 3)
        // The Portfolio tab's cards draw with these too
        XCTAssertNotNil(UIImage(named: "HomePlant"))
        XCTAssertNotNil(UIImage(named: "HomeBank"))
        XCTAssertNotNil(UIImage(named: "MFHouseChevron"))
        for action in AdvisoryAction.all {
            XCTAssertNotNil(UIImage(named: action.art), "\(action.title) has no picture")
            XCTAssertFalse(action.title.isEmpty || action.line.isEmpty)
            // A button to act on it, or a bar for what is under way: one or the other
            XCTAssertNotEqual(action.button == nil, action.progress == nil, action.title)
        }
        XCTAssertEqual(AdvisoryAction.all.first?.title, "Portfolio analysis in progress")
        XCTAssertEqual(AdvisoryAction.all.first?.progress, 0.64)
        XCTAssertNotNil(UIImage(named: "MFRegularClose"))
    }

    /// The fund page's two tab icons are there
    func testTheFundPagesTabIcons() {
        for name in ["MFDetailTabMarket", "MFDetailTabResearch"] {
            XCTAssertNotNil(UIImage(named: name), "\(name) is missing")
        }
    }

    /// The fund page's calculator: the frame's own figure for Rs10,000 a month over a year, a single amount, and
    /// the slider's steps
    func testTheFundPagesCalculator() {
        XCTAssertEqual(MutualFundPortfolioView.rupees(FundCalculator.worth(of: 10_000, mode: .sip, months: 12)), "Rs1,28,793")
        XCTAssertEqual(FundCalculator.worth(of: 10_000, mode: .oneTime, months: 12), 11_380, accuracy: 0.001)
        XCTAssertGreaterThan(FundCalculator.worth(of: 10_000, mode: .sip, months: 36), FundCalculator.worth(of: 10_000, mode: .sip, months: 12))
        XCTAssertEqual(FundCalculator.Stretch.allCases.map(\.rawValue), ["1M", "6M", "1Y", "3Y", "5Y", "All"])
        XCTAssertEqual(FundCalculator.Stretch.allCases.map(\.months), [1, 6, 12, 36, 60, 120])
        XCTAssertEqual(FundCalculator.Mode.allCases.map(\.rawValue), ["SIP", "One time"])
        XCTAssertTrue(FundCalculator.amounts.contains(10_000))
        XCTAssertEqual((FundCalculator.amounts.upperBound - FundCalculator.amounts.lowerBound).truncatingRemainder(dividingBy: FundCalculator.step), 0)
    }

    /// The mutual funds homepage's three tabs, in their order, each with an SF Symbol there is
    func testTheMutualFundsTabs() {
        XCTAssertEqual(MutualFundsHomeV2View.Tab.allCases.map(\.title), ["All", "Portfolio", "For you"])
        for tab in MutualFundsHomeV2View.Tab.allCases {
            guard case .symbol(let name) = tab.icon else { return XCTFail("\(tab.title) has no SF Symbol") }
            XCTAssertNotNil(UIImage(systemName: name), "\(name) is not an SF Symbol")
        }
    }

    /// The chat's fund widget: five stretches, each a line of the same 53 places and three prices, the year the
    /// frame's own, and every answer is followed by one
    func testTheChatsFundWidget() {
        XCTAssertEqual(FundReturnsWidget.Stretch.allCases.map(\.rawValue), ["1M", "6M", "1Y", "3Y", "5Y"])
        for each in FundReturnsWidget.Stretch.allCases {
            let reading = FundReturnsWidget.readings[each]
            XCTAssertEqual(reading?.heights.count, 53, each.rawValue)
            XCTAssertEqual(reading?.prices.count, 3, each.rawValue)
            XCTAssertTrue(reading?.heights.allSatisfy { (0...1).contains($0) } ?? false, each.rawValue)
        }
        XCTAssertEqual(FundReturnsWidget.readings[.oneYear]?.figure, "0.5%")
        XCTAssertEqual(FundReturnsWidget.readings[.oneYear]?.prices, ["₹95", "₹91", "₹86"])
        XCTAssertEqual(ChatMessage.fundWidget().widget, .returns)
        XCTAssertNotNil(UIImage(named: "MFHomePPFAS"))
    }

    /// The chat's other widgets (34:578, 34:732, 34:787): every answer is followed by one, each in its turn; their
    /// funds have their houses' logos; a fund has a dot for every two of its score; and the bar of the fund that
    /// returned the most is the tallest, the others their share of it
    func testTheChatsWidgetsInTurn() {
        XCTAssertEqual(Set(ChatWidget.inTurn), Set(ChatWidget.allCases))
        XCTAssertEqual(ChatWidget.inTurn.count, ChatWidget.allCases.count)
        XCTAssertEqual(ChatMessage.fundWidget(.nav).widget, .nav)
        XCTAssertNil(ChatMessage(text: "Hello", fromAgent: true).widget)

        // The header has a square for each: the frame's two colours first, and no two in a row the same colour,
        // nor lying the same way, however many come
        XCTAssertEqual(Array(ChatHeader.squareHues.prefix(2)), [0x0084AD, 0x00AD93])
        XCTAssertEqual(Set(ChatHeader.squareHues).count, ChatHeader.squareHues.count)
        XCTAssertEqual(ChatHeader.lie(at: 1).turn, 3)
        for place in 1..<14 {
            XCTAssertNotEqual(ChatHeader.hue(at: place), ChatHeader.hue(at: place - 1), "\(place)")
            XCTAssertNotEqual(ChatHeader.lie(at: place).turn, ChatHeader.lie(at: place - 1).turn, "\(place)")
        }
        // Opened, they come one by one, each sooner after the one before than that was after its own
        XCTAssertEqual(ChatExperienceView.arrivalWait(0), 0)
        let waits = (0..<8).map(ChatExperienceView.arrivalWait)
        let gaps = zip(waits.dropFirst(), waits).map { $0 - $1 }
        XCTAssertEqual(gaps[0], 0.17, accuracy: 0.0001)
        for (later, earlier) in zip(gaps.dropFirst(), gaps) { XCTAssertLessThan(later, earlier) }
        // In the chat a widget is the frames' 299 across
        XCTAssertEqual(ChatWidgetPlace.chat.width, 299)
        XCTAssertFalse(ChatWidgetPlace.chat.opened)

        XCTAssertEqual(FundNavWidget.figures.map(\.label), ["Latest NAV", "52 week high", "52 week low"])
        XCTAssertNotNil(UIImage(named: "MFHomeHDFC"))

        XCTAssertEqual(TopFundsWidget.funds.count, 3)
        XCTAssertEqual(TopFundsWidget.funds.map(\.dots), [5, 5, 4])
        for fund in TopFundsWidget.funds { XCTAssertNotNil(UIImage(named: fund.logo), fund.name) }
        // Ranked by score, as its heading says
        XCTAssertEqual(TopFundsWidget.funds.map(\.score), TopFundsWidget.funds.map(\.score).sorted(by: >))

        XCTAssertEqual(TopFundReturnsWidget.bars.map(\.house), ["Bandhan", "Invesco", "ITI"])
        XCTAssertEqual(TopFundReturnsWidget.height(of: 21.2), 186, accuracy: 0.001)
        // 34:798 and 34:801, as the frame draws them
        XCTAssertEqual(TopFundReturnsWidget.height(of: 21.0), 184.255, accuracy: 0.05)
        XCTAssertEqual(TopFundReturnsWidget.height(of: 20.4), 179.019, accuracy: 0.05)
    }

    /// The chat's input field (144:1027): what its trailing end is in each state, how it writes a length, what
    /// the plus attaches and how many, and what a widget replied to is in it
    func testTheChatsInputField() {
        typealias Parts = ChatInputParts
        // Default, Typing, Agent thinking, Agent thinking typing, Voice recording, Voice ready
        XCTAssertEqual(Parts.end(typed: false, busy: false, recording: false, ready: false), .voice)
        XCTAssertEqual(Parts.end(typed: true, busy: false, recording: false, ready: false), .send)
        XCTAssertEqual(Parts.end(typed: false, busy: true, recording: false, ready: false), .stop)
        XCTAssertEqual(Parts.end(typed: true, busy: true, recording: false, ready: false), .send)
        XCTAssertEqual(Parts.end(typed: false, busy: true, recording: true, ready: false), .recording)
        XCTAssertEqual(Parts.end(typed: false, busy: true, recording: false, ready: true), .send)

        XCTAssertEqual(Parts.clock(7), "0:07")
        XCTAssertEqual(Parts.clock(12), "0:12")
        XCTAssertEqual(Parts.clock(75), "1:15")
        XCTAssertEqual(Parts.recordingBars.count, 12)
        XCTAssertEqual(Parts.readyBars.count, 30)
        // While recording the bars move, and stay within the waveform's height
        for seconds in stride(from: 0.0, to: 3, by: 0.37) {
            let bars = ChatInputField.movingBars(at: seconds)
            XCTAssertEqual(bars.count, 12)
            XCTAssertTrue(bars.allSatisfy { (4...24).contains($0) })
        }
        XCTAssertNotEqual(ChatInputField.movingBars(at: 0.2), ChatInputField.movingBars(at: 0.5))

        // Three at most; the pictures before the files, as the frame has them
        XCTAssertEqual(ChatAttachment.most, 3)
        XCTAssertEqual(ChatAttachment.samples.count, 3)
        let attached = ChatAttachment.inOrder(ChatAttachment.samples.map { ChatAttachment(kind: $0) })
        XCTAssertEqual(attached.map(\.isImage), [true, true, false])
        XCTAssertEqual(attached.map(\.width), [64, 64, 168])

        // A widget replied to is the message's context, with a logo there is; a message's words are not
        for widget in ChatWidget.allCases {
            XCTAssertEqual(ChatQuote(.fundWidget(widget)).widget, widget)
            XCTAssertNotNil(UIImage(named: widget.context.logo), widget.rawValue)
            XCTAssertFalse(widget.context.title.isEmpty)
        }
        XCTAssertNil(ChatQuote(ChatMessage(text: "Hello", fromAgent: true)).widget)
        for name in ["ChatFieldVoice", "ChatFieldSend", "ChatFieldStop", "ChatFieldPlay", "ChatFieldRecording", "ChatFieldDiscard", "ChatFieldFile", "ChatFieldAdvisor", "ChatFieldContextLogo", "PlusIcon"] {
            XCTAssertNotNil(UIImage(named: name), name)
        }
    }

    /// The fund's dial (433:5154): a marker at every hour but twelve and three, each with its enamel; four ticks
    /// between one numeral and the next, none of them on a numeral; the lime as much of the ring as the score is
    /// of five, and never past the ring's end; and the numerals' figures, which are only 0 to 6
    func testTheFundsDial() {
        XCTAssertEqual(FundDial.hours, [1, 2, 4, 5, 6, 7, 8, 9, 10, 11])
        for hour in FundDial.hours {
            XCTAssertNotNil(FundDial.enamels[hour], "\(hour)")
            guard let marker = FundDial.markers[hour] else { XCTFail("no marker at \(hour)"); continue }
            // Near enough its hour, and pointing near enough at the dial's middle
            XCTAssertEqual(marker.at, Double(hour) * 30, accuracy: 2.5)
            XCTAssertEqual(marker.points, Double(hour) * 30, accuracy: 2.5)
        }
        XCTAssertEqual(FundDial.ticks.count, 48)
        XCTAssertEqual(FundDial.numerals.count, 12)
        for tick in FundDial.ticks {
            let nearest = FundDial.numerals.map { abs(((tick - $0 + 180).truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) - 180) }.min() ?? 0
            XCTAssertGreaterThan(nearest, 5, "\(tick)")
        }
        // The frame's 3.7 goes round to 106 degrees, as its lime does
        XCTAssertEqual(FundDial.limeStart - FundDial.limeSweep(score: 3.7), 106, accuracy: 0.2)
        XCTAssertEqual(FundDial.limeSweep(score: 0), 0)
        XCTAssertLessThan(FundDial.limeSweep(score: 2), FundDial.limeSweep(score: 4))
        // Never past the white inside the ring's far end
        XCTAssertLessThanOrEqual(FundDial.limeStart - FundDial.limeSweep(score: 5), FundDial.limeStart)
        XCTAssertGreaterThanOrEqual(FundDial.limeStart - FundDial.limeSweep(score: 5), FundDial.ringStart + FundDial.ringEdgeTurn - 0.01)
        for figure in "0123456" { XCTAssertFalse(FundDial.Numerals.one(figure, width: 6).isEmpty, "\(figure)") }
        XCTAssertNotNil(UIFont(name: FundDial.rankFace, size: 12))
    }

    /// The dial as a fund's page has it (917:6334): a letter's place for every letter, "FUND" before the rank and
    /// "RANK" after it, all of them on the wheel; "SCORE", the score and the half ring in the wheel's opening; and
    /// as much of the ring filled as the score is of five, green for a good score and red for one that is not
    func testTheDialsWords() {
        XCTAssertEqual(String(FundDial.rankLetters.map(\.letter)), "FUNDRANK")
        XCTAssertEqual(String(FundDial.scoreLetters.map(\.letter)), "SCORE")
        func out(_ point: CGPoint) -> CGFloat { hypot(point.x - FundDial.middle.x, point.y - FundDial.middle.y) }
        for word in [FundDial.rankLetters, FundDial.scoreLetters] {
            // Read from the leading side to the trailing one, each letter turned further round than the last
            XCTAssertEqual(word.map(\.foot.x), word.map(\.foot.x).sorted())
            XCTAssertEqual(word.map(\.turned), word.map(\.turned).sorted())
        }
        for letter in FundDial.rankLetters {
            XCTAssertGreaterThan(out(letter.foot), FundDial.wheel.inner, "\(letter.letter)")
            XCTAssertLessThan(out(letter.foot), FundDial.wheel.outer, "\(letter.letter)")
        }
        // The rank is between the two words
        XCTAssertLessThan(FundDial.rankLetters[3].foot.x, FundDial.rankMiddle.x - 20)
        XCTAssertGreaterThan(FundDial.rankLetters[4].foot.x, FundDial.rankMiddle.x + 20)
        XCTAssertLessThan(out(FundDial.rankMiddle), FundDial.wheel.outer)
        XCTAssertGreaterThan(out(FundDial.rankMiddle), FundDial.wheel.inner)
        // (two figures are set smaller than one, to clear the words)
        XCTAssertLessThan(FundDial.rankFigure("23"), FundDial.rankFigure("7"))
        XCTAssertEqual(FundDial.rankFigure("7"), 41)
        // "SCORE", the score and the ring are in the opening, the ring under the score
        for letter in FundDial.scoreLetters { XCTAssertLessThan(out(letter.foot), FundDial.wheel.inner, "\(letter.letter)") }
        XCTAssertLessThan(out(FundDial.scoreMiddle), 10)
        XCTAssertLessThan(out(FundDial.arcMiddle) + FundDial.arc.outer * FundDial.arc.wide, FundDial.wheel.inner)
        XCTAssertGreaterThan(FundDial.arc.from, 90)
        XCTAssertLessThan(FundDial.arc.from + FundDial.arc.sweep, 270)
        // The fill: none for nothing, all of the ring for five, and the frame's own share for the 3.7 it is drawn for
        XCTAssertEqual(FundDial.share(score: 0), 0)
        XCTAssertEqual(FundDial.share(score: 5), 1)
        XCTAssertEqual(FundDial.share(score: 7), 1)
        XCTAssertEqual(FundDial.share(score: 3.7), 0.743, accuracy: 0.005)
        // Its colours say how the fund stands: the wheel is fallen after the seventh rank, and the ring is green
        // from a score of 4
        XCTAssertEqual(["1", "7", "8", "40"].map(FundDial.fallen), [false, false, true, true])
        XCTAssertEqual([5, 4.5, 4, 3.9, 1].map(FundDial.good), [true, true, true, false, false])
        // The ranks are as if written round the wheel, an hour apart, which is as far as a turn of one rank goes:
        // the rank at the top is where the frame's is, and the ranks either side of it are out of its window
        XCTAssertEqual(FundDial.rankHour, 30)
        let top = FundDial.point(out: FundDial.rankOut, degrees: FundDial.rankAt)
        XCTAssertEqual(top.x, FundDial.rankMiddle.x, accuracy: 0.01)
        XCTAssertEqual(top.y, FundDial.rankMiddle.y, accuracy: 0.01)
        XCTAssertLessThan(FundDial.rankWindow.far, FundDial.rankHour)
        XCTAssertLessThan(FundDial.rankWindow.near, FundDial.rankHour / 2)
        let next = FundDial.point(out: FundDial.rankOut, degrees: FundDial.rankAt - FundDial.rankHour)
        XCTAssertLessThan(next.x, FundDial.rankMiddle.x - FundDial.rankWindow.gone)
        // Held, the dial is a fifth larger, and goes a fifth as far as the finger has, and no further than 28
        XCTAssertEqual(FundRankBadge.heldScale, 1.2)
        XCTAssertEqual(FundRankBadge.drift(for: .zero), .zero)
        XCTAssertEqual(FundRankBadge.drift(for: CGVector(dx: 50, dy: 0)).width, 10, accuracy: 0.001)
        XCTAssertEqual(FundRankBadge.drift(for: CGVector(dx: 0, dy: -400)).height, -28, accuracy: 0.001)
        XCTAssertEqual(FundRankBadge.drift(for: CGVector(dx: 300, dy: 400)).width, 16.8, accuracy: 0.001)
        // Its words are on the whole dial only, and its ring goes back from its further end
        XCTAssertEqual(FundDial.Places(.rank).words, 1)
        XCTAssertEqual(FundDial.Places(.score).words, 0)
        XCTAssertEqual(FundDial.Places(.parts).words, 0)
        XCTAssertEqual(FundDial.Places(.rank).ring.fillAt, FundDial.arc.from + FundDial.arc.sweep)
        XCTAssertEqual(FundDial.Places(.rank).discShown, 0)
        // Taken apart, the wheel and the ring are drawn as large as the watch's were
        XCTAssertEqual(FundDial.Places(.parts).face.scale * FundDial.wheel.outer, 1.312 * 94.9, accuracy: 0.01)
        XCTAssertEqual(FundDial.Places(.parts).ring.place.scale * FundDial.arc.outer, 1.572 * 43, accuracy: 0.01)
    }

    /// "Fund rank & review" (532:9525): a rank as it is said, what a fund is ranked among as it is called, and the
    /// sheet's parts coming to its 706
    func testTheFundRankSheet() {
        XCTAssertEqual([1, 2, 3, 4, 11, 12, 13, 17, 21, 22, 23, 25].map { "\($0)" + FundRankSheet.ordinal($0) },
                       ["1st", "2nd", "3rd", "4th", "11th", "12th", "13th", "17th", "21st", "22nd", "23rd", "25th"])
        XCTAssertEqual(FundRanking.called("Small Cap Fund"), "Small cap funds")
        XCTAssertEqual(FundRanking.called("Liquid Fund"), "Liquid funds")
        XCTAssertEqual(FundRanking.called(MutualFund.Kind.large), "Large cap funds")
        XCTAssertFalse(FundRanking.of(.kotak).among.isEmpty)
        XCTAssertTrue(FundRanking.of(.kotak).among.hasSuffix("funds"))
        XCTAssertEqual(FundRankSheet.parts.count, 6)
        // The title's part to its rule, the dial's room, the rank, and the score's ground
        let parts: [CGFloat] = [51, 19, 209.316, 9.7, 73, 15, 329]
        XCTAssertEqual(parts.reduce(0, +), FundRankSheet.height, accuracy: 0.1)
        // What the page ends with (541:14860): the title, the dial, the rank, the score's card, the rule and the
        // last row come to its 843
        let closing: [CGFloat] = [104, 35, 34, 200, 16, 73, 33, 226, 48.5, 1, 14.5, 43, 15]
        XCTAssertEqual(closing.reduce(0, +), FundRankReview.height, accuracy: 0.1)
        // The dial is in the middle of the sheet, a little smaller than on the page
        let place = FundRankSheet.dialPlace(in: 368)
        XCTAssertEqual(place.x + FundDial.middle.x * FundRankSheet.dialScale, 184, accuracy: 1)
        XCTAssertLessThan(FundRankSheet.dialScale, 1)
    }

    /// The fund page's cards (541:10823): the holdings' map fills its room without its cells overlapping, the
    /// largest first; a ring's parts are the five largest and go once round; the meter's thumb is where its share
    /// is; the peers' average is never the fund's own return; and the charges and the split by size are whole
    func testTheFundPagesCards() {
        let room = CGRect(origin: .zero, size: FundHoldingsMap.size)
        let shares = MutualFund.kotak.holdings.map(\.share).sorted(by: >)
        let cells = FundHoldingsMap.cells(for: shares, in: room)
        XCTAssertEqual(cells.count, shares.count)
        XCTAssertEqual(cells.map { Double($0.width * $0.height) }.reduce(0, +), Double(room.width * room.height), accuracy: 1)
        for (place, cell) in cells.enumerated() {
            XCTAssertTrue(room.insetBy(dx: -0.01, dy: -0.01).contains(cell), "\(place)")
            for other in cells.dropFirst(place + 1) {
                let both = cell.intersection(other)
                XCTAssertTrue(both.isNull || both.width * both.height < 0.01, "\(place)")
            }
        }
        // The largest holding has the largest cell, at the leading side
        XCTAssertEqual(cells.first?.minX ?? 1, 0, accuracy: 0.01)
        XCTAssertEqual(cells.map { $0.width * $0.height }.max(), cells.first.map { $0.width * $0.height })

        let parts = FundPie.parts([4, 30, 10, 2, 50, 1, 3])
        XCTAssertEqual(parts.count, 5)
        XCTAssertEqual(parts.first?.from, 0)
        XCTAssertEqual(parts.map(\.sweep).reduce(0, +), 360, accuracy: 0.001)
        XCTAssertEqual(parts.map(\.sweep), parts.map(\.sweep).sorted(by: >))
        XCTAssertTrue(FundPie.parts([]).isEmpty)

        XCTAssertEqual(FundRanking.average(of: [10, 14], beside: 20), 12)
        XCTAssertEqual(FundRanking.average(of: [], beside: 13.8), 12.5)
        XCTAssertEqual(FundRanking.average(of: [13.8], beside: 13.8), 12.5)
        let peers = FundRanking.of(.kotak)
        XCTAssertNotEqual(peers.average, MutualFund.kotak.returned)
        XCTAssertEqual(FundRanking.of(.kotak).noun, "large cap")

        XCTAssertEqual(MutualFund.kotak.chargeLines.map(\.label), ["Expense ratio", "Exit load", "Stamp duty on investment", "Tax implication"])
        XCTAssertNil(MutualFund.kotak.chargeLines[1].value)
        XCTAssertNotNil(MutualFund.kotak.chargeLines[1].note)
        for fund in MutualFund.all {
            XCTAssertEqual(fund.capSplit.map(\.share).reduce(0, +), 100, fund.name)
            XCTAssertEqual(fund.capSplit.map(\.share), fund.capSplit.map(\.share).sorted(by: >), fund.name)
        }
    }

    /// The introduction to mutual funds (494:7284 …): three pop-ups; a list of five funds of different houses, the
    /// best large cap fund first; and what a score is called
    func testTheFundsIntroduction() {
        XCTAssertEqual(FundsIntro.says.count, 3)
        let funds = FundsIntro.funds
        XCTAssertEqual(funds.count, 5)
        XCTAssertEqual(Set(funds.map(\.amc)).count, funds.count)
        XCTAssertEqual(Set(funds.map(\.category)).count, funds.count)
        for fund in funds { XCTAssertNotNil(fund.logo, fund.name) }
        // The first is the best of its kind by score, which is what its dial's rank 1 says
        let first = funds[0]
        XCTAssertEqual(first.category, "Large Cap Fund")
        let best = MutualFundCatalogue.funds(category: "Large Cap Fund").filter { $0.logo != nil }.map(\.score).max()
        XCTAssertEqual(first.score, best)
        // The ratings are not all the same
        XCTAssertGreaterThan(Set(funds.map { String(format: "%.1f", $0.score) }).count, 1)
        XCTAssertEqual([5, 4.5, 4.4, 3.5, 3.4, 2.5, 2.4, 1].map(FundsIntro.verdict),
                       ["Great fund", "Great fund", "Good fund", "Good fund", "Fair fund", "Fair fund", "Weak fund", "Weak fund"])
    }

    /// The research article (541:11332): its pictures are in the app
    func testTheResearchArticlesPictures() {
        for name in ["MFResearchScoreBar", "MFResearchGaugeLosses", "MFResearchGaugeGains", "MFResearchTimeline", "MFResearchScoreZones", "MFResearchStar", "MFResearchArrow", "MFResearchRays", "MFResearchDots"] {
            XCTAssertNotNil(UIImage(named: name), name)
        }
    }

    /// The explore page's categories (597:20929): six tiles, each opening a kind's page that has funds in it, and
    /// each with its drawing
    func testTheExplorePagesCategories() {
        XCTAssertEqual(MutualFundsHomeV2View.gridCategories.map(\.title), ["Equity funds", "Debt funds", "Hybrid funds", "Index funds", "ELSS", "View all"])
        for tile in MutualFundsHomeV2View.gridCategories {
            guard let category = FundCategory.named(tile.title) else { XCTFail("no page for \(tile.title)"); continue }
            XCTAssertFalse(category.funds.isEmpty, tile.title)
            XCTAssertNotNil(UIImage(named: tile.art), tile.art)
        }
        XCTAssertEqual(FundCategory.all.funds.count, MutualFundCatalogue.funds.count)
    }

    /// The explore page's top (445:8118): its ground is the frame's 526 less the status bar's 44, and what is in it,
    /// from the line over the page to 24 under "Learn more", comes to the same
    func testTheExplorePagesTop() {
        XCTAssertEqual(FundsHomeHeroGround.height, 526 - 44)
        let parts: [CGFloat] = [1, 14, 57, 23.2, 179.635, 11.8, 19, 5, 87, 17.4, 43, 24]
        XCTAssertEqual(parts.reduce(0, +), FundsHomeHeroGround.height, accuracy: 0.1)
    }

    /// The dial under each of the page's two tabs, whole under "Market" and taken apart under "Research", and
    /// zoomed into its ring, which no tab shows now. The ring is the same ring each way, with the fill inside it whatever
    /// the score, at rest and on the way from one to another; apart, each part is under the last, tilted back
    func testTheDialUnderTheTabs() {
        XCTAssertEqual(FundRankBadge.Showing.under(tab: 0), .rank)
        XCTAssertEqual(FundRankBadge.Showing.under(tab: 1), .parts)
        XCTAssertEqual(FundRankBadge.Showing.rank.height, 218)
        XCTAssertEqual(FundRankBadge.Showing.score.height, 218)
        XCTAssertEqual(FundRankBadge.Showing.parts.height, 321)

        let whole = FundDial.Places(.rank), zoomed = FundDial.Places(.score), apart = FundDial.Places(.parts)
        // Where the ring is open: at the top of the whole dial, and at the foot of the zoomed one
        func opening(_ ring: FundDial.Places.Ring) -> Double {
            (ring.from - (360 - ring.sweep) / 2).truncatingRemainder(dividingBy: 360)
        }
        XCTAssertEqual(opening(whole.ring), 0, accuracy: 1)
        XCTAssertEqual(opening(zoomed.ring), 180, accuracy: 2)
        // Zoomed, the ring is wider and fills the disc; apart, it is the whole dial's ring, tilted
        XCTAssertGreaterThan(zoomed.ring.outer, whole.ring.outer * 1.6)
        XCTAssertLessThan(zoomed.ring.outer, FundDial.zoomedDisc.radius)
        XCTAssertEqual(apart.ring.outer, whole.ring.outer)
        XCTAssertEqual(apart.ring.from, whole.ring.from)
        XCTAssertLessThan(apart.ring.place.squash, 1)

        // The fill is inside the ring for any score, each way: back from the ring's further end on the whole
        // dial, and on from its leading end zoomed
        for ring in [whole.ring, zoomed.ring, apart.ring] {
            for score in stride(from: 0.0, through: 5.0, by: 0.5) {
                let filled = ring.sweep * FundDial.share(score: score)
                let from = ring.fillGrowsBack ? ring.fillAt - filled : ring.fillAt
                XCTAssertGreaterThanOrEqual(from, ring.from - 0.01, "score \(score)")
                XCTAssertLessThanOrEqual(from + filled, ring.from + ring.sweep + 0.01, "score \(score)")
            }
        }

        // Whole, the face is all there and nothing of the other two ways is; zoomed, the face is gone into the
        // disc and the finer track is round it
        XCTAssertEqual(whole.face.shown, 1)
        XCTAssertEqual(whole.rim.shown, 0)
        XCTAssertEqual(whole.base.shown, 0)
        XCTAssertEqual(whole.glass.shown, 0)
        XCTAssertEqual(zoomed.face.shown, 0)
        XCTAssertGreaterThan(zoomed.faceZoom, 1)
        XCTAssertEqual(zoomed.rim.shown, 1)
        XCTAssertEqual(zoomed.rimGround, 1)
        XCTAssertEqual(zoomed.score.shown, 0)
        XCTAssertEqual(zoomed.faceWindow.width, FundDial.zoomedDisc.radius * 2)

        // Apart, each part is under the one before it and tilted back, inside the picture's 321
        let down = [apart.face.middle.y, apart.rim.middle.y, apart.ring.place.middle.y, apart.glass.middle.y, apart.base.middle.y]
        XCTAssertEqual(down, down.sorted())
        XCTAssertEqual(Set(down).count, down.count)
        for squash in [apart.face.squash, apart.rim.squash, apart.ring.place.squash, apart.glass.squash, apart.base.squash] {
            XCTAssertLessThan(squash, 0.6)
            XCTAssertGreaterThan(squash, 0.4)
        }
        XCTAssertGreaterThan(apart.faceWall, 0)
        XCTAssertLessThan(apart.base.middle.y + FundDial.base.radius * apart.base.squash + apart.base.wall + 9, FundRankBadge.Showing.parts.height)
        XCTAssertEqual(apart.score.shown, 1)
        XCTAssertGreaterThan(apart.score.middle.y, apart.ring.place.middle.y)

        // It comes apart in turn. Tilted only, the ring and the score are still on the face and nothing is under
        // it; then the ring of ticks is out, then the ring, then the glass disc with the score, then the base
        let tilted = FundDial.Places(.parts, apart: 0)
        XCTAssertEqual(tilted.face.middle, apart.face.middle)
        XCTAssertEqual(tilted.face.squash, apart.face.squash)
        XCTAssertEqual(tilted.ring.place.squash, tilted.face.squash)
        // (the ring is on the face's lower half)
        XCTAssertGreaterThan(tilted.ring.place.middle.y, tilted.face.middle.y)
        XCTAssertLessThan(tilted.ring.place.middle.y - tilted.face.middle.y, 30)
        // (and the score in the face's opening, a little under its middle)
        XCTAssertEqual(tilted.score.middle.y, tilted.face.middle.y, accuracy: 6)
        XCTAssertEqual([tilted.rim.shown, tilted.glass.shown, tilted.base.shown], [0, 0, 0])
        let out = (0...4).map { FundDial.Places(.parts, apart: $0) }
        XCTAssertEqual(out.map { $0.rim.shown > 0 }, [false, true, true, true, true])
        XCTAssertEqual(out.map { $0.ring.place.middle.y > 150 }, [false, false, true, true, true])
        XCTAssertEqual(out.map { $0.glass.shown > 0 }, [false, false, false, true, true])
        XCTAssertEqual(out.map { $0.score.middle.y > 200 }, [false, false, false, true, true])
        XCTAssertEqual(out.map { $0.base.shown > 0 }, [false, false, false, false, true])
        // A part not yet out waits over its place, behind the part over it
        XCTAssertLessThan(tilted.base.middle.y, apart.base.middle.y)
        XCTAssertLessThan(tilted.glass.middle.y, apart.glass.middle.y)

        // The ring of ticks in the dial taken apart is seen at its two sides only
        XCTAssertEqual(FundDial.Rim.atSide(98), 1)
        XCTAssertEqual(FundDial.Rim.atSide(262), 1)
        XCTAssertEqual(FundDial.Rim.atSide(0), 0)
        XCTAssertEqual(FundDial.Rim.atSide(180), 0)
    }

    /// The dial's outer part turns through the ranks: a fund's ranking has it in, the best first; a turn of an hour
    /// is a rank, and no further than the first or the last; and a drag is a turn only on the outer part and only
    /// going round it
    func testTurningTheDialThroughTheRanks() {
        let ranking = FundRanking.of(.kotak)
        XCTAssertGreaterThan(ranking.count, 1)
        let rank = ranking.rank(of: .kotak)
        XCTAssertTrue((1...ranking.count).contains(rank))
        XCTAssertEqual(ranking.fund(at: rank)?.name, MutualFund.kotak.name)
        // Every rank has a fund, each standing where it is said to, and none scored higher than the one before
        var last = Double.infinity
        for place in 1...ranking.count {
            guard let fund = ranking.fund(at: place) else { XCTFail("no fund at \(place)"); continue }
            XCTAssertEqual(ranking.rank(of: fund), place, fund.name)
            XCTAssertLessThanOrEqual(fund.rating, last, fund.name)
            last = fund.rating
        }
        // Past either end is the end
        XCTAssertEqual(ranking.fund(at: 0)?.name, ranking.fund(at: 1)?.name)
        XCTAssertEqual(ranking.fund(at: ranking.count + 5)?.name, ranking.fund(at: ranking.count)?.name)

        // A sample fund has the list's funds of its kind ranked with it: more than the handful of samples there are
        XCTAssertGreaterThan(ranking.count, MutualFund.all.filter { $0.kind == .large }.count)
        XCTAssertLessThanOrEqual(ranking.count, FundRanking.most)
        XCTAssertGreaterThan(ranking.count, 9)
        XCTAssertEqual(Set((1...ranking.count).compactMap { ranking.fund(at: $0)?.name.lowercased() }).count, ranking.count)

        // Where it stands gives a fund its score on the dial: its own rating among the first seven, which is a good
        // one and close to full; less after them, and never a good one, going down to the last
        XCTAssertEqual(FundRanking.best, 7)
        var before = Double.infinity
        for place in 1...ranking.count {
            guard let fund = ranking.fund(at: place) else { continue }
            let score = ranking.score(of: fund)
            XCTAssertLessThanOrEqual(score, fund.rating, fund.name)
            XCTAssertLessThanOrEqual(score, before, fund.name)
            XCTAssertEqual(FundDial.fallen(rank: String(place)), place > 7)
            if place <= 7 {
                XCTAssertEqual(score, fund.rating, fund.name)
                XCTAssertTrue(FundDial.good(score: score), fund.name)
                XCTAssertGreaterThan(FundDial.share(score: score), 0.85, fund.name)
            } else {
                XCTAssertFalse(FundDial.good(score: score), fund.name)
                XCTAssertLessThanOrEqual(score, FundRanking.fallenScores.most, fund.name)
                XCTAssertGreaterThanOrEqual(score, FundRanking.fallenScores.least, fund.name)
            }
            before = score
        }
        XCTAssertEqual(ranking.fund(at: ranking.count).map(ranking.score), FundRanking.fallenScores.least)

        // A fund from the list stands among its category's, of which there are 40 ranks at most: every fund of a
        // category is on its own dial, the ones that stand lower than 40th at the 40th place
        XCTAssertEqual(FundRanking.most, 40)
        let flexi = MutualFundCatalogue.funds.filter { $0.category == "Flexi Cap Fund" }
        XCTAssertGreaterThan(flexi.count, FundRanking.most)
        for listed in flexi {
            let page = MutualFund.listed(listed)
            let among = FundRanking.of(page)
            XCTAssertEqual(among.count, FundRanking.most, listed.name)
            let rank = among.rank(of: page)
            XCTAssertTrue((1...FundRanking.most).contains(rank), listed.name)
            XCTAssertEqual(among.fund(at: rank)?.code, listed.id, listed.name)
            XCTAssertEqual(among.fund(at: 1)?.rating, 5, listed.name)
        }
        // A category with fewer has as many ranks as it has funds
        if let few = Dictionary(grouping: MutualFundCatalogue.funds, by: { "\($0.assetClass)/\($0.category)" }).values.first(where: { $0.count < FundRanking.most }), let one = few.first {
            XCTAssertEqual(FundRanking.of(MutualFund.listed(one)).count, few.count)
        }

        XCTAssertEqual(FundRankBadge.rank(from: 2, turnedBy: 0, of: 5), 2)
        XCTAssertEqual(FundRankBadge.rank(from: 2, turnedBy: 14, of: 5), 2)
        XCTAssertEqual(FundRankBadge.rank(from: 2, turnedBy: 31, of: 5), 3)
        XCTAssertEqual(FundRankBadge.rank(from: 2, turnedBy: -44, of: 5), 1)
        XCTAssertEqual(FundRankBadge.rank(from: 2, turnedBy: -400, of: 5), 1)
        XCTAssertEqual(FundRankBadge.rank(from: 2, turnedBy: 400, of: 5), 5)

        // The outer part goes with the finger between the first rank and the last, and a fifth as far past them
        XCTAssertEqual(FundRankBadge.resisted(45, from: 2, of: 5), 45)
        XCTAssertEqual(FundRankBadge.resisted(-30, from: 2, of: 5), -30)
        XCTAssertEqual(FundRankBadge.resisted(-80, from: 2, of: 5), -40, accuracy: 0.001)
        XCTAssertEqual(FundRankBadge.resisted(190, from: 2, of: 5), 110, accuracy: 0.001)
        // A marker is all there where the frame has the rank's neighbours, and not there under the rank
        XCTAssertEqual(FundDial.markerShows(at: 31.6), 1)
        XCTAssertEqual(FundDial.markerShows(at: 328.5), 1)
        XCTAssertEqual(FundDial.markerShows(at: 0), 0)
        XCTAssertEqual(FundDial.markerShows(at: 361.6), 0)
        XCTAssertEqual(FundDial.markerShows(at: -8), 0)
        XCTAssertEqual(FundDial.markerShows(at: 180), 1)

        let middle = FundDial.middle
        let atThree = CGPoint(x: middle.x + 75, y: middle.y)
        XCTAssertTrue(FundRankBadge.onOuterPart(atThree))
        XCTAssertFalse(FundRankBadge.onOuterPart(CGPoint(x: middle.x + 30, y: middle.y)))
        XCTAssertFalse(FundRankBadge.onOuterPart(middle))
        // At three o'clock, down is round the dial and across is out of it
        XCTAssertTrue(FundRankBadge.goesRound(CGVector(dx: 0, dy: 40), at: atThree))
        XCTAssertFalse(FundRankBadge.goesRound(CGVector(dx: 40, dy: 0), at: atThree))
        XCTAssertEqual(FundRankBadge.round(atThree), 90, accuracy: 0.001)
        XCTAssertEqual(FundRankBadge.round(CGPoint(x: middle.x, y: middle.y + 75)), 180, accuracy: 0.001)
    }

    /// A new chat is named after the first message sent in it: its first words, up to four and to what the
    /// header has room for, with a capital first and no punctuation at the end
    func testANewChatsName() {
        XCTAssertEqual(ChatMessage.chatName(from: "what is its NAV?"), "What is its NAV")
        XCTAssertEqual(ChatMessage.chatName(from: "Why do you think this happened with my fund?"), "Why do you think")
        XCTAssertEqual(ChatMessage.chatName(from: "  top   small caps  "), "Top small caps")
        XCTAssertEqual(ChatMessage.chatName(from: "Diversification strategies, please"), "Diversification")
        XCTAssertEqual(ChatMessage.chatName(from: "Supercalifragilisticexpialidocious"), "Supercalifragilisticex")
        XCTAssertEqual(ChatMessage.chatName(from: "?!"), "New chat")
        XCTAssertEqual(ChatMessage.chatName(from: ""), "New chat")
        for said in ["what is its NAV?", "Compare the returns of the top three small cap funds for me"] {
            XCTAssertLessThanOrEqual(ChatMessage.chatName(from: said).count, 22)
        }
    }

    /// A reply carries what it replies to: the words and whose they were, or what the fund widget shows
    func testChatReplies() {
        let mine = ChatMessage(text: "Why did my fund dip?", fromAgent: false)
        let theirs = ChatMessage(text: "Mostly tech stocks cooling off.", fromAgent: true)
        XCTAssertEqual(ChatQuote(mine).who, "You")
        XCTAssertEqual(ChatQuote(theirs).who, ChatQuote.advisor)
        XCTAssertEqual(ChatQuote(theirs).text, theirs.text)
        XCTAssertEqual(ChatQuote(.fundWidget()).text, "Parag Parikh Flexi Cap Fund · returns")
        XCTAssertEqual(ChatQuote(.fundWidget(.nav)).text, "HDFC Mid Cap Fund · NAV")
        let reply = ChatMessage(text: "Should I hold?", fromAgent: false, replyTo: ChatQuote(theirs))
        XCTAssertEqual(reply.replyTo?.fromAgent, true)
        // The quote goes back to the message it quotes
        XCTAssertEqual(reply.replyTo?.id, theirs.id)
        XCTAssertNil(mine.replyTo)
    }

    /// A fund of the marketplace, held or swiped, is the advisor's context: its name, its kind and its logo
    func testAMarketplaceFundAsContext() {
        guard let fund = MutualFundCatalogue.funds.first(where: { $0.logo != nil }) else { return XCTFail("no fund with a logo") }
        let context = FundContext.listed(fund)
        XCTAssertEqual(context.title, fund.name)
        XCTAssertEqual(context.subtitle, fund.kindLine)
        XCTAssertEqual(context.icon, fund.logo)
        XCTAssertTrue(context.hasLogo)
        XCTAssertEqual(context.questions.count, 2)
    }

    /// The portfolio page's review sheet rests down (0) or up (`rise`), and scrolls on only from up
    func testThePortfolioPagesSheet() {
        let rise = FundPortfolioPage.rise
        XCTAssertEqual(rise, 275)
        // The sheet's top is where the card's chart begins: 90 under the card's top
        XCTAssertEqual(FundPortfolioPage.upTop - FundPortfolioPage.cardTop, 90)
        // Down, and dragged up: it comes up, and no further however hard it is thrown
        XCTAssertEqual(FundPortfolioPage.rest(from: 0, aimed: 60), rise)
        XCTAssertEqual(FundPortfolioPage.rest(from: 0, aimed: 900), rise)
        // Hardly moved, it goes back
        XCTAssertEqual(FundPortfolioPage.rest(from: 0, aimed: 10), 0)
        XCTAssertEqual(FundPortfolioPage.rest(from: 0, aimed: -40), 0)
        // Up, and dragged down: it goes down, the card whole again
        XCTAssertEqual(FundPortfolioPage.rest(from: rise, aimed: rise - 60), 0)
        XCTAssertEqual(FundPortfolioPage.rest(from: rise, aimed: -200), 0)
        XCTAssertEqual(FundPortfolioPage.rest(from: rise, aimed: rise - 10), rise)
        // Up, the review scrolls freely
        XCTAssertEqual(FundPortfolioPage.rest(from: rise, aimed: rise + 180), rise + 180)
        // From inside the review a throw down stops with the sheet up
        XCTAssertEqual(FundPortfolioPage.rest(from: rise + 150, aimed: 40), rise)
        XCTAssertEqual(FundPortfolioPage.rest(from: rise + 150, aimed: rise + 30), rise + 30)
        // Caught on its way, it goes on the way it is sent, or to the nearer place
        XCTAssertEqual(FundPortfolioPage.rest(from: 140, aimed: 200), rise)
        XCTAssertEqual(FundPortfolioPage.rest(from: 140, aimed: 90), 0)
        XCTAssertEqual(FundPortfolioPage.rest(from: 130, aimed: 132), 0)
        XCTAssertEqual(FundPortfolioPage.rest(from: 140, aimed: 142), rise)
    }

    /// "Switch fund plan": the advice's two rows, carried over, are the page's two cards
    func testTheSwitchPlansCards() {
        XCTAssertEqual(FundSwitchPlan.Fund.sell.word, "Sell")
        XCTAssertEqual(FundSwitchPlan.Fund.buy.word, "Buy")
        XCTAssertNotNil(UIImage(named: FundSwitchPlan.Fund.sell.logo))
        XCTAssertNotNil(UIImage(named: FundSwitchPlan.Fund.buy.logo))
        // Each card's pill is its own fund's
        XCTAssertEqual(FundSwitchPlan.Fund.sell.action, "Sell Fund")
        XCTAssertEqual(FundSwitchPlan.Fund.buy.action, "Buy Fund")
        XCTAssertEqual(FundSwitchPlan.cardHeight, 192)
        // The page as it is at rest keeps what it was given
        let page = FundSwitchPlanPage(sell: .zero, buy: .zero, move: 1, grow: 1) {}
        XCTAssertEqual(page.animatableData.first, 1)
        XCTAssertEqual(page.animatableData.second, 1)
    }

    /// The portfolio card's figures as they run up, and when the sheet follows
    func testThePortfolioCardsRun() {
        XCTAssertEqual(PortfolioWorthCard.written(830_280), "₹8,30,280")
        XCTAssertEqual(PortfolioWorthCard.written(0), "₹0")
        XCTAssertEqual(PortfolioWorthCard.eased(0), 0)
        XCTAssertEqual(PortfolioWorthCard.eased(1), 1)
        XCTAssertEqual(PortfolioWorthCard.eased(0.5), 0.5, accuracy: 0.0001)
        // It only goes up
        let parts = (0...20).map { PortfolioWorthCard.eased(Double($0) / 20) }
        XCTAssertEqual(parts, parts.sorted())
        // The worth hidden from its trailing end, digit by digit, its commas kept
        XCTAssertEqual(PortfolioWorthCard.written(830_280, hiding: 0), "₹8,30,280")
        XCTAssertEqual(PortfolioWorthCard.written(830_280, hiding: 1), "₹8,30,28•")
        XCTAssertEqual(PortfolioWorthCard.written(830_280, hiding: 3), "₹8,30,•••")
        XCTAssertEqual(PortfolioWorthCard.written(830_280, hiding: PortfolioWorthCard.digits), "₹•,••,•••")
        XCTAssertEqual(PortfolioWorthCard.written(830_280, hiding: 9), "₹•,••,•••")
        // The sheet has 0.4 s of the run left when it sets off
        XCTAssertGreaterThan(PortfolioWorthCard.lead + PortfolioWorthCard.run - 0.4, 1)
    }
}
