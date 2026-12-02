# MutualFundsPrototype: handoff for a coding agent

Written 2026-11-21. This is the working context for picking up where the last session stopped. It covers the
state of the work, how the owner wants things done, how to build and test, and a map of the second onboarding,
which is where all recent work has been.

`CLAUDE.md` in this folder holds the design-system rules (tokens, `DsText`, `Surface`, the lint). Read it too;
this file does not repeat it.

## 1. Where things stand

- SwiftUI iOS prototype, iOS 18, generated with XcodeGen from `project.yml`. Bundle id
  `com.kushal.prototype.MutualFundsPrototype`.
- Git: remote `origin`. `main` has the two onboardings (up to `59a5a67`, the second onboarding). The mutual funds
  work is on the branch `mutual-funds`, which sits on top of `main` and has its own pull request into it. The
  branch was called `demo` until 2026-11-23; PR #1, the onboarding's, was closed when it was renamed, with its
  commits already on `main`. Commit and push only when the owner asks.
- A plain launch (no flags) opens the area last worked on, which the owner asked for because they open the app on
  a phone: `MutualFundsPrototypeApp.plainArea`, the mutual funds' portfolio page for now (`.fundPortfolio`; it was the mutual funds homepage, `.mutualFunds`) (set it to `.tabs` when the tabs or
  the chat, which a tap on the advisor's pill there opens, are worked on again).
- `-tabs` opens the app under its three tabs (`Sources/AppTabs.swift`, `AppTabsView`, hosted by
  `RootView`): Homepage (`HomeV5View`, where under the tabs the advisor's actions have the pinned widgets' place:
  `Sources/HomeAdvisory.swift`, three sample cards after the action cards in Apple's Health app, which the owner
  sent as a screenshot; each has a picture, a title, a line, a button that does nothing yet and a cross that puts
  it away; the first, "Portfolio analysis in progress", has a bar in the button's place, at a sample 64%), Portfolio (`Sources/AppPortfolio.swift`,
  which no frame draws: a card each for "Mutual funds" and "Fixed deposits", with those pages' own figures, which
  push the mutual funds' homepage on its "Portfolio" tab, or the fixed deposits' page on "Your deposits", in over
  the app), Chats (`HomeView`, the Chats page with its chats alone: the owner asked for the quick-access circles to be left out there). The profile was a fourth tab; the owner asked for it at the homepage's top right instead: a
  round button with the user's first letter (`ProfileButton`) pushes the profile in over the tabs (a placeholder:
  no frame draws it yet). The bar (`AppTabBar`) is after the one in Meta's Muse app, which no
  frame of ours draws: a white capsule floating 21 in from the sides and the foot, the chosen tab in white on a
  black capsule that slides to the next one chosen; the owner asked for names under the icons (SF Symbols) and
  for the black. The advisor's pill ("Ask your advisor", `advisorBar(pillRise:pillInset:)`) is over the bar on
  every tab, between the bar's edges. A tap on it there (and only there: on the pages under the tabs' own it brings
  up the composer, as it did) opens the chat window out of the pill, as a new chat: nothing in it, "New chat" in
  its header, the field being typed in; once something is sent in it, it is named after that first message
  (`ChatMessage.chatName`: its first words, up to four and 22 letters), the name coming in place of "New chat". The chat window (`Sources/ChatExperience.swift`, Figma
  `JhfhiW0p34yxOi0tseCiNE` node 10:655) has the header 10:946 (`Sources/ChatHeader.swift`: back, and a pill with
  the advisor's picture, the chat's name and, at its trailing end, squares that stand for the chat's widgets
  so far, which no frame draws: none until the agent sends a widget, then one more with every widget, of one more
  colour (`ChatHeader.squareHues`: the frame's two, then four of ours, and round again) and lying a little
  differently on the pile (`ChatHeader.lie`), turning as it lands; a tap on them opens the widgets so far out of
  them one by one, each sooner after the one before (`ChatExperienceView.arrivalWait`), one under another over
  the blurred chat and under the header, which stays; opened, a widget is as wide as the screen but for 16 at
  each side and on white (`ChatWidgetPlace`, which the widgets read; the returns widget's chart and stretches
  spread to it); a round cross at the foot, in the middle, closes them into the squares again together, as does
  a tap between the widgets, on the squares' place or on back), the input field of node 144:1027
  (`Sources/ChatInputField.swift`: `ChatInputLayout` draws any of the component's fifteen states,
  `ChatInputField` is the live one, and `-chatField` opens `ChatInputStates`, all fifteen as the frame has them),
  one pill 348 across in place of the field and the mic beside it: its words go over lines up to six
  (`ChatFieldEditor`, a UIKit text view, which also keeps the keyboard up when a message is sent, since
  SwiftUI's lets go on return) until the answer's widget comes, when the keyboard goes down unless another
  answer is on its way or the next message is being typed; its trailing end is the voice mark, the send arrow
  once something is typed, or a stop while the agent is at work, which lets go whatever it was to send
  (`stopAnswering`); a tap on the voice mark says "Hold to record", and held it records (time, a moving waveform,
  "Slide to cancel", which a slide of 90 to the leading side does) until let go, when the recording is ready
  with a bin, a play that does nothing yet, its length and the arrow, and is sent as words ("Voice message ·
  0:07"), no frame drawing one once sent; the plus attaches the frames' own picture, file and picture, one at a
  tap and three at most, there being no picker drawn, and what is attached is not shown once sent; a widget
  swiped to reply to is in the field as its context card (`ChatWidget.context`), where a message's words
  replied to are still quoted over it; the finger on the trailing end is followed from the window
  (`PressCatcher`, `\.chatFieldLive`), since SwiftUI drops a gesture when the field redraws to record; the
  "Agent entrypoint" state is drawn but the tabs' own pill is not yet it; a swipe to the right on any message (mine, the advisor's, the widget) replies to it: it is quoted
  over the field, and the sent message carries it at its top as context (`Sources/ChatReply.swift`, which no
  frame draws); a tap on that quote scrolls back to the message quoted, which pops slightly once in view; every answer of the agent's followed, for now, by a widget, each in its turn (`ChatWidget.inTurn` in
  `Sources/ChatWidgets.swift`): a fund's NAV with its year's high and low (node 34:578, `FundNavWidget`, HDFC Mid
  Cap Fund), the top funds of a kind ranked by score (34:732, `TopFundsWidget`: place, logo, name, return, score
  with a dot for every two of it, kind), what the top funds returned as bars (34:787, `TopFundReturnsWidget`: each
  bar its share of the most returned, which is 186 tall and green, the others outlines), then the fund widget of
  node 20:1425 (`Sources/FundReturnsWidget.swift`: Parag Parikh Flexi Cap Fund, its year the frame's own line, the
  other stretches samples). All are 299 across, hold the frames' own funds and figures, do nothing on a tap but
  the last one's stretches, and are set in GT Walsheim where the frames have Inter; the agent's bubbles on #F5F5F2
  (`ChatBubble(pale:)`; the onboardings keep theirs) and the field 23 over the home indicator; it makes way for
  the keyboard itself, since `RootView` doesn't move for it. Under the tabs the home pages don't draw their own bar (`HomeNavBar`,
  `\.underAppTabs`), so the chat that grew out of its icon and the market-mood dial have no way in there; a
  `-home…` flag opens a home page as it was. `-tab portfolio` (or `chats`) opens on that tab.
- The mutual funds homepage's three tabs ("All", "Portfolio", "For you") are at its foot, under the advisor's
  pill, in the app's own bar of tabs (`FloatingTabBar`, each with an SF Symbol), where the frame 129:27417 has them
  in a row beside the back button: the owner asked for both. The pill is over the bar (`FundPush(footRise:
  footInset:)`, which the carried foot `MutualFundFoot` starts from); a category's page covers the bar and search
  puts it away, and the pill then goes back down to its own place. Every fund's row in it (the lists, search, the
  category pages) can be held to lift it out with questions and swiped right to send it to the advisor as
  context, as the fund page's cards can (`FundContext.listed`). Its ground, under every tab and under
  search, is #FDFEFA (`MutualFundsHomeV2View.ground`), which the owner asked for. Before the bar, apart from it, is a round
  home button, which the owner asked for: it goes to the app's homepage. The frame's back button at the top is
  gone, which the owner asked for too; the header is otherwise as it was. The mutual funds' homepage and the fixed deposits' page are pushed over the
  app (`AppRoot` in `MutualFundsPrototypeApp.swift`) from the app's Portfolio tab. The foot does not come in with
  the mutual funds' page, which the owner asked for: the pill stays, the app's bar of tabs draws in a little to
  its middle and fades, and the mutual funds' comes out of the middle and grows to its size with a slight give
  (`Sources/AppFootNav.swift`; from 90% of its size, which the owner asked to be quiet: a third was too evident);
  back to the homepage is the same the other way. While they change the pages' own bars and pills are not drawn
  (`\.footCarried`).
- The mutual funds' portfolio is a page of its own (`Sources/MutualFundPortfolioPage.swift`, `FundPortfolioPage`;
  Figma `sub7vIn6sMBlHb4SIWHyek` node 839:7899, and node 808:14756 for its review), apart from the explore
  page, whose "Portfolio" tab (`MutualFundPortfolioView`, node 137:28193) is as it was. `-portfolioPage` opens it,
  and so does a plain launch while it is the area being worked on; it is pushed over the tabs (`AppRoot`) and
  its back button goes back to them. Nothing in the app opens it yet: the Portfolio tab's "Mutual funds" card
  still opens the explore page's tab. A back button and "Mutual funds" stay at the top; under them the card of
  what is held (₹8,30,280, 13.8% up, the chart of `PortfolioHistory` 170 tall, the stretches with "All" ringed)
  and "Mutual fund data is refreshed 27 days ago"; then the review: "From Advisor" / "Your Funds", "Monthly
  portfolio reviews" over the "December" card, and "Advisor actions" over "Switch your fund" (node 839:8047: the
  fund page's advice on a white card with an edge, `PortfolioSwitchCard`, sharing `FundSwitchRow`); at the foot
  the chat's input as the agent's entrypoint (`ChatInputLayout(advisor: true)`). The review is a sheet over
  the card, which the owner asked for, and the two frames are its two places. The page opens on the card alone,
  nothing of the review seen (the owner's word), with nothing counted yet: 0.35 s in, its worth and how that
  has moved run up to the frame's figures over 1.6 s, their digits rolling as the system's do (`numericText`),
  while the chart is drawn in from its leading end, the two keeping together (`PortfolioWorthCard(runs:)`;
  the owner asked for it); 0.4 s before that ends the sheet comes up over the chart on a spring
  (0.6, 0.88), out of nothing as it comes, to 90 under the card's top (808:14756), with its top line and its
  light (`FundGlow(tint: .review)`) and the tabs' ground white, while the card goes back behind it, 6% smaller
  about the line where its chart begins (so none of the chart shows over the sheet's edge). At the bar's
  trailing end, where the frame writes the stretches small while the sheet is up ("All 5Y"), is an eye,
  which the owner asked for and no frame draws (`PortfolioAmountEye`, SF Symbols' "eye" and "eye.slash" in black;
  it was a black switch first): open, what the portfolio is worth is written on the card; struck through, it is
  dots ("₹•,••,•••"), how it has moved and the chart staying as they are. The worth can also
  be hidden digit by digit, which the owner asked for: a drag leftwards across it hides one more digit, from
  its trailing end, for each digit's width the finger goes, with a soft tick each (`Haptics.meterTick`), and a
  drag rightwards brings them back (`FundPortfolioPage.hideDrag`, on the page's scroll view, the card being
  behind it; `PortfolioWorthCard.written(_:hiding:)`; a `SwipeShield` keeps the drag from sending the card to
  the advisor). The eye is struck through only when all six are hidden; a tap on it hides all, or shows all. A drag down sends the sheet back under the card, where 839:7899 has
  the review, and the card comes forward, whole; a drag up brings the sheet over again. The page takes itself to the place
  on its own spring when the finger lets go, the scroll view's own way there having a long tail: 0.62 s with
  no give, starting at the speed the finger left it at (`settle(to:at:)`). It was 0.3 s and stiff, asked for as
  quick, which the owner then found too harsh: smooth and soft is the word now. With the sheet up the review scrolls inside it
  under its tabs, which stay at its top (the owner's word). It is one scroll view over the card: the sheet
  rests at one of two offsets (`FundPortfolioPage.rest(from:aimed:)`, a `ScrollTargetBehavior`, which also
  leaves the place in `Resting` for `onScrollPhaseChange` to go to): from inside the review a throw down stops
  with the sheet up and a second drag sends it down. Once up, the sheet's ground, its top line, its tabs and
  the mask that fades what scrolls out under the tabs stay put (`visualEffect`). The card's size and the
  sheet's coming out of nothing follow how far the page is scrolled (`raised`), not a clock.
  The review is 808:14756's
  in both places, as it was redrawn on 2026-12-01: its two headings in H4 (23/29, primary; they were 19/27) and
  no small "View previous reports" under the first (839:7899 draws the headings smaller and the advice on a
  card with no edge). Outfit lines are in GT Walsheim. Nothing but the back button
  and the sheet responds yet: the stretches, the arrow after the figure, "Your Funds", "December", the advice
  and the field do nothing, there being no frame of what they open.
- Every widget is tapped, held and swiped, which the owner asked of every widget built (2026-12-01): a hold lifts
  it out with questions, a swipe right sends it to the advisor's composer (`askable`, with a `FundContext`; the
  advisor's own widgets are `.advisory(…)`, `FundContext.AdvisoryWidget`), and a tap opens its page where a
  frame draws one. So far: the fund page's "Switch your fund" and "Your investment"; "Switch fund plan"'s two
  cards and three rows; the portfolio page's card of what is held (only while the sheet is not over it: `askable(_:enabled:)`),
  its month and its advice. A tap anywhere on either "Switch your fund" opens "Switch fund plan"; no frame draws
  what the others open. A widget that is not in a page's scroll view (on a layer over the page, or behind its
  scroll) has its hold and swipe on the window: those are not put aside with the page's
  (`WidgetGestures.suspended`), and its swipe goes along with a scroll view under the finger. The advisor's
  field at a page's foot is `AdvisorField` (the chat's input as the agent's entrypoint): a tap opens the
  composer and it is out of the way while that is up (`AskAbout.composing`). It is on the portfolio page and,
  the frame having none, on "Switch fund plan". Behind it on both is `AdvisorFootBlur`, which the owner asked
  for: what scrolls under the field is blurred, not at all 150 over the foot of the screen and more the lower
  it is (three of the system's materials, each thicker and each coming in lower, there being no blur whose
  depth changes along it); on the portfolio page the frame's pale wash is over it at half its strength. That page's own scroll view takes the finger, so the widgets of the
  page under it are not put aside for it. The fund page's own foot, hidden while something covers the
  page, no longer takes taps then.
- A tap on "Switch your fund" (a fund page's `FundSwitchAdvice`, the portfolio page's `PortfolioSwitchCard`) opens
  "Switch fund plan" (`Sources/MutualFundSwitchPlan.swift`, `FundSwitchPlan`; Figma node 900:3956, which took
  the place of 839:7301 on 2026-12-02) over the whole page, its foot included (`switchPlan` in
  `MutualFundDetailView`, with `FundFootCoveredKey`, and in `FundPortfolioPage`): a back button and the page's
  name; why, in H3, "Switch to a better performing large cap" (Outfit SemiBold in the frame, GT Walsheim Medium
  here, which is wider: the lines break where the frame's do); the fund to sell on a card (the row with "Sell"
  on a pale red tag, "Full", "Current value", "Sell Fund"); and on a sheet with the review's light, "Switch to"
  over the fund to buy on a card like it ("Invest", "Buy Fund"), and 81 under it three rows that open
  (`FundSwitchPlanRow`): "Advisor comments" twice, as the frame writes it, and "Exit load & tax implications",
  the last two with a quieter chevron. The advisor's field here has no picture of her (`AdvisorField(photo:
  false)`, 900:4011) and is 55.6 over the foot of the screen. It is a scroll view, the page being
  taller than a screen, with the advisor's field over its foot. The two cards are the advice's two rows carried
  over, which the owner asked for: the advice tells the page where its rows are on screen and stops drawing
  them (`carried`), and each card starts as its row, in the row's place, and goes to its own in the scroll
  (read where it is, scrolled or not) while it grows from 63 to 192, the rest of the card and of the page
  coming in as it does (`move` and `grow`, on the pop-ups' springs; the page is `Animatable`, so what comes in
  follows how far the card has grown; the scroll is not clipped, for the cards to come in from outside it).
  Back is the same the other way. All of it is the frame's as written, the same for every fund. The buttons
  on the cards and the three rows open nothing yet: no frame draws them open. An earlier frame of the page had
  the fund's name under the page's, why in the serif, "Sell Fund" under both funds and no rows.
- `-mf` (or any `-mf…` flag) opens the mutual funds homepage, second version (`Sources/MutualFundsHomeV2.swift`,
  Figma `sub7vIn6sMBlHb4SIWHyek` node 118:26118, which took the place of 101:17619 and 47:6749, with its top as node 129:27417 has it: a back button and the three tabs ("All", "Portfolio", "For you") stay at the top, and under them "Mutual funds", the search field, the category cards, the ranked card and lists with "FUND / 3Y RETURNS" over each, and "All mutual funds" at the end: kind chips that open the kind's page, over a card of the top eight small cap funds). A tap on "3Y RETURNS" brings up the stretch picker (node 118:26105, `FundPeriodPicker`); the pick applies to every list on the page. The catalogue has no 1M or 6M returns: those two are sample figures (`ListedFund.returned(over:)`). Search is built in place (`Sources/MutualFundSearch.swift`): the explore page's field puts a card of funds over the page (node 161:7836; the card stays put and the funds scroll inside it, `FundSearchCard`): all 1,150 while nothing is typed (the page's eight first, as drawn), then the funds found for what is typed, with a round cross button after the field to cancel; a category page's field narrows its own list, which no frame draws. The list has Direct plans only; "regular" among the words typed (or its start, from "reg") finds the same funds as their Regular plans (`ListedFund.regularPlan`: sample figures, each return lower by a sample yearly cost). A Regular plan's page (node 188:13171, `Sources/MutualFundRegular.swift`) writes "- Regular Plan" after the name; once the page is in, "Regular" is painted red from its leading end, and halfway through that the card 188:13572 ("Regular fund costs more") comes out of the middle of the word's foot on the pop-ups' springs. Its cross sends it back into the word; "View Direct Fund" pushes the Direct plan's page in over the Regular one (`FundPush`), and back from it is the Regular page again. "Portfolio" brings up the portfolio page in the explore page's place (node 137:28193, `Sources/MutualFundPortfolio.swift`; `-mfPortfolio` opens on it): what is held as a chart and three figures, then the funds held, every figure the frame's own. Its chart is drawn from the frame's own two lines (`Sources/MutualFundPortfolioHistory.swift`): a stretch (1M to All) shows the end of that history, six years long, and a drag across the chart reads it; under "All" the figure at its top is the frame's, under the others it is worked out from the chart. A tap on a fund held pushes its investment details in over the page and its foot (node 232:18617, `Sources/MutualFundInvestment.swift`; `-mfInvestment` opens on it), with the fund's own figures: what its row says it is worth, and from how that has moved what was put in and the gain (a sample). The chips and "RETURNS" do not respond yet, nor does anything on the investment page but its back button, and "For you" has no page. A tap on the explore page's search field sends the field up into the bar, where it takes the tabs' place while search is up. The first version (`Sources/MutualFundsHome.swift`, node 10:4545
  The first time the explore page is up, the introduction is over it and its foot (`Sources/MutualFundsIntro.swift`,
  shown by the app's root, `fundsIntro`; nodes 494:7284, 541:19033, 541:19881): one card with the top of a phone
  drawn in it, three pop-ups by "Next". First a list of five funds (the best large cap fund by score, then four
  of other kinds, the same every time), each fund's rating popping in after the last once the card is in; then
  the list zooms into the first fund, whose dial comes out of its logo with its rank; then the dial's score
  comes in. The frames draw the second with the score and the third without: the owner asked for the rank first
  and the score after. The owner then asked for the dial here to be the fund page's new one (917:6334,
  `FundDial.Still(worded: true)`), which these frames do not draw: the wheel with "FUND 1 RANK" first, then
  "SCORE", the half ring and the score. A fourth "Next" takes it away for the rest of the launch.
  Under the top, "Categories" is node 597:20929 (`categoryGrid`, which took the place of the row of category
  cards): six white tiles three to a row, each a drawing over a name. Equity, Debt and Hybrid open their pages;
  Index funds, ELSS and View all open three kinds added for it (`FundCategory.index`, `.elss`, `.all`). The list
  of funds has only one index fund, so that page has one.
  The top of the page under "All" is node 445:8118 (`Sources/MutualFundsHomeHero.swift`), which took the place
  of "Mutual funds" over the search field: the search field first, 15 under the status bar (it is in the bar over the page, `bar`, and stays there as the page scrolls: the page fades out under it by a mask on its scroll view), then the fund
  page's dial as a picture (`FundDial.Still`, rank 1 and score 3.7, nine tenths of its size, with nothing to tap
  or turn), "SEBI Registered Wealth Advisors", "Mutual Fund Ranks & Ratings are vetted by wealth advisors" and a
  black pill, "Learn more", which does nothing yet. Its ground (`FundsHomeHeroGround`: #FFEEE5 with a blurred
  grey block) is drawn behind the page from the status bar's foot, up under the status bar, and goes with the
  page's scroll (`FundsHomeScroll`).
  with sections 15:6246, 15:6247 and 15:6248 and the fund houses' map 15:6337 in
  `Sources/MutualFundsHouseMap.swift`) is behind `-mfHomeV1`. A fund opens `Sources/MutualFundDetail.swift`,
  which has two layouts: the card one (node 101:15915) is what opens, and the sheet one (node 101:15002) is behind
  `-mfFundV2`. The card page's top follows node 433:4867: the fund house over the name (its logo on a tile, and
  its name in the tertiary ink), the name (Outfit SemiBold 35/39 in the frame, GT Walsheim Medium here), then the
  fund's rank and score on a watch's dial (node 433:5154, which took the place of the badge of discs, 379:19118;
  `FundRankBadge` and `FundDial` in `Sources/MutualFundRankBadge.swift`), "by advisory" under it (Merriweather in
  the frame, Reckless here), and the tabs, the chosen one black on a white pill inside a black edge. The frame
  makes the dial of pictures and vectors; here it is all drawn in code, every part measured off the frame's
  picture of the dial and its render at four times the size: the white dial and its edge, 48 ticks and the
  minutes in fives (their figures drawn as lines, in the picture's squared face) at the picture's own angles,
  ten enamelled hour markers on polished frames lit from the top leading side (none at twelve or three), "SWISS
  MADE" round the foot, the hole, the rank (the frame's "1" is its picture's outline, traced; any other rank is
  in Superclarendon Black), the score (Syncopate Bold in the frame, the system's widest heaviest face here), and
  the ring about a point under the dial's middle, white in a grey edge with its shadow, as much of it lime as the
  score is of five (3.7 goes round to 106 degrees, as the frame's does). The dial's outer part is the rank and its ring the score. The rank is where
  the fund stands among its like (`FundRanking` in `Sources/MutualFundData.swift`: a listed fund among the
  Direct plans of its SEBI category by the list's score, a sample fund among the samples of its kind by rating),
  and the score is the fund's rating. There are 40 ranks at most (`FundRanking.most`, which was 25: the owner asked for 40): the 40 best of the fund's
  like, a fund that stands lower having the 40th place on its own dial. A sample fund's own kind has only a
  handful of samples, so the list's best funds of that kind are ranked with them (`MutualFund.kind(of:)`), by
  rating and then by return, no two of one name; a rank of two figures is set smaller, to
  go between the markers. A drag round the outer part (from just outside the ring to a little past
  the dial's edge, going round more than in or out) turns through the ranks, one for every hour gone round,
  clockwise down the list, with a tick at each and no further than the first or the last: the page then shows
  the fund that stands there (`turned` in `MutualFundDetailView`; house, name, score, ring and cards are that
  fund's). The house and the name change by place as well as by fading (`turnSlide`, `FundTurnSlide`): the
  name goes the way the rank does on the wheel, as the owner asked (it was the other way): turned to a worse
  fund, clockwise, its name comes in from the leading side as the one before it goes out to the trailing side,
  and a better fund's the other way. The one going out
  grows smaller (to 0.86) and blurs away as it leaves, gone by halfway; the one coming in is small and blurred
  and clears and grows to its size as it reaches its place, so the two are not read through each other. The outer part goes round with the finger (`spin`: the face turned as printed, the markers drawn
  turned with their light from the same side) and settles on the hour of the rank turned to on letting go; past
  the first or last rank it gives a fifth as far and goes back. The rank stays at twelve and the ring and score
  in their place; a marker that comes round under the rank is not drawn while it is within 12 degrees of the
  top (`FundDial.markerShows`). The dial itself stays where it is, the name keeping two lines' room whatever its
  length. The dial as it now stands is node 541:11225: "FUND RANK" curved over its top, outside it, inside the
  opening of a thin line round the dial (`FundDial.Bezel`); "SCORE" curved over the score (`FundDial.ArcWord`);
  the score over the dial's middle; the ring lower, over the markers at the dial's foot, with the markers at
  five, six and seven and "SWISS MADE" not drawn while the ring is on the dial (`markerShows(at:foot:)`,
  `Places.footCovered`); and the rank up against the dial's top, over the "60". Figma has the two words as text
  on a path, which its export does not give: each letter's place, size and colour is measured off the frame's
  render (`FundDial.rankWord`, `scoreWord`), in Reckless and GT Walsheim. The words and the line are on the
  whole dial only. The dial as a picture on the explore page keeps the places it had (`FundDial.pictured`).
  The dial on a fund's page is now node 917:6334, which took the place of the watch's dial there (541:11225, and
  everything said of that dial above: its ticks, markers, lifted middle, "SWISS MADE", line and green ring): a
  soft wheel 201 across, open in the middle (`FundDial.Wheel`, `WheelEdge`, `WheelCast`: the frame's angular
  gradient, the line inside its two edges, the shade inside them 0 6 14 at 9% and the shadow it casts 0 3 36 at
  9%), with the rank at its top between "FUND" and "RANK" (`rankLetters`), and in its opening "SCORE"
  (`scoreLetters`), the score, and a half ring under it (`FundDial.ScoreArc`, 917:6338: gold for as much of it
  as the score is of five, from its leading end, the rest its pale ground). Every value is read from the Figma
  file itself (fills, stops, transforms, effects, arcs), not measured off a picture, and brought to the dial's
  200 so that the wheel's middle is where the watch's dial had its own. The words are text on a path in Figma:
  each letter's foot and turn are taken off the frame's outlines of them (`FundDial.Letter`). Outfit in the
  frame (Bold 41 for the rank, Medium 13 and 15 for the words) is the dial's own face here, GT Walsheim Medium;
  a rank of two figures is set at 38, where it is as wide as the frame's "23" and clear of the words. The rank
  is 3 before the wheel's middle, as the frame has it. The frame's ring is drawn for 3.7 under a score written
  as 4.3; here the gold is the score's own share. The frame turns the ring's ellipse a quarter turn, and its
  shadows with it, so the ring's shadow falls to the trailing side: kept as the frame renders it. Turned through
  the ranks, the wheel's colours go round and its words, shade and rank stay. The ripple in is the wheel, its
  two words, the ring, the gold with the score, then the rank. The sheet that opens out of the dial carries the
  same dial (`FundDial.Still(worded: true)`). Zoomed and taken apart (which have no new frames) it is the same
  wheel and half ring in the places the watch's parts had, drawn as large as those were. The watch's dial is
  still what the explore page's top and the page's last part draw (`FundDial.Still`, 437:7139), whose frames
  have not changed; the introduction has the new dial, as the owner asked. The owner then asked for the dial's colours to say how the fund stands, which
  no frame draws: after the seventh rank (`FundRanking.best`, `FundDial.fallen`) the wheel's yellow is a soft red
  (`Ink.wheelFallen`, which comes over the yellow as the dial is turned), and the ring's fill is lime green for a
  good score, from 4, and red under it (`FundDial.good`, `Ink.fillGood`, `Ink.fillPoor`), in place of the frame's
  gold. They also asked for the score to be less after the seventh rank: the dial, the sheet out of it and the
  page's last part write `FundRanking.score(of:)`, which is the fund's own rating among the first seven and after
  them no more than a score going evenly from 3.4 at the eighth to 1 at the last. The lists' rows and "Decade
  rating" still write the fund's own rating. The owner asked for the rank to move, on a turn, as if the ranks
  were written round the wheel in order, in place of the system's changing numbers: `FundDial.RankRing` draws the
  rank at the top and the one either side of it an hour apart on the wheel (`rankHour`, as far as a turn of one
  rank goes), each going round with the finger and turned as the wheel is there, seen through a window between
  "FUND" and "RANK" and fading as it leaves the top (`rankWindow`); the ring is counted from the rank the dial
  opened on (`ringRank`, `ringSpin`). The changing numbers are still how the rank's digits come in with the
  ripple. They also asked for the dial to be larger while a finger is turning it or turning it over, and
  back on letting go (`held`, `heldScale`): 1.2 times its size, about its own middle (it was 1.3, then by a misreading
  twice, which was too much: the owner meant 1.3 down to 1.2); and it goes a fifth as far as the finger has
  gone, 28 at most (`drift`). Not taken from 917:6334's page (722:14808), since only the dial was asked for:
  "Direct • Equity • Flexi Cap" between the name and the dial, and no "by advisory" under the dial.
  Under "Research" is node 541:11332 (`FundResearch` in `Sources/MutualFundResearch.swift`): the advisory's
  research as one long article on a card 368 across, in sections each after a rule (a note with a thumb, lines
  with green highlights, a chart or table card, a caption, and a question in a pill), then "Our read", the
  small print and "How this affects my portfolio?". The frame is written for Parag Parikh Flexi Cap and the
  owner asked for it to be the same for every fund for now: every word and figure is the frame's. Bar charts and
  tables are drawn; the score's bar, the two gauges, the timeline, the rivals' zones and the worth cards'
  grounds are the frame's SVGs (`MFResearch*`). The questions and the last pill do nothing yet. Over the tabs
  under "Research" the words are the fund's 10-year SIP returns, "by advisory", and "Verified data source ·
  PPFAC Factsheet" (494:8435, 593:20815).
  The cards under "Market" are node 541:10823, nine of them 23 apart: the advisor's recommendation (`FundSwitchAdvice`,
  node 839:3366: "Switch your fund", why, a fund to sell and one to buy on white rows, and "View switch
  details"; in the colours of 923:6376, which the owner gave for it: a #FCF0E5 ground with a
  #FFF5D2 light, a #301402 pill, and a hairline round each row (`FundSwitchRow(edge:)`); the portfolio page's
  card and the switch plan's page keep the #1F1513 pill their own frames have. That frame also draws a mark
  between "by" and "advisory team", which is not taken: only its colours were asked for) and the user's
  investment (`FundYourInvestment`, node 839:5868: the holding's worth and its rise over what was put in); the
  two took the place of the advisor's review 541:15098 and its meter, and of the one widget 826:16259 that had
  both. The frames' own words for every fund, their Outfit lines in GT Walsheim, and their chevrons and the pill doing
  nothing yet. The frames stand 27 apart; on the page they are 23 apart, as its cards are, the chart (`FundGrowthChart` `.card`: the return, "vs
  Avg small cap 12.5%" with that average's line in cyan beside the fund's, from `FundRanking.average`, the curve
  the card's whole width with no prices, the chosen period ringed, and "Details as of 23 Nov 2025" under the
  facts), "Holdings" as a squarified map of the largest twenty (`FundHoldingsMap`), "Market cap split" and
  "Sector exposure" as rings (`FundPie`; the split by size is sample data by the fund's kind, `capSplit`),
  "Minimum investments" (`FundMinimums`), "Fund charges" with what is said of each (`chargeLines`), "Fund
  managers" and the fund house (its pills without chevrons now). All but the chart, charges, managers and house
  are in `Sources/MutualFundCards.swift`. The frame took away the calculator and "Decade fund rating" written
  large, which are no longer on this page (`FundCalculator` is kept). The sheet layout (`-mfFundV2`) keeps the
  cards it had. Holdings, sectors and the chart still open out into their pop-ups, which are as they were.
  After the last card the page ends with node 541:14860 (`FundRankReview` in
  `Sources/MutualFundRankSheet.swift`), the screen's whole width on a ground that goes from the page's into a
  pale yellow: "Fund rank and review", the dial as a picture (the frame's older one, the score over the ring and
  no words), the fund's rank in its kind (`FundRankLine`), the score's card (`FundScoreBreakdown`, shared with
  the sheet), and under a rule "by advisory research team" with "View research", which goes to the page's
  "Research" at its top (no frame draws what it opens).
  A tap on the whole dial opens "Fund rank & review" (node 532:9525, `Sources/MutualFundRankSheet.swift`,
  `rankSheetLayer` in `MutualFundDetailView`): a sheet 11 from the screen's sides that opens out of the dial as
  the page's cards open into their pop-ups, the dial carried up into it (`FundDial.Still(worded:spin:)`, drawn
  over the sheet). It has the fund's rank in what it is ranked among (`FundRanking.among`, "In Large cap funds"
  over "2nd Rank") and its score with dots (one for each whole point) and, as the frame writes them, six lines
  of what the score is made of, three of them the same. The cross or a tap outside closes it back into the
  dial. The tap used to flip the dial to "by advisory"; a sideways drag across the dial still does.
  The whole dial has the frame's two shadows (437:7894): a shade inside its top edge, 0 8 2 at 7%
  (`FundDial.TopShade`, which stays at the top as the dial is turned), and the shadow it casts, 0 2 8 at 9%;
  neither is on the zoomed dial or the dial taken apart, whose frames have none. The dial is shown three ways (`FundRankBadge.Showing`, every part's place for each in
  `FundDial.Places`), and goes from one to another as one thing when a tab is tapped (`tabChange`). Under
  "Market" it is whole, as above. Zoomed (Figma 454:10084, the dial 454:10539) was the "For you" tab's way, which
  the page no longer has; the dial can still be shown so (`.score`), and nothing on the page does. It is zoomed
  into its ring: the face grows about the ring until its markers and rank are past the rim and gone, leaving a plain
  disc; the ring grows to fill the disc, turning to be open at its foot, the lime keeping the same share of it
  (the frame draws a shorter lime, 165 degrees, for its 3.7); and a finer minute track with only ticks on it
  comes in round the rim (`FundDial.Rim`; the frame makes it of the rim of a picture of another watch's dial).
  Under "Research" (454:10400, the picture 454:10528) it is tilted back and taken apart, each part under the
  last: the face with its markers and the rank, the track as a ring of ticks seen at its sides, the ring, a
  glass disc with the score on it, and a base (`FundDial.Slab`); the frame has one picture for this, and here
  the parts are the dial's own, each tilted as the picture has it (the ones under the face more than the face).
  It comes apart in two goes (`takeApart`, `FundDial.Places(_:apart:)`): the whole dial tilts back first, its
  ring and score still on its face, and then the parts under the face come out from behind it one after the
  other (the ring of ticks, the ring, the glass disc with the score, the base), each sooner after the last and
  quicker to its place, with a tick that grows firmer; leaving the tab, they go back all at once.
  Under "Research" the house and name leave the page for the bar at the top (`barred`), the fund's SIP returns
  are written under the dial with "by advisory" small under them (the frame's own words, the same for every
  fund; `said`), and the page's ground becomes a near white with a soft green glow (`FundGlow`: three blurred
  ellipses, measured against the frame). Only the whole dial is tapped, flipped and
  turned. Not built from the frames: the black pill on the chosen tab, the "i" in the bar's pill, the
  "We suggest switching" card and the "Ask your advisor" field at the foot. It ripples in as the page opens: the dial, its markers, the ring,
  the lime going round as the score rolls in, then the rank; a light tick with each, a firmer one with the rank.
  A tap takes the ripple back (the rank, then the lime and score, the ring and the markers, leaving the
  bare dial as a coin) and flips the coin half a turn about its upright, lifting it a little, to its other side
  (node 375:17798: "by advisory" on #E5D3CD and #DCD5D4 discs in a #CABFBB rim, 188 across; the coin changes
  size while edge on). The frame sets the words in Merriweather Medium, which the app does not have: they are in
  Reckless Medium. A tap on that side flips it back and the ripple comes in again. Taps while either runs are
  ignored. A sideways drag that starts inside the markers turns the coin over with the finger, either way (half a turn for the coin's 190 pt
  width; it lifts most when edge on, with a tick as it passes edge on; on the dial's side the ripple goes back
  as the drag begins). Let go past halfway, or flicked on far enough, it lands on the other side; short of it,
  it springs back. A drag up or down still scrolls the page (`SidewaysDragAttach`, a pan on the page's scroll
  view that decides its way by the finger's speed when its travel still reads zero). The rank is the system's `numericText`, its digits coming one after the
  other 0.28 s apart, as typed digits do: the first rolls up into the middle, the next rolls in as the first moves
  over (a light tick with it); they roll out together when the ripple goes back.
  The card page's two tabs ("Market", "Research") are of the row of nodes 281:8937 and
  274:7013: line icons (`MFDetailTab…`, drawn as templates in the word's colour) and H5 words, the chosen one in
  white on a black pill. The frames' middle tab, "For you", was taken off the page at the owner's word, with its
  content (node 274:7041, which was `Sources/MutualFundForYou.swift`), its yellow glow and the arc over the tabs. Under the chart's card is the calculator (node 286:10629,
  `Sources/MutualFundCalculator.swift`; the frame gives the card alone, not its place): what an amount comes to,
  put in monthly or once, over 1M to All ("All" is ten years here), at 13.8% a year, which is what the frame's own
  figure works out to, for every fund; its slider runs from Rs1,000 to Rs31,000. At the foot of the page, under the rating, is the fund house's card
  (node 286:10328, `Sources/MutualFundHouse.swift`), where an earlier frame left an empty card: the fund's own
  house's logo and name, and the frame's own date, AUM, phone and address for every house (samples, as written,
  "Fund obkective" and "G Bloack" included). Its two pills do nothing yet. The first version (node 37:3821) was replaced and is only in git. Its cards are widgets:
  a tap on the chart, Fund holdings or Sectors exposure opens the card out into a pop-up (only the holdings' is
  drawn, node 101:17152; the other two are made in its manner), a hold lifts any card with questions, and a
  swipe right sends it to the advisor's composer, which comes out of the page's own "Ask advisor" pill
  (`advisorComposer`, `askable(.fundCard(…))`). Once the name has scrolled away the bar at the top carries it in a pill
  beside a larger back button (node 105:19390). The chart is `Sources/MutualFundGrowthChart.swift`. Its content is from
  `Sources/MutualFundData.swift`. The second onboarding needs `-onboarding`.
- The mutual funds screens were checked on the simulator and on a device; they have no UI tests yet.
- `Resources/mutual_funds.json` is the owner's list of 1,150 active mutual funds (a copy of the owner's Claude sheet
  "Active mutual funds in India — metadata and returns", read 2026-11-23; its link is not kept in this public repo), with `Sources/MutualFundCatalogue.swift`
  to filter, rank and search it and `Tests/MutualFundCatalogueTests.swift`. The category pages read it
  (`Sources/MutualFundCategory.swift`, Figma 79:12035, which took the place of 13:5191: a line about the kind, a
  "What are …?" pill, a row of kinds that swaps the page, "FUND / 3Y RETURNS", and "Highest 3Y return" on the
  first fund; opened from the homepage's kinds, its category cards and
  the ranked card's expand button), and so do the second homepage's own lists: each is the top three of its
  category by three-year return (small cap, mid cap, infrastructure), and the cube list is small caps four to
  six. Its two small charts are as drawn, with the frame's one-month figures, and open their real funds. The
  first homepage (`-mfHomeV1`) still has the frames' placeholder funds. The list has
  no sector column, so Banking, Infrastructure,
  Technology and Real estate are told by fund names, and no ratings, so a row's figure and dots are a score made
  from the fund's return within its category.

## 2. How the owner works

These are standing instructions, gathered over the sessions.

- **Follow Figma exactly.** Positions, sizes, copy and colours come from the node the owner links. Typos in
  the Figma copy are kept as they are (for example "Lets see how to use the app").
- **Do not add what was not asked for.** No extra screens, controls, copy or animation.
- **No staggered appear transitions by default.** Content shows at once unless the owner asks for a reveal.
  Reveals already in place that the owner has seen and kept stay.
- **Do not change the first onboarding (v1).** Changes to shared v1 files must be additive and leave v1's
  behaviour as it was (a new parameter with the old value as its default).
- **Keep what is replaced when asked.** When the owner says to retain a version, put it behind a launch flag
  rather than deleting it (see section 6).
- **The default launch opens the area being worked on**, from that area's entry screen. A change hidden behind
  a flag is not reachable for the owner, who runs the app without flags.
- **Commit and push only when asked.**
- **Never send the owner's personal details to outside services.** Downloading public assets needs a yes
  first (the 50 company logos were approved once; that does not carry over).
- The owner uses the Simulator while tests run. A stray tap can fail a UI test once; rerun before believing a
  failure.
- Instructions arrive terse and with typos. Read them for intent, and when one can be read two ways, say which
  reading was taken.
- Names the owner uses: **"advisory animation"** is the transition before "Meet your personal advisor"
  (`WorldBefore`), not the research-document animation.

## 3. Build, run, test

Always `cd` to the project folder first.

```bash
D=174632DC-4744-4970-869D-80F9693E14FF          # iPhone 17 Pro simulator, 402 × 874 pt, top inset 62

xcodegen generate -q                             # after adding or removing any file

xcodebuild -project MutualFundsPrototype.xcodeproj -scheme MutualFundsPrototype \
  -destination "id=$D" -derivedDataPath build build \
  | grep -E "\.swift:[0-9]+:[0-9]+: error|BUILD (SUCCEEDED|FAILED)"

# one UI test
xcodebuild -project MutualFundsPrototype.xcodeproj -scheme MutualFundsPrototype \
  -destination "id=$D" -derivedDataPath build test \
  -only-testing:MutualFundsPrototypeUITests/GestureTests/testOnboardingV2ReportCompare \
  | grep -E "\.swift:[0-9]+:[0-9]+: error|TEST BUILD|Test Case|\*\* TEST"

python3 tools/lint/check_ds_rules.py             # must stay clean
```

- Use `build-for-testing` then `test-without-building` to split a slow run. UI tests can take several minutes;
  give the command a long timeout.
- Simulators are managed with **simslim** (`/opt/homebrew/bin/simslim`): `simslim boot $D`, then
  `xcrun simctl bootstatus $D`. `simslim erase` and `simslim delete` destroy data: ask first.
- Install and launch by hand:
  `xcrun simctl install $D build/Build/Products/Debug-iphonesimulator/MutualFundsPrototype.app`, then
  `xcrun simctl launch $D com.kushal.prototype.MutualFundsPrototype <flags>`, and `open -a Simulator`.
- Screenshots from a UI test: prefix `xcodebuild` with `TEST_RUNNER_SHOTS_DIR=<dir>`; tests read `SHOTS_DIR`
  in their `shot(_:)` helper. Write them outside the repo and delete them afterwards.
- Recording: `xcrun simctl io $D recordVideo --codec h264 -f out.mov` in the background, stop it with
  `kill -INT`. For timing, read real packet times with `ffprobe` (`packet=pts_time`) and extract frames with
  `-fps_mode passthrough`; the `fps=` filter gave wrong frames. If it says "Host recording is already in
  progress", `simslim shutdown $D` then `simslim boot $D`.
- Temporary tests written for a recording (`testTMP…`) must be removed afterwards. None remain now.

## 4. Launch flags

| Flag | Opens |
|---|---|
| none | the area last worked on (`MutualFundsPrototypeApp.plainArea`): the mutual funds' portfolio page, for now |
| `-portfolioPage` | the mutual funds' portfolio page (`FundPortfolioPage`, Figma 839:7899 with the review of 808:14756), pushed over the tabs |
| `-tabs` | the app under its three tabs (`AppTabsView`), on the homepage |
| `-tab portfolio`, `-tab chats` | the tabs, on that one |
| `-mf` | the mutual funds homepage, second version (`MutualFundsHomeV2View`, Figma 101:17619) |
| `-mfHomeV1` | the first mutual funds homepage (`MutualFundsHomeView`), with the fund houses' map |
| `-mfFund` | the homepage with the drawn fund's page (`MutualFundDetailView`, Figma 101:15915) already pushed over it. Each fund's content is in `Sources/MutualFundData.swift`; a listed fund's name, house, NAV and return are real and the rest is sample data |
| `-mfNoIntro` | with `-mf`: the explore page without the introduction over it (`FundsIntro`). `-mfIntro` asks for it. A launch into any other page of the mutual funds' has none |
| `-mfResearch` | with `-mfFund`: the fund page opens on its "Research" tab, the dial taken apart |
| `-mfFundV2` | fund pages in the sheet layout (Figma 101:15002) instead of the card one; add it to `-mfFund` or to `-mf` |
| `-onboarding` | second onboarding from its first screen |
| `-onboardingV1` | the first onboarding, whole |
| `-onboardingStep N` | second onboarding at step `0` (intro) or `20` (opening) |
| `-onboardingV2Stage N` | the opening at stage N, 0 to 13 (use with `-onboardingStep 20`) |
| `-onboardingPhone`, `-onboardingOTP`, `-onboardingPAN` (or `-onboardingIdentity`) | the intro at its number, code or KYC frame |
| `-onboardingIntroV1` | the first onboarding's intro (PAN looked up) inside the second |
| `-researchGather` | the earlier research frame: documents gathering into a report on a phone |
| `-reportSimple` | the other report-making version (section 6) |
| `-home`, `-homeV1` … `-homeV4`, `-fund`, `-fd`, `-fd…` | home page versions as they were before the tabs (their own bar at the foot), fund page, fixed deposits |
| `-experience chat` | the standalone chat (the `ChatPrototype` scheme) |

Example: `-onboardingStep 20 -onboardingV2Stage 6` opens on the topics frame, one tap from the report.

## 5. The second onboarding

### Files

| File | What it holds |
|---|---|
| `Sources/OnboardingV2.swift` | `OnboardingVersion`, `OnboardingFlowV2`: step 0 is the intro, step 20 the opening, then `onFinish` |
| `Sources/OnboardingV2Intro.swift` | `OnboardingIntroV2View`: welcome, mobile number, OTP, KYC |
| `Sources/OnboardingV2Welcome.swift` | `OnboardingWelcomeV2View`: the opening, one staged view of about 2,900 lines |
| `Sources/OnboardingV2Guides.swift` | `OnboardingV2HoldWidget`, `OnboardingV2SwipeWidget`, `OnboardingV2LevelsWidget` |
| `Sources/OnboardingComplexity.swift`, `OnboardingAnalysis.swift`, `OnboardingIntro.swift` | v1 files with additive changes only: `ComplexityCard.quick` and `soft`, `HeatSweep.glass`, `ReportReel.held`, and `PhoneNumberField` / `OneTimeCodeField` made non-private |
| `UITests/GestureTests.swift` | `testOnboardingV2Welcome` (full walk-through, launched with `-reportSimple`) and `testOnboardingV2ReportCompare` (default version, from stage 6) |

The long doc comment at the top of `OnboardingWelcomeV2View` describes every frame with its Figma node and is
kept current. Read it before changing anything in that file.

### Intro (`OnboardingIntroV2View`)

Stages `welcome, mobile, otp, kyc`. Figma: 1341:1275, 1362:6812, 1362:6984, 1362:7246, tick 1362:7536.

- Welcome: a phone mock with a looping scripted finance chat (`IntroChat`), the Decade mark, heading,
  "Agree & Continue", and a terms link.
- Mobile: Continue enables at 10 digits. OTP: "Change number" goes back; no resend countdown, no auto-advance.
- KYC slides up from the bottom with fixed details. Continue shows a green `DoneTick`, and 1.1 s later the
  flow moves on. The v1 PAN loader is not part of this flow; it survives behind `-onboardingIntroV1`.

### Opening (`OnboardingWelcomeV2View.Stage`)

| # | Stage | Heading | Figma | What happens, and how it moves on |
|---|---|---|---|---|
| 0 | `welcome` | Welcome to new standard of wealth advisory | 1267:12910 | four cards, two by two, no horizontal scroll. Continue |
| 1 | `simplest` | Proactive, so you don't miss | 1251:12475, phone 1341:2551 | `FindingsTurn`: one finding at a time between two handles, three background washes in turn. Continue |
| 2 | `research` | Analysis backed by research | 1267:15806 | `TurningBook`: a blank book with turning pages, no phone. Continue |
| 3 | `meet` | Meet your personal advisor | 1341:2567, 1362:5808 | the advisory animation (`WorldBefore`), then her portrait and the "Ask your advisor" pill with "Tap to try!". Tap the pill |
| 4 | `access` | Access your advisor anytime | 1249:6146 | **no longer visited**: `advance()` skips it from `meet`. Kept in the enum |
| 5 | `typing` | none | 1362:6195 | tick, pill rides up over a keyboard. Moves on by itself after 1.9 s |
| 6 | `topics` | Tell your advisor to research on a topic | 1251:7096 | prompts in two columns on the phone. Tap one |
| 7 | `chat` | none | 1354:3723 | tick at once. `ResearchRun` scrolls what the advisor goes through, in steps, for 4.75 s, then the report comes clear from the top down |
| 8 | `simple` | We do the work so you don’t have to | 1519:10715, 1277:18139 (before: 1249:4944, 1249:5255) | the compare line: report on the left, simple version on the right. Continue |
| 9 | `usage` | Lets see how to use the app | 1362:7957 | words alone, no phone. Moves on after 1.9 s |
| 10 | `hold` | Hold any widget to get curious | 1249:2716 | hold the widget. Tick, then on by itself 0.6 s after the questions show. No Continue |
| 11 | `swipe` | Swipe and get specific | 1251:6920 | swipe the widget. Tick, then on by itself. No Continue |
| 12 | `levels` | Adjust to what feels comfortable | 792:13117 | reading-level card and slider; the level changes immediately. Continue |
| 13 | `connect` | All set! Connect your portfolio & get insights | 1251:12800 | "Connect mutual funds" brings up `MFCentralImportSheet`; going on from it ends the onboarding |

Stage timings live in the `.task(id: stage)` switch in the view's `body`. `next()` is a tapped advance (with
a haptic); `advance()` is the plain one.

### The compare frame (stage 8), the most recent work

- `Compare` is an `@Observable` class holding `split` (0 is all simple, 1 is all report), `reportLeads`
  (derived in `split`'s `didSet`, true above 0.5), `focusing`, `shown`, `touched` and `simplified`. It is kept
  apart from the view's `@State` so dragging the line redraws only `CompareLayer`.
- Two tabs sit over the phone (1519:11060): "Research" and "What you read". The chosen one is the side with more of
  the screen; tapping one takes the line to its place (off to the right, or to `splitRest`).
- The report lands in full under "Research" and is left for 0.9 s (`researchRest`). Then the tabs change over and the
  line comes in from the right by its handle (1519:11049) to rest at `splitRest = 0.25` (three quarters simple).
- The side with less of the screen is blurred (`unfocused = 7`), and the two sides swap over
  `refocusing = .easeInOut(duration: 0.9)` when the line crosses the middle. The blur starts only once
  `focusing` is true: as the line comes in, when a tab is tapped, when a drag starts, or on the accessibility adjust
  action.
- Dragged all the way left, the heading becomes "Decades of research, simplified for you".

### How the opening is built

- **Layout.** Frames are 390 × 840 in Figma. On device: `side = (screenWidth − 390) / 2` and
  `y = figmaY − 44 + top`, with `top` from `@Environment(\.onboardingTop)`. Views are placed with the
  `.at(x, y)` helper.
- **One view, many stages.** The ground and the status-bar rule stay put; headings change through the
  `Wording` transition; the shared spring is `move = .spring(response: 0.6, dampingFraction: 0.84)`.
- **The phone** is drawn once and moves between stages (`Stage.deviceTop`, `Stage.veil`). It shows when
  `(stage == .meet && met) || (stage >= .access && stage < .connect && stage != .usage)`. At `meet` and
  `typing` it is drawn larger (`loneZoom`) with only the pill visible.
- **Time-driven drawing.** `GatherField`, `DocStream` and `TurningBook` are `TimelineView(.animation)` with
  `Canvas`, using seeded xorshift shuffles so each run looks the same.
- **Haptics** go through `Haptics` (`tap`, `beat(strength:)`, `landed`, `settle`, `prepare`). They have not
  been felt on a real device.
- **Styling.** Onboarding files are not in the lint's `ADOPTED` list. They match Figma with `FigmaFont`,
  `Color(hex:)`, raw `Text` and `GapText`, with `// Gap:` comments on off-scale values. Keep that for the
  onboarding. Screens outside it follow `CLAUDE.md`.

### Things that have gone wrong before

- A view removed from a `ZStack` drops behind its siblings and vanishes at once unless it has an explicit
  `.zIndex`. On the phone: `ResearchRun` 1, `CompareLayer` 2. (The phone no longer draws an island.)
- `.animation(nil, value:)` on a moving view also kills its position animation. Scope it:
  `.animation(nil) { $0.opacity(...) }`.
- The report under `ResearchRun` is the real v1 chat run unseen at `chatPace = 40`; `reportUp()` waits 0.5 s
  for it to settle before `chatReported` is set. Shortening either brought back a blank frame at the hand-off.
- The level card collides with its own text at 292 wide, so it is laid out at 326 and scaled down.
- In UI tests, states that last about a second (the tick) cannot be asserted reliably because of XCUITest's
  idle wait. Assert what follows, or wait for disappearance. Use `.firstMatch` where the hidden chat
  duplicates a label.

## 6. Versions kept behind flags

| What | Default | Kept version |
|---|---|---|
| Report making after a topic is picked | `ResearchRun`, then the report and the compare line | `-reportSimple`: `SimpleMaking` (a stream of documents on a yellow wash, then the simple report alone, no drag line) |
| Research frame (stage 2) | `TurningBook` | `-researchGather`: `ReportAssembly` on a phone |
| Intro | `OnboardingIntroV2View` | `-onboardingIntroV1`: v1 intro with the PAN loader |
| Whole onboarding | v2 | `-onboardingV1` |

The switches are `static let compares` and `static let gathers` in `OnboardingWelcomeV2View`, and
`firstIntro` in `OnboardingFlowV2`.

## 7. Figma

- File key `q8Ms61bjVPwvXtyroY01ed` for the onboarding. (The design system's file is in `CLAUDE.md`.)
- The owner links nodes as `node-id=1362-7957`; the same node is written `1362:7957` in code comments.
- The usual Figma MCP connections were not working in the last session. What worked: with the Figma desktop
  app open and its Dev Mode MCP server on, it listens at `http://127.0.0.1:3845/mcp`. A short JSON-RPC script
  can call `get_design_context` and `get_metadata` there, and assets download from
  `http://localhost:3845/assets/<hash>.svg|png`. If the port refuses connections, Figma desktop is closed or
  the server is off; ask the owner to open it.
- New images go into `Resources/Assets.xcassets` as their own image sets. Use the asset Figma gives; do not
  redraw it.

## 8. Open items

Waiting on the owner:

- The third point of the "Wealth intelligence is powered with" sheet (`Sources/OnboardingResearchIntro.swift`,
  a v1 screen). The owner said they would supply it. Do not invent one.

Known and already told to the owner, none of it asked to be fixed:

- Haptics are untested on a device.
- The advisor's entry in the advisory animation was asked for "0.4x slow"; it was read as 0.4× speed.
- In the default version the report appears about 4.75 s after the topic tap.
- A prompt pill reading "Is Parag Pareikh…" is clipped and misspelt, as in Figma.
- White text on the mauve findings card is low in contrast.
- VoiceOver may expose the hidden report's text while `ResearchRun` covers it.
- The KYC date-of-birth placeholder was replaced with `15/08/1999`.
- The 50 extra logos in the advisory animation were chosen by which sites served a large enough icon, not by
  importance.
- The KYC green tick has not been captured in a screenshot.
- `OnboardingFlowV2`'s doc comment still says the swipe's Continue ends the onboarding; it now ends from the
  connect frame's MFCentral sheet.
