// Syncgram Night — Syncthekey palette applied to the default dark theme.
import Foundation
import UIKit
import TelegramCore
import TelegramUIPreferences

public let defaultDarkPresentationTheme = makeDefaultDarkPresentationTheme(preview: false)
public let defaultDarkColorPresentationTheme = customizeDefaultDarkPresentationTheme(theme: defaultDarkPresentationTheme, editing: false, title: nil, accentColor: UIColor(rgb: 0x4e6cec), backgroundColors: [], bubbleColors: [], animateBubbleColors: false, wallpaper: nil, baseColor: nil)

private extension PresentationThemeBaseColor {
    var colorWallpaper: (BuiltinWallpaperData, Int32, [UInt32])? {
        switch self {
        case .blue:
            return nil
        case .cyan:
            return (.variant5, -30, [0xa4dbff, 0x009fdd, 0x527bdd])
        case .green:
            return (.variant3, -20, [0x7fa381, 0xfff5c5, 0x336f55, 0xfbe37d])
        case .pink:
            return (.variant9, -35, [0xe4b2ea, 0x8376c2, 0xeab9d9, 0xb493e6])
        case .orange:
            return (.variant2, -40, [0xfec496, 0xdd6cb9, 0x962fbf, 0x4f5bd5])
        case .purple:
            return (.variant6, -30, [0x8adbf2, 0x888dec, 0xe39fea, 0x679ced])
        case .red:
            return (.variant4, -35, [0xe4b2ea, 0x8376c2, 0xeab9d9, 0xb493e6])
        case .yellow:
            return (.variant1, -30, [0xeaa36e, 0xf0e486, 0xf29ebf, 0xe8c06e])
        case .gray:
            return nil
        case .black:
            return nil
        case .white:
            return nil
        case .custom, .preset, .theme:
            return nil
        }
    }
}

public func customizeDefaultDarkPresentationTheme(theme: PresentationTheme, editing: Bool, title: String?, accentColor: UIColor?, backgroundColors: [UInt32], bubbleColors: [UInt32], animateBubbleColors: Bool?, wallpaper forcedWallpaper: TelegramWallpaper? = nil, baseColor: PresentationThemeBaseColor? = nil) -> PresentationTheme {
    if (theme.referenceTheme != .night) {
        return theme
    }
       
    var intro = theme.intro
    var rootController = theme.rootController
    var list = theme.list
    var chatList = theme.chatList
    var chat = theme.chat
    var actionSheet = theme.actionSheet
    
    var bubbleColors = bubbleColors
    var monochrome = false
    if bubbleColors.isEmpty, editing {
        let accentColor = accentColor ?? UIColor(rgb: 0x4e6cec)
        if accentColor.rgb == 0xf2f4f8 {
            monochrome = true
            bubbleColors = [UIColor(rgb: 0x1f252f).rgb, UIColor(rgb: 0x1f252f).rgb]
        } else if accentColor.rgb == 0x4e6cec {
            // Syncgram Night: Syncthekey outgoing bubbles (periwinkle fill, deeper highlight)
            bubbleColors = [
                0x3d56c4,
                0x3046a8,
            ]
        } else {
            bubbleColors = [accentColor.withMultiplied(hue: 0.966, saturation: 0.61, brightness: 0.98).rgb, accentColor.rgb]
        }
    } else {
        let accentColor = accentColor ?? UIColor(rgb: 0x4e6cec)
        if accentColor.rgb == 0xf2f4f8 {
            monochrome = true
        }
    }
    
    var badgeFillColor: UIColor?
    var badgeTextColor: UIColor?
    var secondaryBadgeTextColor: UIColor?
    
    var accentColor = accentColor
    if let initialAccentColor = accentColor {
        if monochrome {
            badgeFillColor = UIColor(rgb: 0xf2f4f8)
            badgeTextColor = UIColor(rgb: 0x090b10)
            secondaryBadgeTextColor = UIColor(rgb: 0x090b10)
        } else {
            badgeFillColor = UIColor(rgb: 0xe4585b)
            badgeTextColor = UIColor(rgb: 0xf2f4f8)
            if initialAccentColor.lightness > 0.735 {
                secondaryBadgeTextColor = UIColor(rgb: 0x090b10)
            } else {
                secondaryBadgeTextColor = UIColor(rgb: 0xf2f4f8)
                
                let hsb = initialAccentColor.hsb
                accentColor = UIColor(hue: hsb.0, saturation: hsb.1, brightness: max(hsb.2, 0.55), alpha: 1.0)
            }
        }
        
        intro = intro.withUpdated(accentTextColor: accentColor, startButtonColor: accentColor)
        rootController = rootController.withUpdated(
            tabBar: rootController.tabBar.withUpdated(selectedIconColor: accentColor, selectedTextColor: accentColor, badgeBackgroundColor: badgeFillColor, badgeTextColor: badgeTextColor),
            navigationBar: rootController.navigationBar.withUpdated(buttonColor: accentColor, accentTextColor: accentColor, badgeBackgroundColor: badgeFillColor, badgeTextColor: badgeTextColor),
            navigationSearchBar: rootController.navigationSearchBar.withUpdated(accentColor: accentColor)
        )
        list = list.withUpdated(
            itemAccentColor: accentColor,
            itemCheckColors: list.itemCheckColors.withUpdated(fillColor: accentColor, foregroundColor: secondaryBadgeTextColor),
            itemBarChart: list.itemBarChart.withUpdated(color1: accentColor)
        )
        chatList = chatList.withUpdated(
            checkmarkColor: accentColor,
            unreadBadgeActiveBackgroundColor: accentColor,
            unreadBadgeActiveTextColor: secondaryBadgeTextColor,
            verifiedIconFillColor: accentColor,
            verifiedIconForegroundColor: badgeTextColor
        )
        actionSheet = actionSheet.withUpdated(
            standardActionTextColor: accentColor,
            controlAccentColor: accentColor,
            checkContentColor: secondaryBadgeTextColor
        )
    }
    
    var defaultWallpaper: TelegramWallpaper?
    if let forcedWallpaper = forcedWallpaper {
        defaultWallpaper = forcedWallpaper
    } else if let baseColor = baseColor, let (variant, intensity, colors) = baseColor.colorWallpaper, !colors.isEmpty {
        defaultWallpaper = defaultBuiltinWallpaper(data: variant, colors: colors, intensity: intensity)
    } else if !backgroundColors.isEmpty {
        if backgroundColors.count >= 2 {
            defaultWallpaper = .gradient(TelegramWallpaper.Gradient(id: nil, colors: backgroundColors, settings: WallpaperSettings()))
        } else {
            defaultWallpaper = .color(backgroundColors[0])
        }
    }
    
    var outgoingBubbleFillColors: [UIColor]?
    var outgoingPrimaryTextColor: UIColor?
    var outgoingSecondaryTextColor: UIColor?
    var outgoingLinkTextColor: UIColor?
    var outgoingScamColor: UIColor?
    var outgoingCheckColor: UIColor?
   
    if !bubbleColors.isEmpty {
        var topBubbleColor = UIColor(rgb: bubbleColors[0])
        var bottomBubbleColor = UIColor(rgb: bubbleColors.last ?? bubbleColors[0])

        if topBubbleColor.rgb != bottomBubbleColor.rgb {
            let topBubbleColorLightness = topBubbleColor.lightness
            let bottomBubbleColorLightness = bottomBubbleColor.lightness
            if abs(topBubbleColorLightness - bottomBubbleColorLightness) > 0.7 {
                if topBubbleColorLightness > bottomBubbleColorLightness {
                    topBubbleColor = topBubbleColor.withMultiplied(hue: 1.0, saturation: 1.0, brightness: 0.85)
                } else {
                    bottomBubbleColor = bottomBubbleColor.withMultiplied(hue: 1.0, saturation: 1.0, brightness: 0.85)
                }
            }
        }
        
        outgoingBubbleFillColors = bubbleColors.map(UIColor.init(rgb:))
     
        let lightnessColor = topBubbleColor.mixedWith(bottomBubbleColor, alpha: 0.5)
        if lightnessColor.lightness > 0.735 {
            outgoingPrimaryTextColor = UIColor(rgb: 0x090b10)
            outgoingSecondaryTextColor = UIColor(rgb: 0x090b10, alpha: 0.5)
            outgoingLinkTextColor = UIColor(rgb: 0x090b10)
            outgoingScamColor = UIColor(rgb: 0x090b10)
            outgoingCheckColor = UIColor(rgb: 0x090b10, alpha: 0.5)
        } else {
            outgoingPrimaryTextColor = UIColor(rgb: 0xf2f4f8)
            outgoingSecondaryTextColor = UIColor(rgb: 0xf2f4f8, alpha: 0.5)
            outgoingLinkTextColor = UIColor(rgb: 0xf2f4f8)
            outgoingScamColor = UIColor(rgb: 0xf2f4f8)
            outgoingCheckColor = UIColor(rgb: 0xf2f4f8)
        }
    }
    
    // Reaction pills on outgoing bubbles are drawn in the outgoing text colour, so a light bubble's black text gets
    // black counters rather than white ones that vanish on it.
    let outgoingReactionColor = outgoingPrimaryTextColor ?? theme.chat.message.outgoing.primaryTextColor
    
    var highlightedBubbleFillColor: UIColor?
    if let outgoingBubbleFillColors {
        let middleBubbleFillColor = outgoingBubbleFillColors[Int(floor(Float(outgoingBubbleFillColors.count) / 2))]
        if middleBubbleFillColor.brightness > 0.98 {
            highlightedBubbleFillColor = middleBubbleFillColor.withMultiplied(hue: 1.0, saturation: 0.87, brightness: 1.0)
        } else {
            highlightedBubbleFillColor = middleBubbleFillColor.withMultiplied(hue: 1.0, saturation: 1.1, brightness: 1.121)
        }
    }
    
    chat = chat.withUpdated(
        defaultWallpaper: defaultWallpaper,
        animateMessageColors: animateBubbleColors,
        message: chat.message.withUpdated(
            incoming: chat.message.incoming.withUpdated(
                bubble: chat.message.outgoing.bubble.withUpdated(
                    withWallpaper: chat.message.incoming.bubble.withWallpaper.withUpdated(
                        reactionInactiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 0.07),
                        reactionInactiveForeground: UIColor(rgb: 0xf2f4f8),
                        reactionActiveBackground: accentColor,
                        reactionActiveForeground: monochrome ? UIColor(rgb: 0x090b10) : UIColor(rgb: 0xf2f4f8),
                        reactionInactiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1),
                        reactionActiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1)
                    ),
                    withoutWallpaper: chat.message.incoming.bubble.withoutWallpaper.withUpdated(
                        reactionInactiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 0.07),
                        reactionInactiveForeground: UIColor(rgb: 0xf2f4f8),
                        reactionActiveBackground: accentColor,
                        reactionActiveForeground: monochrome ? UIColor(rgb: 0x090b10) : UIColor(rgb: 0xf2f4f8),
                        reactionInactiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1),
                        reactionActiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1)
                    )
                ),
                linkTextColor: accentColor,
                linkHighlightColor: accentColor?.withAlphaComponent(0.5),
                accentTextColor: accentColor,
                accentControlColor: accentColor,
                mediaActiveControlColor: accentColor,
                mediaInactiveControlColor: accentColor?.withAlphaComponent(0.4),
                fileTitleColor: accentColor,
                polls: chat.message.incoming.polls.withUpdated(
                    radioProgress: accentColor,
                    highlight: UIColor(rgb: 0xf2f4f8, alpha: 0.5),
                    bar: accentColor,
                    barIconForeground: accentColor.flatMap { accentColor -> UIColor in
                        if accentColor.rgb == 0xf2f4f8 {
                            return .clear
                        } else {
                            return .white
                        }
                    }
                ),
                textSelectionColor: accentColor?.withAlphaComponent(0.2),
                textSelectionKnobColor: accentColor
            ),
            outgoing: chat.message.outgoing.withUpdated(
                bubble: chat.message.outgoing.bubble.withUpdated(
                    withWallpaper: chat.message.outgoing.bubble.withWallpaper.withUpdated(
                        fill: outgoingBubbleFillColors,
                        highlightedFill: highlightedBubbleFillColor,
                        stroke: .clear,
                        reactionInactiveBackground: outgoingReactionColor.withAlphaComponent(0.12),
                        reactionInactiveForeground: outgoingReactionColor,
                        reactionActiveBackground: outgoingReactionColor,
                        reactionActiveForeground: UIColor(rgb: 0x090b10, alpha: 0.0),
                        reactionInactiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1),
                        reactionActiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1)
                    ),
                    withoutWallpaper: chat.message.outgoing.bubble.withoutWallpaper.withUpdated(
                        fill: outgoingBubbleFillColors,
                        highlightedFill: highlightedBubbleFillColor,
                        stroke: .clear,
                        reactionInactiveBackground: outgoingReactionColor.withAlphaComponent(0.12),
                        reactionInactiveForeground: outgoingReactionColor,
                        reactionActiveBackground: outgoingReactionColor,
                        reactionActiveForeground: UIColor(rgb: 0x090b10, alpha: 0.0),
                        reactionInactiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1),
                        reactionActiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1)
                    )
                ),
                primaryTextColor: outgoingPrimaryTextColor,
                secondaryTextColor: outgoingSecondaryTextColor,
                linkTextColor: outgoingLinkTextColor,
                scamColor: outgoingScamColor,
                accentTextColor: outgoingPrimaryTextColor,
                accentControlColor: outgoingPrimaryTextColor,
                mediaActiveControlColor: outgoingPrimaryTextColor,
                mediaInactiveControlColor: outgoingSecondaryTextColor,
                mediaControlInnerBackgroundColor: outgoingBubbleFillColors?.first,
                pendingActivityColor: outgoingSecondaryTextColor,
                fileTitleColor: outgoingPrimaryTextColor,
                fileDescriptionColor: outgoingSecondaryTextColor,
                fileDurationColor: outgoingSecondaryTextColor,
                polls: chat.message.outgoing.polls.withUpdated(radioButton: outgoingSecondaryTextColor, radioProgress: outgoingPrimaryTextColor, highlight: outgoingPrimaryTextColor?.withAlphaComponent(0.12), separator: outgoingSecondaryTextColor, bar: outgoingPrimaryTextColor)
            ),
            freeform: chat.message.freeform.withUpdated(
                withWallpaper: chat.message.freeform.withWallpaper.withUpdated(
                    reactionInactiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 0.07),
                    reactionInactiveForeground: UIColor(rgb: 0xf2f4f8),
                    reactionActiveBackground: accentColor,
                    reactionActiveForeground: monochrome ? UIColor(rgb: 0x090b10) : UIColor(rgb: 0xf2f4f8),
                    reactionInactiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1),
                    reactionActiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1)
                ),
                withoutWallpaper: chat.message.freeform.withoutWallpaper.withUpdated(
                    reactionInactiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 0.07),
                    reactionInactiveForeground: UIColor(rgb: 0xf2f4f8),
                    reactionActiveBackground: accentColor,
                    reactionActiveForeground: monochrome ? UIColor(rgb: 0x090b10) : UIColor(rgb: 0xf2f4f8),
                    reactionInactiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1),
                    reactionActiveMediaPlaceholder: UIColor(rgb: 0xf2f4f8, alpha: 0.1)
                )
            ),
            infoLinkTextColor: accentColor,
            outgoingCheckColor: outgoingCheckColor,
            selectionControlColors: chat.message.selectionControlColors.withUpdated(fillColor: accentColor, foregroundColor: badgeTextColor)
        ),
        inputPanel: chat.inputPanel.withUpdated(
            panelControlAccentColor: accentColor,
            actionControlFillColor: accentColor,
            actionControlForegroundColor: secondaryBadgeTextColor,
            mediaRecordingControl: chat.inputPanel.mediaRecordingControl.withUpdated(
                buttonColor: accentColor,
                micLevelColor: accentColor?.withAlphaComponent(0.2),
                activeIconColor: secondaryBadgeTextColor
            )
        ),
        historyNavigation: chat.historyNavigation.withUpdated(
            badgeBackgroundColor: accentColor,
            badgeStrokeColor: accentColor,
            badgeTextColor: badgeTextColor
        )
    )
    
    return PresentationTheme(
        name: title.flatMap { .custom($0) } ?? theme.name,
        index: theme.index,
        referenceTheme: theme.referenceTheme,
        overallDarkAppearance: theme.overallDarkAppearance,
        intro: intro,
        passcode: theme.passcode,
        rootController: rootController,
        list: list,
        chatList: chatList,
        chat: chat,
        actionSheet: actionSheet,
        contextMenu: theme.contextMenu,
        inAppNotification: theme.inAppNotification,
        chart: theme.chart,
        preview: theme.preview
    )
}

public let defaultDarkWallpaperGradientColors: [UIColor] = [
    UIColor(rgb: 0x598bf6),
    UIColor(rgb: 0x7a5eef),
    UIColor(rgb: 0xd67cff),
    UIColor(rgb: 0xf38b58)
]

public func makeDefaultDarkPresentationTheme(extendingThemeReference: PresentationThemeReference? = nil, preview: Bool) -> PresentationTheme {
    let rootNavigationBar = PresentationThemeRootNavigationBar(
        buttonColor: UIColor(rgb: 0x4e6cec),
        disabledButtonColor: UIColor(rgb: 0x4e6cec, alpha: 0.25),
        primaryTextColor: UIColor(rgb: 0xf2f4f8),
        secondaryTextColor: UIColor(rgb: 0x878f9e),
        controlColor: UIColor(rgb: 0xf2f4f8),
        accentTextColor: UIColor(rgb: 0x4e6cec),
        blurredBackgroundColor: UIColor(rgb: 0x0e1118, alpha: 0.9),
        opaqueBackgroundColor: UIColor(rgb: 0x0e1118),
        separatorColor: UIColor(rgb: 0x1f252f),
        badgeBackgroundColor:  UIColor(rgb: 0xe4585b),
        badgeStrokeColor: UIColor(rgb: 0xe4585b),
        badgeTextColor:  UIColor(rgb: 0xf2f4f8),
        segmentedBackgroundColor: UIColor(rgb: 0x171b23),
        segmentedForegroundColor: UIColor(rgb: 0x0e1118),
        segmentedTextColor: UIColor(rgb: 0xf2f4f8),
        segmentedDividerColor: UIColor(rgb: 0x171b23),
        clearButtonBackgroundColor: UIColor(rgb: 0xf2f4f8, alpha: 0.1),
        clearButtonForegroundColor: UIColor(rgb: 0xf2f4f8)
    )

    let rootTabBar = PresentationThemeRootTabBar(
        backgroundColor: UIColor(rgb: 0x0e1118),
        separatorColor: UIColor(rgb: 0x1f252f),
        iconColor: UIColor(rgb: 0x878f9e),
        selectedIconColor: UIColor(rgb: 0x4e6cec),
        textColor: UIColor(rgb: 0x878f9e),
        selectedTextColor: UIColor(rgb: 0x4e6cec),
        badgeBackgroundColor:  UIColor(rgb: 0xe4585b),
        badgeStrokeColor: UIColor(rgb: 0xe4585b),
        badgeTextColor:  UIColor(rgb: 0xf2f4f8)
    )

    let navigationSearchBar = PresentationThemeNavigationSearchBar(
        backgroundColor: UIColor(rgb: 0x171b23),
        accentColor: UIColor(rgb: 0x4e6cec),
        inputFillColor: UIColor(rgb: 0x171b23),
        inputTextColor: UIColor(rgb: 0xf2f4f8),
        inputPlaceholderTextColor: UIColor(rgb: 0x878f9e),
        inputIconColor: UIColor(rgb: 0x878f9e),
        inputClearButtonColor: UIColor(rgb: 0x878f9e),
        separatorColor: UIColor(rgb: 0x1f252f)
    )

    let intro = PresentationThemeIntro(
        statusBarStyle: .white,
        primaryTextColor: UIColor(rgb: 0xf2f4f8),
        accentTextColor: UIColor(rgb: 0x4e6cec),
        disabledTextColor: UIColor(rgb: 0x5c6472),
        startButtonColor: UIColor(rgb: 0x4e6cec),
        dotColor: UIColor(rgb: 0x5c6472)
    )

    let passcode = PresentationThemePasscode(
        backgroundColors: PresentationThemeGradientColors(topColor: UIColor(rgb: 0x12151c), bottomColor: UIColor(rgb: 0x0e1118)),
        buttonColor: .clear
    )

    let rootController = PresentationThemeRootController(
        statusBarStyle: .white,
        tabBar: rootTabBar,
        navigationBar: rootNavigationBar,
        navigationSearchBar: navigationSearchBar,
        keyboardColor: .dark
    )

    let switchColors = PresentationThemeSwitch(
        frameColor: UIColor(rgb: 0x1f252f),
        handleColor: UIColor(rgb: 0x171b23),
        contentColor: UIColor(rgb: 0x55c98a),
        positiveColor: UIColor(rgb: 0x55c98a),
        negativeColor: UIColor(rgb: 0xe4585b)
    )

    let list = PresentationThemeList(
        blocksBackgroundColor: UIColor(rgb: 0x0e1118),
        modalBlocksBackgroundColor: UIColor(rgb: 0x12151c),
        plainBackgroundColor: UIColor(rgb: 0x12151c),
        modalPlainBackgroundColor: UIColor(rgb: 0x0e1118),
        itemPrimaryTextColor: UIColor(rgb: 0xf2f4f8),
        itemSecondaryTextColor: UIColor(rgb: 0x878f9e),
        itemDisabledTextColor: UIColor(rgb: 0x878f9e),
        itemAccentColor: UIColor(rgb: 0x4e6cec),
        itemHighlightedColor: UIColor(rgb: 0x55c98a),
        itemDestructiveColor: UIColor(rgb: 0xe4585b),
        itemPlaceholderTextColor: UIColor(rgb: 0x878f9e),
        itemBlocksBackgroundColor: UIColor(rgb: 0x12151c),
        itemModalBlocksBackgroundColor: UIColor(rgb: 0x12151c),
        itemHighlightedBackgroundColor: UIColor(rgb: 0x1b2029),
        itemBlocksSeparatorColor: UIColor(rgb: 0x1f252f),
        itemPlainSeparatorColor: UIColor(rgb: 0x1f252f),
        disclosureArrowColor: UIColor(rgb: 0x878f9e),
        sectionHeaderTextColor: UIColor(rgb: 0x878f9e),
        freeTextColor: UIColor(rgb: 0x878f9e),
        freeTextErrorColor: UIColor(rgb: 0xe4585b),
        freeTextSuccessColor: UIColor(rgb: 0x55c98a),
        freeMonoIconColor: UIColor(rgb: 0x878f9e),
        itemSwitchColors: switchColors,
        itemDisclosureActions: PresentationThemeItemDisclosureActions(
            neutral1: PresentationThemeFillForeground(fillColor: UIColor(rgb: 0x6480f8), foregroundColor: UIColor(rgb: 0xf2f4f8)),
            neutral2: PresentationThemeFillForeground(fillColor: UIColor(rgb: 0x6480f8), foregroundColor: UIColor(rgb: 0xf2f4f8)),
            destructive: PresentationThemeFillForeground(fillColor: UIColor(rgb: 0xe4585b), foregroundColor: UIColor(rgb: 0xf2f4f8)),
            constructive: PresentationThemeFillForeground(fillColor: UIColor(rgb: 0x55c98a), foregroundColor: UIColor(rgb: 0xf2f4f8)),
            accent: PresentationThemeFillForeground(fillColor: UIColor(rgb: 0x4e6cec), foregroundColor: UIColor(rgb: 0xf2f4f8)),
            warning: PresentationThemeFillForeground(fillColor: UIColor(rgb: 0x6480f8), foregroundColor: UIColor(rgb: 0xf2f4f8)),
            inactive: PresentationThemeFillForeground(fillColor: UIColor(rgb: 0x5c6472), foregroundColor: UIColor(rgb: 0xf2f4f8))
        ),
        itemCheckColors: PresentationThemeFillStrokeForeground(
            fillColor: UIColor(rgb: 0x4e6cec),
            strokeColor: UIColor(rgb: 0x4e6cec),
            foregroundColor:  UIColor(rgb: 0xf2f4f8)
        ),
        controlSecondaryColor: UIColor(rgb: 0x878f9e),
        freeInputField: PresentationInputFieldTheme(
            backgroundColor: UIColor(rgb: 0x0c0f14),
            strokeColor: UIColor(rgb: 0x1f252f),
            placeholderColor: UIColor(rgb: 0x878f9e),
            primaryColor: UIColor(rgb: 0xf2f4f8),
            controlColor: UIColor(rgb: 0x878f9e)
        ),
        freePlainInputField: PresentationInputFieldTheme(
            backgroundColor: UIColor(rgb: 0x0c0f14),
            strokeColor: UIColor(rgb: 0x1f252f),
            placeholderColor: UIColor(rgb: 0x878f9e),
            primaryColor: UIColor(rgb: 0xf2f4f8),
            controlColor: UIColor(rgb: 0x878f9e)
        ),
        mediaPlaceholderColor: UIColor(rgb: 0x878f9e),
        scrollIndicatorColor: UIColor(rgb: 0x5c6472, alpha: 0.3),
        pageIndicatorInactiveColor: UIColor(rgb: 0x5c6472),
        inputClearButtonColor: UIColor(rgb: 0x878f9e),
        itemBarChart: PresentationThemeItemBarChart(color1: UIColor(rgb: 0x4e6cec), color2: UIColor(rgb: 0x55c98a), color3: UIColor(rgb: 0xe4585b)),
        itemInputField: PresentationInputFieldTheme(backgroundColor: UIColor(rgb: 0x0c0f14), strokeColor: UIColor(rgb: 0x1f252f), placeholderColor: UIColor(rgb: 0x878f9e), primaryColor: UIColor(rgb: 0xf2f4f8), controlColor: UIColor(rgb: 0x878f9e)),
        paymentOption: PresentationThemeList.PaymentOption(
            inactiveFillColor: UIColor(rgb: 0x55c98a).withMultipliedAlpha(0.3),
            inactiveForegroundColor: UIColor(rgb: 0x55c98a),
            activeFillColor: UIColor(rgb: 0x55c98a),
            activeForegroundColor: UIColor(rgb: 0xf2f4f8)
        )
    )

    let chatList = PresentationThemeChatList(
        backgroundColor: UIColor(rgb: 0x12151c),
        itemSeparatorColor: UIColor(rgb: 0x1f252f),
        itemBackgroundColor: UIColor(rgb: 0x12151c),
        pinnedItemBackgroundColor: UIColor(rgb: 0x171b23),
        itemHighlightedBackgroundColor: UIColor(rgb: 0x171b23),
        pinnedItemHighlightedBackgroundColor: UIColor(rgb: 0x1b2029),
        itemSelectedBackgroundColor: UIColor(rgb: 0x1f252f),
        titleColor: UIColor(rgb: 0xf2f4f8),
        secretTitleColor: UIColor(rgb: 0x6480f8),
        dateTextColor: UIColor(rgb: 0x878f9e),
        authorNameColor: UIColor(rgb: 0x4e6cec),
        messageTextColor: UIColor(rgb: 0x878f9e),
        messageHighlightedTextColor: UIColor(rgb: 0xf2f4f8),
        messageDraftTextColor: UIColor(rgb: 0xe4585b),
        checkmarkColor: UIColor(rgb: 0x4e6cec),
        pendingIndicatorColor: UIColor(rgb: 0x878f9e),
        failedFillColor: UIColor(rgb: 0xe4585b),
        failedForegroundColor: UIColor(rgb: 0xf2f4f8),
        muteIconColor: UIColor(rgb: 0x878f9e),
        unreadBadgeActiveBackgroundColor: UIColor(rgb: 0x4e6cec),
        unreadBadgeActiveTextColor: UIColor(rgb: 0xf2f4f8),
        unreadBadgeInactiveBackgroundColor: UIColor(rgb: 0x5c6472),
        unreadBadgeInactiveTextColor: UIColor(rgb: 0xf2f4f8),
        reactionBadgeActiveBackgroundColor: UIColor(rgb: 0xe4585b),
        pinnedBadgeColor: UIColor(rgb: 0x5c6472),
        pinnedSearchBarColor: UIColor(rgb: 0x171b23),
        regularSearchBarColor: UIColor(rgb: 0x171b23),
        sectionHeaderFillColor: UIColor(rgb: 0x12151c),
        sectionHeaderTextColor: UIColor(rgb: 0x878f9e),
        verifiedIconFillColor: UIColor(rgb: 0x5c6472),
        verifiedIconForegroundColor:  UIColor(rgb: 0xf2f4f8),
        secretIconColor: UIColor(rgb: 0x6480f8),
        pinnedArchiveAvatarColor: PresentationThemeArchiveAvatarColors(backgroundColors: PresentationThemeGradientColors(topColor: UIColor(rgb: 0x171b23), bottomColor: UIColor(rgb: 0x171b23)), foregroundColor: UIColor(rgb: 0xf2f4f8)),
        unpinnedArchiveAvatarColor: PresentationThemeArchiveAvatarColors(backgroundColors: PresentationThemeGradientColors(topColor: UIColor(rgb: 0x171b23), bottomColor: UIColor(rgb: 0x171b23)), foregroundColor: UIColor(rgb: 0xf2f4f8)),
        onlineDotColor: UIColor(rgb: 0x4e6cec),
        storyUnseenColors: PresentationThemeGradientColors(topColor: UIColor(rgb: 0x34C76F), bottomColor: UIColor(rgb: 0x3DA1FD)),
        storyUnseenPrivateColors: PresentationThemeGradientColors(topColor: UIColor(rgb: 0x7CD636), bottomColor: UIColor(rgb: 0x26B470)),
        storySeenColors: PresentationThemeGradientColors(topColor: UIColor(rgb: 0x48484A), bottomColor: UIColor(rgb: 0x48484A))
    )

    let incomingBubbleAlpha: CGFloat = 1.0
    
    let message = PresentationThemeChatMessage(
        incoming: PresentationThemePartedColors(
            bubble: PresentationThemeBubbleColor(
                withWallpaper: PresentationThemeBubbleColorComponents(
                    fill: [UIColor(rgb: 0x12151c)],
                    highlightedFill: UIColor(rgb: 0x1f252f),
                    stroke: UIColor(rgb: 0x12151c),
                    shadow: nil,
                    reactionInactiveBackground: UIColor(rgb: 0x4e6cec, alpha: 0.12),
                    reactionInactiveForeground: UIColor(rgb: 0x4e6cec),
                    reactionActiveBackground: UIColor(rgb: 0x4e6cec, alpha: 1.0),
                    reactionActiveForeground: .clear,
                    reactionStarsInactiveBackground: UIColor(rgb: 0xD3720A, alpha: 0.2),
                    reactionStarsInactiveForeground: UIColor(rgb: 0xFFD738),
                    reactionStarsActiveBackground: UIColor(rgb: 0xD3720A, alpha: 1.0),
                    reactionStarsActiveForeground: .white,
                    reactionInactiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1),
                    reactionActiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1)
                ),
                withoutWallpaper: PresentationThemeBubbleColorComponents(
                    fill: [UIColor(rgb: 0x12151c)],
                    highlightedFill: UIColor(rgb: 0x1f252f),
                    stroke: UIColor(rgb: 0x12151c),
                    shadow: nil,
                    reactionInactiveBackground: UIColor(rgb: 0x4e6cec, alpha: 0.12),
                    reactionInactiveForeground: UIColor(rgb: 0x4e6cec),
                    reactionActiveBackground: UIColor(rgb: 0x4e6cec, alpha: 1.0),
                    reactionActiveForeground: .clear,
                    reactionStarsInactiveBackground: UIColor(rgb: 0xD3720A, alpha: 0.2),
                    reactionStarsInactiveForeground: UIColor(rgb: 0xFFD738),
                    reactionStarsActiveBackground: UIColor(rgb: 0xD3720A, alpha: 1.0),
                    reactionStarsActiveForeground: .white,
                    reactionInactiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1),
                    reactionActiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1)
                )
            ),
            primaryTextColor: UIColor(rgb: 0xf2f4f8),
            secondaryTextColor: UIColor(rgb: 0x878f9e), linkTextColor: UIColor(rgb: 0x4e6cec), linkHighlightColor: UIColor(rgb: 0x4e6cec, alpha: 0.25), scamColor: UIColor(rgb: 0xe4585b), textHighlightColor: UIColor(rgb: 0x6480f8), accentTextColor: UIColor(rgb: 0x4e6cec), accentControlColor: UIColor(rgb: 0x4e6cec), accentControlDisabledColor: UIColor(rgb: 0x5c6472), mediaActiveControlColor: UIColor(rgb: 0x4e6cec), mediaInactiveControlColor: UIColor(rgb: 0x5c6472), mediaControlInnerBackgroundColor: UIColor(rgb: 0x12151c), pendingActivityColor: UIColor(rgb: 0x878f9e, alpha: 0.6), fileTitleColor: UIColor(rgb: 0x4e6cec), fileDescriptionColor: UIColor(rgb: 0x878f9e), fileDurationColor: UIColor(rgb: 0x878f9e), mediaPlaceholderColor: UIColor(rgb: 0x171b23).mixedWith(UIColor(rgb: 0xf2f4f8), alpha: 0.05), polls: PresentationThemeChatBubblePolls(radioButton: UIColor(rgb: 0x878f9e), radioProgress: UIColor(rgb: 0x4e6cec), highlight: UIColor(rgb: 0x4e6cec, alpha: 0.12), separator: UIColor(rgb: 0x1f252f), bar: UIColor(rgb: 0x4e6cec), barIconForeground: .white, barPositive: UIColor(rgb: 0x55c98a), barNegative: UIColor(rgb: 0xe4585b)), actionButtonsFillColor: PresentationThemeVariableColor(color: UIColor(rgb: 0x171b23)), actionButtonsStrokeColor: PresentationThemeVariableColor(color: .clear), actionButtonsTextColor: PresentationThemeVariableColor(color: UIColor(rgb: 0x4e6cec)), textSelectionColor: UIColor(rgb: 0x4e6cec, alpha: 0.2), textSelectionKnobColor: UIColor(rgb: 0x4e6cec)
        ),
        outgoing: PresentationThemePartedColors(
            bubble: PresentationThemeBubbleColor(
                withWallpaper: PresentationThemeBubbleColorComponents(
                    fill: [UIColor(rgb: 0x3d56c4)],
                    highlightedFill: UIColor(rgb: 0x3046a8),
                    stroke: UIColor(rgb: 0x3d56c4),
                    shadow: nil,
                    reactionInactiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 0.1),
                    reactionInactiveForeground: UIColor(rgb: 0xf2f4f8),
                    reactionActiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 1.0),
                    reactionActiveForeground: .clear,
                    reactionStarsInactiveBackground: UIColor(rgb: 0xD3720A, alpha: 0.2),
                    reactionStarsInactiveForeground: UIColor(rgb: 0xFFD738),
                    reactionStarsActiveBackground: UIColor(rgb: 0xD3720A, alpha: 1.0),
                    reactionStarsActiveForeground: .white,
                    reactionInactiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1),
                    reactionActiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1)
                ),
                withoutWallpaper: PresentationThemeBubbleColorComponents(
                    fill: [UIColor(rgb: 0x3d56c4)],
                    highlightedFill: UIColor(rgb: 0x3046a8),
                    stroke: UIColor(rgb: 0x3d56c4),
                    shadow: nil,
                    reactionInactiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 0.1),
                    reactionInactiveForeground: UIColor(rgb: 0xf2f4f8),
                    reactionActiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 1.0),
                    reactionActiveForeground: .clear,
                    reactionStarsInactiveBackground: UIColor(rgb: 0xD3720A, alpha: 0.2),
                    reactionStarsInactiveForeground: UIColor(rgb: 0xFFD738),
                    reactionStarsActiveBackground: UIColor(rgb: 0xD3720A, alpha: 1.0),
                    reactionStarsActiveForeground: .white,
                    reactionInactiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1),
                    reactionActiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1)
                )
            ), primaryTextColor: UIColor(rgb: 0xf2f4f8), secondaryTextColor: UIColor(rgb: 0xd8dee9), linkTextColor: UIColor(rgb: 0xf2f4f8), linkHighlightColor: UIColor(rgb: 0x4e6cec, alpha: 0.3), scamColor: UIColor(rgb: 0xf2f4f8), textHighlightColor: UIColor(rgb: 0x6480f8), accentTextColor: UIColor(rgb: 0xf2f4f8), accentControlColor: UIColor(rgb: 0xf2f4f8), accentControlDisabledColor: UIColor(rgb: 0xd8dee9, alpha: 0.5), mediaActiveControlColor: UIColor(rgb: 0xf2f4f8), mediaInactiveControlColor: UIColor(rgb: 0xd8dee9), mediaControlInnerBackgroundColor: UIColor.clear, pendingActivityColor: UIColor(rgb: 0xd8dee9), fileTitleColor: UIColor(rgb: 0xf2f4f8), fileDescriptionColor: UIColor(rgb: 0xd8dee9), fileDurationColor: UIColor(rgb: 0xd8dee9), mediaPlaceholderColor: UIColor(rgb: 0x33489e), polls: PresentationThemeChatBubblePolls(radioButton: UIColor(rgb: 0xd8dee9), radioProgress: UIColor(rgb: 0xf2f4f8), highlight: UIColor(rgb: 0xf2f4f8, alpha: 0.12), separator: UIColor(rgb: 0xd8dee9), bar: UIColor(rgb: 0xf2f4f8), barIconForeground: .clear, barPositive: UIColor(rgb: 0xf2f4f8), barNegative: UIColor(rgb: 0xf2f4f8)), actionButtonsFillColor: PresentationThemeVariableColor(color: UIColor(rgb: 0x171b23)), actionButtonsStrokeColor: PresentationThemeVariableColor(color: .clear), actionButtonsTextColor: PresentationThemeVariableColor(color: UIColor(rgb: 0xf2f4f8)), textSelectionColor: UIColor(rgb: 0xf2f4f8, alpha: 0.2), textSelectionKnobColor: UIColor(rgb: 0xf2f4f8)
        ),
        freeform: PresentationThemeBubbleColor(
            withWallpaper: PresentationThemeBubbleColorComponents(
                fill: [UIColor(rgb: 0x12151c)],
                highlightedFill: UIColor(rgb: 0x171b23),
                stroke: UIColor(rgb: 0x12151c),
                shadow: nil,
                reactionInactiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 0.07),
                reactionInactiveForeground: UIColor(rgb: 0xf2f4f8),
                reactionActiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 1.0),
                reactionActiveForeground: .clear,
                reactionStarsInactiveBackground: UIColor(rgb: 0xD3720A, alpha: 0.2),
                reactionStarsInactiveForeground: UIColor(rgb: 0xFFD738),
                reactionStarsActiveBackground: UIColor(rgb: 0xD3720A, alpha: 1.0),
                reactionStarsActiveForeground: .white,
                reactionInactiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1),
                reactionActiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1)
            ),
            withoutWallpaper: PresentationThemeBubbleColorComponents(
                fill: [UIColor(rgb: 0x12151c)],
                highlightedFill: UIColor(rgb: 0x171b23),
                stroke: UIColor(rgb: 0x12151c),
                shadow: nil,
                reactionInactiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 0.07),
                reactionInactiveForeground: UIColor(rgb: 0xf2f4f8),
                reactionActiveBackground: UIColor(rgb: 0xf2f4f8, alpha: 1.0),
                reactionActiveForeground: .clear,
                reactionStarsInactiveBackground: UIColor(rgb: 0xD3720A, alpha: 0.2),
                reactionStarsInactiveForeground: UIColor(rgb: 0xFFD738),
                reactionStarsActiveBackground: UIColor(rgb: 0xD3720A, alpha: 1.0),
                reactionStarsActiveForeground: .white,
                reactionInactiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1),
                reactionActiveMediaPlaceholder: UIColor(rgb: 0x090b10, alpha: 0.1)
            )
        ),
        infoPrimaryTextColor: UIColor(rgb: 0xf2f4f8),
        infoLinkTextColor: UIColor(rgb: 0x6480f8),
        outgoingCheckColor: UIColor(rgb: 0xf2f4f8),
        mediaDateAndStatusFillColor: UIColor(white: 0.0, alpha: 0.3),
        mediaDateAndStatusTextColor: UIColor(rgb: 0xf2f4f8),
        shareButtonFillColor: PresentationThemeVariableColor(withWallpaper: UIColor(rgb: 0x090b10, alpha: 0.5), withoutWallpaper: UIColor(rgb: 0x090b10, alpha: 0.5)),
        shareButtonStrokeColor: PresentationThemeVariableColor(withWallpaper: UIColor(rgb: 0xb2b2b2, alpha: 0.18), withoutWallpaper: UIColor(rgb: 0xb2b2b2, alpha: 0.18)),
        shareButtonForegroundColor: PresentationThemeVariableColor(withWallpaper: UIColor(rgb: 0xf2f4f8), withoutWallpaper: UIColor(rgb: 0xf2f4f8)),
        mediaOverlayControlColors: PresentationThemeFillForeground(fillColor: UIColor(rgb: 0x090b10, alpha: 0.6), foregroundColor: UIColor(rgb: 0xf2f4f8)),
        selectionControlColors: PresentationThemeFillStrokeForeground(fillColor: UIColor(rgb: 0xf2f4f8), strokeColor: UIColor(rgb: 0xf2f4f8), foregroundColor:  UIColor(rgb: 0x090b10)),
        deliveryFailedColors: PresentationThemeFillForeground(fillColor: UIColor(rgb: 0xe4585b), foregroundColor: UIColor(rgb: 0xf2f4f8)),
        mediaHighlightOverlayColor: UIColor(white: 1.0, alpha: 0.6),
        stickerPlaceholderColor: PresentationThemeVariableColor(withWallpaper: UIColor(rgb: 0xf2f4f8, alpha: 0.1), withoutWallpaper: UIColor(rgb: 0xf2f4f8, alpha: 0.1)),
        stickerPlaceholderShimmerColor: PresentationThemeVariableColor(withWallpaper: UIColor(rgb: 0xf2f4f8, alpha: 0.1), withoutWallpaper: UIColor(rgb: 0xf2f4f8, alpha: 0.1))
    )
    
    let serviceMessage = PresentationThemeServiceMessage(
        components: PresentationThemeServiceMessageColor(withDefaultWallpaper: PresentationThemeServiceMessageColorComponents(fill: UIColor(rgb: 0x12151c), primaryText: UIColor(rgb: 0xf2f4f8), linkHighlight: UIColor(rgb: 0x1e284a), scam: UIColor(rgb: 0xf2f4f8), dateFillStatic: UIColor(rgb: 0x171b23), dateFillFloating: UIColor(rgb: 0x878f9e, alpha: 0.27)), withCustomWallpaper: PresentationThemeServiceMessageColorComponents(fill: UIColor(rgb: 0x12151c), primaryText: UIColor(rgb: 0xf2f4f8), linkHighlight: UIColor(rgb: 0x1e284a), scam: UIColor(rgb: 0xf2f4f8), dateFillStatic: UIColor(rgb: 0x171b23), dateFillFloating: UIColor(rgb: 0x878f9e, alpha: 0.27))),
        unreadBarFillColor: UIColor(rgb: 0x12151c),
        unreadBarStrokeColor: UIColor(rgb: 0x878f9e, alpha: 0.08),
        unreadBarTextColor: UIColor(rgb: 0x878f9e),
        dateTextColor: PresentationThemeVariableColor(color: UIColor(rgb: 0xf2f4f8))
    )

    let inputPanelMediaRecordingControl = PresentationThemeChatInputPanelMediaRecordingControl(
        buttonColor: UIColor(rgb: 0x4e6cec),
        micLevelColor: UIColor(rgb: 0x4e6cec, alpha: 0.2),
        activeIconColor:  UIColor(rgb: 0xf2f4f8)
    )

    let inputPanel = PresentationThemeChatInputPanel(
        panelBackgroundColor: rootNavigationBar.blurredBackgroundColor,
        panelBackgroundColorNoWallpaper: UIColor(rgb: 0x090b10),
        panelSeparatorColor: UIColor(rgb: 0x1f252f),
        panelControlAccentColor: UIColor(rgb: 0x4e6cec),
        panelControlColor: UIColor(rgb: 0x878f9e),
        panelControlDisabledColor: UIColor(rgb: 0x5c6472),
        panelControlDestructiveColor: UIColor(rgb: 0xe4585b),
        inputBackgroundColor: UIColor(rgb: 0x0c0f14),
        inputStrokeColor: UIColor(rgb: 0x1f252f),
        inputPlaceholderColor: UIColor(rgb: 0x878f9e),
        inputTextColor: UIColor(rgb: 0xf2f4f8),
        inputControlColor: UIColor(rgb: 0x878f9e),
        actionControlFillColor: UIColor(rgb: 0x4e6cec),
        actionControlForegroundColor:  UIColor(rgb: 0xf2f4f8),
        primaryTextColor: UIColor(rgb: 0xf2f4f8),
        secondaryTextColor: UIColor(rgb: 0x878f9e),
        mediaRecordingDotColor: UIColor(rgb: 0xe4585b),
        mediaRecordingControl: inputPanelMediaRecordingControl
    )
    
    let inputMediaBackgroundColor = UIColor(rgb: 0x0e1118)

    let inputMediaPanel = PresentationThemeInputMediaPanel(
        panelSeparatorColor: UIColor(rgb: 0x1f252f),
        panelIconColor: UIColor(rgb: 0x878f9e),
        panelHighlightedIconBackgroundColor: UIColor(rgb: 0x878f9e, alpha: 0.08),
        panelHighlightedIconColor: UIColor(rgb: 0x4d5561),
        panelContentVibrantOverlayColor: UIColor(rgb: 0x5c6472, alpha: 0.65),
        panelContentControlVibrantOverlayColor: UIColor(rgb: 0x808080).mixedWith(UIColor(rgb: 0x090b10), alpha: 0.35),
        panelContentControlVibrantSelectionColor: UIColor(rgb: 0x171b23),
        panelContentControlOpaqueOverlayColor: UIColor(rgb: 0x171b23),
        panelContentControlOpaqueSelectionColor: UIColor(rgb: 0x171b23),
        panelContentVibrantSearchOverlayColor: UIColor(rgb: 0x808080),
        panelContentVibrantSearchOverlaySelectedColor: UIColor(rgb: 0x808080),
        panelContentVibrantSearchOverlayHighlightColor: UIColor(rgb: 0x808080).withMultipliedAlpha(0.25),
        panelContentOpaqueSearchOverlayColor: UIColor(rgb: 0x808080),
        panelContentOpaqueSearchOverlaySelectedColor: UIColor(rgb: 0x808080),
        panelContentOpaqueSearchOverlayHighlightColor: UIColor(rgb: 0x808080).withMultipliedAlpha(0.25),
        stickersBackgroundColor: UIColor(rgb: 0x12151c),
        stickersSectionTextColor: UIColor(rgb: 0x878f9e),
        stickersSearchBackgroundColor: UIColor(rgb: 0x0c0f14),
        stickersSearchPlaceholderColor: UIColor(rgb: 0x878f9e),
        stickersSearchPrimaryColor: UIColor(rgb: 0xf2f4f8),
        stickersSearchControlColor: UIColor(rgb: 0x878f9e),
        gifsBackgroundColor: UIColor(rgb: 0x0c0f14),
        backgroundColor: inputMediaBackgroundColor
    )

    let inputButtonPanel = PresentationThemeInputButtonPanel(
        panelSeparatorColor: UIColor(rgb: 0x1f252f),
        panelBackgroundColor: UIColor(rgb: 0x0e1118),
        buttonFillColor: UIColor(rgb: 0x12151c),
        buttonHighlightColor: UIColor(rgb: 0x171b23),
        buttonStrokeColor: UIColor(rgb: 0x12151c),
        buttonHighlightedFillColor: UIColor(rgb: 0x171b23),
        buttonHighlightedStrokeColor: UIColor(rgb: 0x171b23),
        buttonTextColor: UIColor(rgb: 0x4e6cec)
    )

    let historyNavigation = PresentationThemeChatHistoryNavigation(
        fillColor: UIColor(rgb: 0x12151c),
        strokeColor: UIColor(rgb: 0x1f252f),
        foregroundColor: UIColor(rgb: 0x878f9e),
        badgeBackgroundColor: UIColor(rgb: 0x4e6cec),
        badgeStrokeColor: UIColor(rgb: 0x4e6cec),
        badgeTextColor:  UIColor(rgb: 0xf2f4f8)
    )

    let defaultPatternWallpaper: TelegramWallpaper = .color(UIColor(rgb: 0x090b10))
    
    let chat = PresentationThemeChat(
        defaultWallpaper: defaultPatternWallpaper,
        animateMessageColors: false,
        message: message,
        serviceMessage: serviceMessage,
        inputPanel: inputPanel,
        inputMediaPanel: inputMediaPanel,
        inputButtonPanel: inputButtonPanel,
        historyNavigation: historyNavigation
    )

    let actionSheet = PresentationThemeActionSheet(
        dimColor: UIColor(rgb: 0x090b10, alpha: 0.6),
        backgroundType: .dark,
        opaqueItemBackgroundColor: UIColor(rgb: 0x12151c),
        itemBackgroundColor: UIColor(rgb: 0x12151c),
        opaqueItemHighlightedBackgroundColor: UIColor(rgb: 0x171b23),
        itemHighlightedBackgroundColor: UIColor(rgb: 0x171b23),
        opaqueItemSeparatorColor: UIColor(rgb: 0x1f252f),
        standardActionTextColor: UIColor(rgb: 0x4e6cec),
        destructiveActionTextColor: UIColor(rgb: 0xe4585b),
        disabledActionTextColor: UIColor(rgb: 0x5c6472),
        primaryTextColor: UIColor(rgb: 0xf2f4f8),
        secondaryTextColor: UIColor(rgb: 0x878f9e),
        controlAccentColor: UIColor(rgb: 0x4e6cec),
        inputBackgroundColor: UIColor(rgb: 0x0c0f14),
        inputHollowBackgroundColor: UIColor(rgb: 0x0c0f14),
        inputBorderColor: UIColor(rgb: 0x1f252f),
        inputPlaceholderColor: UIColor(rgb: 0x878f9e),
        inputTextColor: UIColor(rgb: 0xf2f4f8),
        inputClearButtonColor: UIColor(rgb: 0x878f9e),
        checkContentColor:  UIColor(rgb: 0xf2f4f8)
    )
    
    let contextMenu = PresentationThemeContextMenu(
        dimColor: UIColor(rgb: 0x090b10, alpha: 0.6),
        backgroundColor: UIColor(rgb: 0x12151c),
        itemSeparatorColor: UIColor(rgb: 0x1f252f),
        sectionSeparatorColor: UIColor(rgb: 0x1f252f),
        itemBackgroundColor: UIColor(rgb: 0x090b10, alpha: 0.0),
        itemHighlightedBackgroundColor: UIColor(rgb: 0x878f9e, alpha: 0.08),
        primaryColor: UIColor(rgb: 0xf2f4f8, alpha: 1.0),
        secondaryColor: UIColor(rgb: 0x878f9e),
        destructiveColor: UIColor(rgb: 0xe4585b),
        badgeFillColor: UIColor(rgb: 0x4e6cec),
        badgeForegroundColor: UIColor(rgb: 0xf2f4f8),
        badgeInactiveFillColor: UIColor(rgb: 0x5c6472),
        badgeInactiveForegroundColor: UIColor(rgb: 0xf2f4f8),
        extractedContentTintColor: UIColor(rgb: 0xf2f4f8, alpha: 1.0)
    )

    let inAppNotification = PresentationThemeInAppNotification(
        fillColor: UIColor(rgb: 0x0e1118),
        primaryTextColor: UIColor(rgb: 0xf2f4f8),
        expandedNotification: PresentationThemeExpandedNotification(
            backgroundType: .dark,
            navigationBar: PresentationThemeExpandedNotificationNavigationBar(
                backgroundColor: UIColor(rgb: 0x12151c),
                primaryTextColor: UIColor(rgb: 0xf2f4f8),
                controlColor: UIColor(rgb: 0x878f9e),
                separatorColor: UIColor(rgb: 0x1f252f),
            )
        )
    )
    let chart = PresentationThemeChart(
        labelsColor: UIColor(rgb: 0x878f9e, alpha: 0.5),
        helperLinesColor: UIColor(rgb: 0x4e6cec, alpha: 0.2),
        strongLinesColor: UIColor(rgb: 0x4e6cec, alpha: 0.2),
        barStrongLinesColor: UIColor(rgb: 0x1f252f, alpha: 0.2),
        detailsTextColor: UIColor(rgb: 0x878f9e),
        detailsArrowColor: UIColor(rgb: 0xf2f4f8),
        detailsViewColor: UIColor(rgb: 0xf2f4f8),
        rangeViewFrameColor: UIColor(rgb: 0x1f252f),
        rangeViewMarkerColor: UIColor(rgb: 0xf2f4f8)
    )

    return PresentationTheme(
        name: extendingThemeReference?.name ?? .builtin(.night),
        index: extendingThemeReference?.index ?? PresentationThemeReference.builtin(.night).index,
        referenceTheme: .night,
        overallDarkAppearance: true,
        intro: intro,
        passcode: passcode,
        rootController: rootController,
        list: list,
        chatList: chatList,
        chat: chat,
        actionSheet: actionSheet,
        contextMenu: contextMenu,
        inAppNotification: inAppNotification,
        chart: chart,
        preview: preview
    )
}
