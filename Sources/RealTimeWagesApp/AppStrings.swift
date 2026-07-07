import Foundation
import RealTimeWagesCore

struct AppStrings {
    var language: AppLanguage

    var appName: String { "Real-Time Wages" }
    var settingsWindowTitle: String { text("Real-Time Wages Settings", "实时工资设置") }
    var saveSettings: String { text("Save settings", "保存设置") }
    var settings: String { text("Settings", "设置") }
    var quit: String { text("Quit", "退出") }
    var evaluateGoals: String { text("Evaluate goals", "检查目标") }
    var todayEarned: String { text("Today earned", "今日已赚") }
    var ready: String { text("Ready", "就绪") }
    var noGoal: String { text("No goal", "无目标") }
    var off: String { text("Off", "关闭") }
    var now: String { text("Now", "现在") }
    var list: String { text("List", "清单") }
    var reminderDisabled: String { text("Reminder disabled", "提醒已关闭") }
    var noGoalConfigured: String { text("No goal configured", "未配置目标") }
    var workTimeMode: String { text("Work time mode", "工时模式") }
    var naturalTimeMode: String { text("Natural time mode", "自然时间模式") }

    var income: String { text("Income", "收入") }
    var display: String { text("Display", "显示") }
    var schedule: String { text("Schedule", "日程") }
    var goal: String { text("Goal", "目标") }
    var reminder: String { text("Reminder", "提醒") }
    var system: String { text("System", "系统") }
    var partTime: String { text("Part-time", "兼职") }
    var period: String { text("Period", "周期") }

    var incomeCaption: String { text("Amount, period, and calculation mode", "金额、周期与计算模式") }
    var displayCaption: String { text("Language, menu bar, precision, and currency", "语言、菜单栏、精度与货币") }
    var scheduleCaption: String { text("Work days, hours, and lunch break", "工作日、工时与午休") }
    var goalCaption: String { text("Threshold, saving action, repetition, and effect", "门槛、存钱动作、重复与特效") }
    var reminderCaption: String { text("Reminder content and timing", "提醒内容与时间") }
    var systemCaption: String { text("Launch, quiet mode, history, and actions", "启动、静默、历史与操作") }
    var partTimeCaption: String { text("Hourly rate, currency, and running tint", "时薪、币种与计时颜色") }

    var languageTitle: String { text("Language", "语言") }
    var english: String { text("English", "英文") }
    var chinese: String { text("Chinese", "中文") }
    var amount: String { text("Amount", "金额") }
    var month: String { text("Month", "月") }
    var year: String { text("Year", "年") }
    var natural: String { text("Natural", "自然") }
    var work: String { text("Work", "工时") }
    var accrual: String { text("Accrual", "计薪") }
    var fixed: String { text("Fixed", "固定") }
    var workday: String { text("Workday", "工作日") }
    var label: String { text("Label", "标签") }
    var compact: String { text("Compact", "紧凑") }
    var decimals: String { text("Decimals", "小数位") }
    var refresh: String { text("Refresh", "刷新") }
    var salary: String { text("Salary", "薪资") }
    var displayCurrency: String { text("Calculate in", "计算法币") }
    var salaryCurrency: String { text("Paid in", "发薪币种") }
    var goalCurrency: String { text("Goal currency", "目标币种") }
    var conversionRoute: String { text("Conversion", "换算路径") }
    var chooseCurrency: String { text("Choose currency", "选择法币") }
    var refreshExchangeRate: String { text("Refresh exchange rate", "刷新汇率") }
    var currentResult: String { text("Current result", "当前结果") }
    var ratePreview: String { text("Rate preview", "速率预览") }
    var everySecond: String { text("Every second", "每秒") }
    var calculationRule: String { text("Calculation rule", "计算规则") }
    var naturalIncomeRule: String { text("Spread by calendar days and accrue through the full day", "按自然日摊分，全天持续累积") }
    var workIncomeRule: String { text("Spread by scheduled workdays and accrue only during work hours", "按工作日与日程摊分，只在工时内累积") }
    var start: String { text("Start", "开始") }
    var end: String { text("End", "结束") }
    var lunch: String { text("Lunch", "午休") }
    var enabled: String { text("Enabled", "启用") }
    var name: String { text("Name", "名称") }
    var save: String { text("Save", "存钱") }
    var reward: String { text("Reward", "奖励") }
    var win: String { text("Win", "达成") }
    var trigger: String { text("Trigger", "触发") }
    var destination: String { text("Destination", "去向") }
    var day: String { text("Day", "日") }
    var week: String { text("Week", "周") }
    var total: String { text("Total", "累计") }
    var repeatAction: String { text("Repeat", "重复") }
    var backfill: String { text("Backfill", "补算") }
    var merged: String { text("Merged", "合并") }
    var complete: String { text("Complete", "完整") }
    var recent: String { text("Recent", "最近") }
    var effect: String { text("Effect", "特效") }
    var preview: String { text("Preview", "预览") }
    var previewEffect: String { text("Preview effect", "预览特效") }
    var effectPreviewTitle: String { text("Effect preview", "特效预览") }
    var calm: String { text("Calm", "克制") }
    var party: String { text("Party", "庆祝") }
    var act: String { text("Act", "行动") }
    var quiet: String { text("Quiet", "安静") }
    var time: String { text("Time", "时间") }
    var titleTemplate: String { text("Title template", "标题模板") }
    var noteTemplate: String { text("Note template", "备注模板") }
    var login: String { text("Login", "登录启动") }
    var applyLoginLaunch: String { text("Apply login launch", "应用登录启动") }
    var hourlyPartTimeRate: String { text("Hourly rate", "兼职时薪") }
    var rateCurrency: String { text("Rate currency", "时薪币种") }
    var runningTint: String { text("Running tint", "计时颜色") }
    var currentSession: String { text("Current", "本次") }
    var today: String { text("Today", "今日") }
    var thisWeek: String { text("This week", "本周") }
    var thisMonth: String { text("This month", "本月") }
    var thisYear: String { text("This year", "今年") }
    var estimatedPartTimeEarnings: String { text("Estimated earnings", "预计兼职收入") }
    var startPartTime: String { text("Start", "开始计时") }
    var stopPartTime: String { text("Stop", "停止计时") }
    var undo: String { text("Undo", "撤销") }
    var clearAll: String { text("Clear all", "清空全部") }
    var clearPartTimeTitle: String { text("Clear all part-time records?", "清空全部兼职工时记录？") }
    var clearPartTimeMessage: String { text("This cannot be undone.", "这个操作不可撤销。") }
    var cancel: String { text("Cancel", "取消") }
    var noPartTimeRecords: String { text("No records this week", "本周暂无记录") }
    var automaticStop: String { text("Auto stopped", "自动结束") }
    var inProgress: String { text("In progress", "进行中") }

    var settingsSaved: String { text("Settings saved", "设置已保存") }
    var sameCurrency: String { text("Same currency; no exchange rate needed", "同币种，无需汇率") }
    var exchangeRateRefreshed: String { text("Exchange rate refreshed", "汇率已刷新") }
    var loginLaunchEnabled: String { text("Login launch enabled", "登录启动已开启") }
    var loginLaunchDisabled: String { text("Login launch disabled", "登录启动已关闭") }
    var reminderCreated: String { text("Reminder created", "提醒已创建") }
    var reminderFailed: String { text("Reminder failed", "提醒创建失败") }

    func loadSettingsFailed(_ reason: String) -> String {
        text("Failed to load settings: \(reason)", "加载设置失败：\(reason)")
    }

    func hour(_ value: Int) -> String {
        text("Hour \(value)", "\(value) 时")
    }

    func minute(_ value: Int) -> String {
        text("Min \(value)", "\(value) 分")
    }

    func hourlyRate(_ amount: String) -> String {
        text("\(amount)/h", "\(amount)/时")
    }

    func secondRate(_ amount: String) -> String {
        text("\(amount)/s", "\(amount)/秒")
    }

    func yesterdayAmount(_ amount: String) -> String {
        text("Yesterday \(amount)", "昨日 \(amount)")
    }

    func totalAmount(_ amount: String) -> String {
        text("Total \(amount)", "累计 \(amount)")
    }

    func moneyQuote(_ index: Int) -> (quote: String, author: String) {
        let quotes: [(englishQuote: String, chineseQuote: String, englishAuthor: String, chineseAuthor: String)] = [
            ("Price is what you pay. Value is what you get.", "价格是你付出的，价值是你得到的。", "Graham/Buffett", "格雷厄姆/巴菲特"),
            ("Stay hungry. Stay foolish.", "保持饥饿，保持愚蠢。", "Steve Jobs", "乔布斯"),
            ("Obsess over customers, not competitors.", "痴迷客户，而非竞争对手。", "Jeff Bezos", "贝索斯"),
            ("Today is hard, tomorrow will be worse.", "今天很残酷，明天更残酷。", "Jack Ma", "马云"),
            ("Risk comes from not knowing what you are doing.", "风险来自不知道自己在做什么。", "Buffett", "巴菲特"),
            ("Innovation distinguishes leaders from followers.", "创新区分领导者和追随者。", "Steve Jobs", "乔布斯"),
            ("Your brand is what people say when you are not there.", "品牌是你不在场时别人说的话。", "Jeff Bezos", "贝索斯"),
            ("Customers first, employees second, shareholders third.", "客户第一，员工第二，股东第三。", "Jack Ma", "马云")
        ]
        let safeIndex = abs(index) % quotes.count
        let quote = quotes[safeIndex]
        return (
            text(quote.englishQuote, quote.chineseQuote),
            text(quote.englishAuthor, quote.chineseAuthor)
        )
    }

    func refreshInterval(_ value: Int) -> String {
        text("Refresh \(value)s", "刷新 \(value) 秒")
    }

    func conversionRoute(from source: String, to target: String) -> String {
        text("Convert \(source) to \(target)", "\(source) 换算为 \(target)")
    }

    func startHour(_ value: Int) -> String {
        text("Start \(value):00", "\(value):00 开始")
    }

    func endHour(_ value: Int) -> String {
        text("End \(value):00", "\(value):00 结束")
    }

    func sectionTitle(_ section: SettingsSection) -> String {
        switch section {
        case .income: income
        case .display: display
        case .partTime: partTime
        case .schedule: schedule
        case .goal: goal
        case .reminder: reminder
        case .system: system
        }
    }

    func sectionCaption(_ section: SettingsSection) -> String {
        switch section {
        case .income: incomeCaption
        case .display: displayCaption
        case .partTime: partTimeCaption
        case .schedule: scheduleCaption
        case .goal: goalCaption
        case .reminder: reminderCaption
        case .system: systemCaption
        }
    }

    func dashboardTitle(_ tab: DashboardTab) -> String {
        switch tab {
        case .earnings: todayEarned
        case .partTime: partTime
        case .goal: goal
        case .reminder: reminder
        case .schedule: period
        case .system: system
        }
    }

    func incomePeriod(_ period: IncomePeriod) -> String {
        switch period {
        case .monthly: month
        case .yearly: year
        }
    }

    func earningsDisplayPeriod(_ period: EarningsDisplayPeriod) -> String {
        switch period {
        case .day: day
        case .week: week
        case .month: month
        case .year: year
        }
    }

    func earningsPeriodTitle(_ period: EarningsDisplayPeriod) -> String {
        switch period {
        case .day: text("Earned", "进账")
        case .week: thisWeek
        case .month: thisMonth
        case .year: thisYear
        }
    }

    func displayMode(_ mode: DisplayMode) -> String {
        switch mode {
        case .naturalTime: natural
        case .workTime: work
        }
    }

    func accrualMode(_ mode: AccrualMode) -> String {
        switch mode {
        case .naturalCalendar: natural
        case .fixedAverage: fixed
        case .workday: workday
        }
    }

    func goalKind(_ kind: GoalKind) -> String {
        switch kind {
        case .saving: save
        case .reward: reward
        case .achievement: win
        }
    }

    func goalPeriod(_ period: GoalPeriod) -> String {
        switch period {
        case .daily: day
        case .weekly: week
        case .monthly: month
        case .cumulative: total
        }
    }

    func backfillPolicy(_ policy: BackfillPolicy) -> String {
        switch policy {
        case .merged: merged
        case .complete: complete
        case .recentOnly: recent
        }
    }

    func effectStyle(_ style: EffectStyle) -> String {
        switch style {
        case .restrained: calm
        case .celebration: party
        case .ritual: act
        case .minimal: quiet
        }
    }

    func runningTint(_ tint: RunningTint) -> String {
        switch tint {
        case .green: text("Green", "绿色")
        case .blue: text("Blue", "蓝色")
        case .orange: text("Orange", "橙色")
        case .pink: text("Pink", "粉色")
        case .purple: text("Purple", "紫色")
        }
    }

    func partTimeSessionBadge(_ reason: PartTimeSessionEndReason) -> String? {
        switch reason {
        case .manual:
            return nil
        case .automatic:
            return automaticStop
        case .inProgress:
            return inProgress
        }
    }

    func reminderTiming(_ timing: ReminderTiming) -> String {
        switch timing {
        case .immediate: now
        case .todayEvening: "20:00"
        case .fixedTime: fixed
        case .none: list
        }
    }

    func weekday(_ value: Int) -> String {
        if language == .english {
            switch value {
            case 1: "S"
            case 2: "M"
            case 3: "T"
            case 4: "W"
            case 5: "T"
            case 6: "F"
            case 7: "S"
            default: ""
            }
        } else {
            switch value {
            case 1: "日"
            case 2: "一"
            case 3: "二"
            case 4: "三"
            case 5: "四"
            case 6: "五"
            case 7: "六"
            default: ""
            }
        }
    }

    func effectText(style: EffectStyle, title: String) -> String {
        switch style {
        case .restrained:
            return language == .english ? "\(title) reached" : "\(title) 已达成"
        case .celebration:
            return language == .english ? "Goal reached: \(title)" : "目标达成：\(title)"
        case .ritual:
            return language == .english ? "Time to act: \(title)" : "行动时间：\(title)"
        case .minimal:
            return title
        }
    }

    private func text(_ english: String, _ chinese: String) -> String {
        language == .english ? english : chinese
    }
}
