import SwiftUI
import SpriteKit

@main
struct DNF60NativeApp: App {
    var body: some Scene {
        WindowGroup {
            MainGameView()
                .ignoresSafeArea()
                .statusBarHidden(true)
        }
    }
}

enum ActiveSheet: Identifiable {
    case map, bag, quest, shop, gm
    var id: Int { hashValue }
}

struct MainGameView: View {
    @StateObject private var store = GameStore.shared
    @State private var activeSheet: ActiveSheet? = nil
    @State private var scene: CartoonBattleScene = {
        let s = CartoonBattleScene(size: CGSize(width: 844, height: 390))
        s.scaleMode = .resizeFill
        return s
    }()
    
    var body: some View {
        ZStack {
            SpriteView(scene: scene)
                .ignoresSafeArea()
            
            // 浮动提示条
            if let toast = store.toastMessage {
                VStack {
                    Text(toast)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.yellow)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.85))
                        .cornerRadius(20)
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.yellow, lineWidth: 1))
                        .padding(.top, 52)
                    Spacer()
                }
                .zIndex(50)
            }
            
            VStack {
                // 顶部 HUD
                HStack(alignment: .top, spacing: 10) {
                    // 角色血蓝疲劳卡片
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("鬼剑士 · 狱血魔神")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.yellow)
                            Text("Lv.\(store.save.level)")
                                .font(.system(size: 12, weight: .heavy))
                                .foregroundColor(.green)
                        }
                        ProgressBarView(value: Double(store.save.hp), max: Double(store.save.maxHp), color: .red)
                        ProgressBarView(value: Double(store.save.mp), max: Double(store.save.maxMp), color: .blue)
                        Text("疲劳: \(store.save.fatigue)/156  |  攻击: \(store.totalAttack)")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .padding(8)
                    .background(Color.black.opacity(0.75))
                    .cornerRadius(10)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.orange.opacity(0.6), lineWidth: 1))
                    
                    // 金币点券与决斗场状态
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 10) {
                            Text("金币: \(store.save.gold)").foregroundColor(.yellow).bold()
                            Text("点券: \(store.save.cera)").foregroundColor(.pink).bold()
                        }
                        .font(.system(size: 11))
                        Text("决斗场: 单机已关闭 (任务自动完成)")
                            .font(.system(size: 10))
                            .foregroundColor(.gray)
                    }
                    .padding(8)
                    .background(Color.black.opacity(0.75))
                    .cornerRadius(10)
                    
                    Spacer()
                    
                    // 功能菜单按钮组
                    HStack(spacing: 6) {
                        HudButton(title: "★祥瑞溪谷", bg: .purple) {
                            scene.loadMap(.valley)
                        }
                        HudButton(title: "传送门", bg: .blue) { activeSheet = .map }
                        HudButton(title: "背包/凯丽", bg: .orange) { activeSheet = .bag }
                        HudButton(title: "任务", bg: .teal) { activeSheet = .quest }
                        HudButton(title: "商城", bg: .pink) { activeSheet = .shop }
                        HudButton(title: "GM控制台", bg: .red) { activeSheet = .gm }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                
                Spacer()
                
                // 底部虚拟摇杆与技能按钮
                HStack(alignment: .bottom) {
                    CartoonJoystick { vec in
                        scene.moveVector = vec
                    }
                    .padding(.leading, 24)
                    .padding(.bottom, 16)
                    
                    Spacer()
                    
                    // 右侧技能区
                    HStack(alignment: .bottom, spacing: 10) {
                        VStack(spacing: 8) {
                            HStack(spacing: 8) {
                                SkillCircleButton(name: "上挑", sub: "浮空", color: .cyan) {
                                    scene.performAttack(skillName: "上挑斩", rangeX: 145, rangeY: 65, multiplier: 1.8, color: .cyan)
                                }
                                SkillCircleButton(name: "波动剑", sub: "远程", color: .blue) {
                                    scene.performAttack(skillName: "裂波斩", rangeX: 320, rangeY: 75, multiplier: 2.3, color: .systemTeal)
                                }
                                SkillCircleButton(name: "双刀", sub: "狂暴", color: .red) {
                                    scene.performAttack(skillName: "血气双刀", rangeX: 185, rangeY: 85, multiplier: 3.1, color: .systemRed)
                                }
                                SkillCircleButton(name: "雷米", sub: "x\(store.save.potions)", color: .green) {
                                    if store.save.potions > 0 {
                                        store.save.potions -= 1
                                        store.save.hp = store.save.maxHp
                                        store.save.mp = store.save.maxMp
                                        store.autoSave("使用雷米的援助恢复满血")
                                    } else {
                                        store.showToast("药水不足！")
                                    }
                                }
                            }
                            HStack(spacing: 8) {
                                SkillCircleButton(name: "崩山击", sub: "范围", color: .orange) {
                                    scene.performAttack(skillName: "崩山击", rangeX: 240, rangeY: 110, multiplier: 3.8, color: .systemOrange)
                                }
                                SkillCircleButton(name: "大吸", sub: "聚怪", color: .pink) {
                                    scene.castBlackHoleSkill()
                                }
                                SkillCircleButton(name: "觉醒", sub: "魔狱血刹", color: .yellow) {
                                    scene.performAttack(skillName: "觉醒·魔狱血刹", rangeX: 560, rangeY: 220, multiplier: 8.8, color: .systemYellow)
                                }
                            }
                        }
                        
                        // 普通攻击大按钮
                        Button(action: {
                            scene.performAttack(skillName: nil, rangeX: 135, rangeY: 60, multiplier: 1.0, color: .white)
                        }) {
                            Text("普攻")
                                .font(.system(size: 16, weight: .heavy))
                                .foregroundColor(.white)
                                .frame(width: 68, height: 68)
                                .background(Circle().fill(Color.red.opacity(0.85)))
                                .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                        }
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 16)
                }
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .map: MapSheetView(scene: scene)
            case .bag: BagSheetView()
            case .quest: QuestSheetView()
            case .shop: ShopSheetView()
            case .gm: GMSheetView()
            }
        }
    }
}

// MARK: - 辅助组件
struct ProgressBarView: View {
    var value: Double
    var max: Double
    var color: Color
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4).fill(Color.gray.opacity(0.35))
                RoundedRectangle(cornerRadius: 4).fill(color)
                    .frame(width: geo.size.width * CGFloat(Swift.max(0, Swift.min(1, value / max))))
            }
        }
        .frame(width: 140, height: 8)
    }
}

struct HudButton: View {
    var title: String
    var bg: Color
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(bg.opacity(0.85))
                .cornerRadius(8)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.6), lineWidth: 1))
        }
    }
}

struct SkillCircleButton: View {
    var name: String
    var sub: String
    var color: Color
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(name).font(.system(size: 11, weight: .bold)).foregroundColor(.white)
                Text(sub).font(.system(size: 9)).foregroundColor(color)
            }
            .frame(width: 52, height: 52)
            .background(Circle().fill(Color.black.opacity(0.8)))
            .overlay(Circle().stroke(color, lineWidth: 2))
        }
    }
}

struct CartoonJoystick: View {
    var onMove: (CGVector) -> Void
    @State private var offset: CGSize = .zero
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.15))
                .frame(width: 120, height: 120)
                .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 2))
            Circle()
                .fill(Color.orange.opacity(0.85))
                .frame(width: 48, height: 48)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                .offset(offset)
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { val in
                    let dx = val.translation.width
                    let dy = val.translation.height
                    let dist = hypot(dx, dy)
                    let maxR: CGFloat = 42
                    if dist > maxR {
                        offset = CGSize(width: dx / dist * maxR, height: dy / dist * maxR)
                    } else {
                        offset = val.translation
                    }
                    // SpriteKit Y轴向上为正，SwiftUI向下为正，故取反
                    onMove(CGVector(dx: offset.width / maxR, dy: -offset.height / maxR))
                }
                .onEnded { _ in
                    offset = .zero
                    onMove(.zero)
                }
        )
    }
}

// MARK: - 弹窗页面
struct MapSheetView: View {
    var scene: CartoonBattleScene
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationView {
            List(DungeonMap.allCases) { map in
                HStack {
                    VStack(alignment: .leading) {
                        Text(map.rawValue).font(.headline)
                            .foregroundColor(map == .valley ? .purple : .primary)
                        Text(map.subtitle).font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    Button("进入") {
                        scene.loadMap(map)
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationTitle("阿拉德大陆传送阵")
            .toolbar { Button("关闭") { dismiss() } }
        }
    }
}

struct BagSheetView: View {
    @ObservedObject var store = GameStore.shared
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationView {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("当前武器：+\(store.save.equippedWeapon.reinforceLevel) \(store.save.equippedWeapon.name)")
                            .font(.headline)
                            .foregroundColor(store.save.equippedWeapon.rarity == .epic ? .orange : (store.save.equippedWeapon.rarity == .pink ? .pink : .primary))
                        Text("总攻击力：\(store.totalAttack) | 保护券：\(store.save.protectScrolls)张")
                            .font(.caption)
                    }
                    Spacer()
                    Button("凯丽强化(5000金)") {
                        store.reinforceWeapon()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .background(Color.secondary.opacity(0.15))
                .cornerRadius(10)
                .padding(.horizontal)
                
                List(store.save.inventory) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text("+\(item.reinforceLevel) \(item.name)")
                                .bold()
                                .foregroundColor(item.rarity == .epic ? .orange : (item.rarity == .pink ? .pink : .primary))
                            Text("[\(item.rarity.rawValue)] 攻击 +\(item.totalAtk)")
                                .font(.caption)
                        }
                        Spacer()
                        Button("穿戴") {
                            store.save.equippedWeapon = item
                            store.autoSave("已装备 \(item.name)")
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .navigationTitle("背包与凯丽强化机")
            .toolbar { Button("关闭") { dismiss() } }
        }
    }
}

struct QuestSheetView: View {
    @ObservedObject var store = GameStore.shared
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationView {
            List($store.save.quests) { $q in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(q.title).font(.headline)
                        Text(q.desc).font(.caption).foregroundColor(q.isPvp ? .green : .secondary)
                        Text("奖励：\(q.rewardGold)金币 / \(q.rewardExp)经验").font(.caption2)
                    }
                    Spacer()
                    if q.isCompleted && !q.isClaimed {
                        Button("领奖") {
                            q.isClaimed = true
                            store.save.gold += q.rewardGold
                            store.save.exp += q.rewardExp
                            store.autoSave("领取奖励：+\(q.rewardGold)金币")
                        }
                        .buttonStyle(.borderedProminent)
                    } else if q.isClaimed {
                        Text("已领取").font(.caption).foregroundColor(.gray)
                    } else {
                        Text("进行中").font(.caption).foregroundColor(.orange)
                    }
                }
            }
            .navigationTitle("任务手册(自动跳过决斗)")
            .toolbar { Button("关闭") { dismiss() } }
        }
    }
}

struct ShopSheetView: View {
    @ObservedObject var store = GameStore.shared
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationView {
            List {
                ShopRow(title: "冥域天空套礼盒", desc: "角色金光外观 · 全攻击+180", cost: 2000) {
                    store.save.hasSkyAvatar = true
                }
                ShopRow(title: "雷米的援助 x50", desc: "瞬间恢复 100% HP/MP", cost: 500) {
                    store.save.potions += 50
                }
                ShopRow(title: "魔界抗疲劳秘药", desc: "立即恢复 156 点满疲劳", cost: 300) {
                    store.save.fatigue = 156
                }
                ShopRow(title: "凯丽的强化保护券", desc: "+10以上强化失败不归零", cost: 1000) {
                    store.save.protectScrolls += 1
                }
            }
            .navigationTitle("点券商城 (余额: \(store.save.cera))")
            .toolbar { Button("关闭") { dismiss() } }
        }
    }
}

struct ShopRow: View {
    @ObservedObject var store = GameStore.shared
    var title: String
    var desc: String
    var cost: Int
    var onBuy: () -> Void
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(title).font(.headline)
                Text(desc).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            Button("\(cost)点券") {
                if store.save.cera >= cost {
                    store.save.cera -= cost
                    onBuy()
                    store.autoSave("购买成功：\(title)")
                } else {
                    store.showToast("点券不足，请在GM面板充值！")
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

struct GMSheetView: View {
    @ObservedObject var store = GameStore.shared
    @Environment(\.dismiss) var dismiss
    @State private var tab = 0
    
    var body: some View {
        NavigationView {
            VStack {
                Picker("GM分类", selection: $tab) {
                    Text("点券/金币").tag(0)
                    Text("养成强化").tag(1)
                    Text("粉装/史诗").tag(2)
                    Text("作弊开关").tag(3)
                }
                .pickerStyle(.segmented)
                .padding()
                
                List {
                    if tab == 0 {
                        Button("充值 +100,000 点券") {
                            store.save.cera += 100000
                            store.autoSave("GM：点券 +100,000")
                        }
                        Button("增加 +1,000,000 金币") {
                            store.save.gold += 1000000
                            store.autoSave("GM：金币 +100万")
                        }
                        Button("发送 99 个雷米的援助") {
                            store.save.potions += 99
                            store.autoSave("GM：药水 +99")
                        }
                        Button("发送 10 张强化保护券") {
                            store.save.protectScrolls += 10
                            store.autoSave("GM：保护券 +10")
                        }
                    } else if tab == 1 {
                        Button("角色直升 1 级") {
                            store.save.level = min(60, store.save.level + 1)
                            store.autoSave("GM：当前 Lv.\(store.save.level)")
                        }
                        Button("一键满级 (Lv.60 经典巅峰)") {
                            store.save.level = 60
                            store.save.maxHp = 9999
                            store.save.hp = 9999
                            store.autoSave("GM：已直升满级 Lv.60")
                        }
                        Button("恢复 156 点满疲劳") {
                            store.save.fatigue = 156
                            store.autoSave("GM：疲劳值已回满")
                        }
                        Button("当前武器一键强化 +15") {
                            store.save.equippedWeapon.reinforceLevel = 15
                            store.syncEquippedToInventory()
                            store.autoSave("GM：武器已强化至 +15")
                        }
                    } else if tab == 2 {
                        ForEach(GameStore.dropPool) { eq in
                            Button("发送 [\(eq.rarity.rawValue)] \(eq.name)") {
                                var copy = eq
                                copy.id = UUID().uuidString
                                store.save.inventory.append(copy)
                                store.autoSave("GM已发送 \(eq.name)")
                            }
                            .foregroundColor(eq.rarity == .epic ? .orange : .pink)
                        }
                    } else {
                        Toggle("开启无敌锁血", isOn: $store.save.godMode)
                            .onChange(of: store.save.godMode) { _ in store.autoSave("无敌状态已更新") }
                        Toggle("开启一刀秒杀", isOn: $store.save.oneHitKill)
                            .onChange(of: store.save.oneHitKill) { _ in store.autoSave("秒杀状态已更新") }
                        Toggle("祥瑞溪谷 100% 必出史诗", isOn: $store.save.valley100Epic)
                            .onChange(of: store.save.valley100Epic) { _ in store.autoSave("祥瑞溪谷掉率已更新") }
                        Button("重置全部本地存档", role: .destructive) {
                            store.resetAll()
                        }
                    }
                }
            }
            .navigationTitle("GM 控制台")
            .toolbar { Button("关闭") { dismiss() } }
        }
    }
}
