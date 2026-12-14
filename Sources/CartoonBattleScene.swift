import SpriteKit
import SwiftUI

enum DungeonMap: String, CaseIterable, Identifiable {
    case valley = "祥瑞溪谷"
    case town = "赫顿玛尔"
    case lorien = "格兰之森"
    case sky = "天空之城"
    case dark = "暗黑城"
    case scream = "悲鸣洞穴"
    
    var id: String { rawValue }
    var subtitle: String {
        switch self {
        case .valley: return "专属高爆深渊 · 掉落粉装与60史诗"
        case .town: return "安全主城 · 凯丽强化机所在"
        case .lorien: return "Lv.1~18 经典僵尸王领地"
        case .sky: return "Lv.20~30 悬空城经典副本"
        case .dark: return "Lv.45~55 无头骑士领地"
        case .scream: return "Lv.55~60 虫王戮蛊 · 掉落魔剑"
        }
    }
    var bossName: String {
        switch self {
        case .valley: return "深渊领主·炎魔之魂"
        case .town: return ""
        case .lorien: return "领主·拉莫斯"
        case .sky: return "领主·罪恶之眼"
        case .dark: return "领主·无头骑士"
        case .scream: return "领主·虫王戮蛊"
        }
    }
    var bossMaxHp: Int {
        switch self {
        case .valley: return 4500
        case .town: return 0
        case .lorien: return 1200
        case .sky: return 2600
        case .dark: return 5200
        case .scream: return 8500
        }
    }
    var skyColors: (UIColor, UIColor) {
        switch self {
        case .valley: return (UIColor(red: 0.24, green: 0.12, blue: 0.42, alpha: 1), UIColor(red: 0.85, green: 0.45, blue: 0.55, alpha: 1))
        case .town: return (UIColor(red: 0.25, green: 0.55, blue: 0.85, alpha: 1), UIColor(red: 0.65, green: 0.85, blue: 0.95, alpha: 1))
        case .lorien: return (UIColor(red: 0.15, green: 0.45, blue: 0.35, alpha: 1), UIColor(red: 0.55, green: 0.80, blue: 0.55, alpha: 1))
        case .sky: return (UIColor(red: 0.18, green: 0.62, blue: 0.92, alpha: 1), UIColor(red: 0.88, green: 0.95, blue: 1.0, alpha: 1))
        case .dark: return (UIColor(red: 0.18, green: 0.18, blue: 0.26, alpha: 1), UIColor(red: 0.42, green: 0.36, blue: 0.52, alpha: 1))
        case .scream: return (UIColor(red: 0.35, green: 0.14, blue: 0.28, alpha: 1), UIColor(red: 0.78, green: 0.38, blue: 0.35, alpha: 1))
        }
    }
}

class CartoonEnemyNode: SKNode {
    var enemyName: String
    var isBoss: Bool
    var hp: Int
    var maxHp: Int
    private let bodyNode: SKShapeNode
    private let hpBarFill: SKShapeNode
    
    init(name: String, isBoss: Bool, maxHp: Int) {
        self.enemyName = name
        self.isBoss = isBoss
        self.hp = maxHp
        self.maxHp = maxHp
        
        let radius: CGFloat = isBoss ? 34 : 22
        bodyNode = SKShapeNode(circleOfRadius: radius)
        bodyNode.fillColor = isBoss ? UIColor(red: 0.92, green: 0.25, blue: 0.30, alpha: 1) : UIColor(red: 0.38, green: 0.52, blue: 0.88, alpha: 1)
        bodyNode.strokeColor = .white
        bodyNode.lineWidth = 3
        bodyNode.position = CGPoint(x: 0, y: radius)
        
        // 卡通大眼睛与角装饰
        let eyeL = SKShapeNode(circleOfRadius: isBoss ? 6 : 4)
        eyeL.fillColor = .yellow
        eyeL.strokeColor = .black
        eyeL.lineWidth = 1.5
        eyeL.position = CGPoint(x: -radius * 0.35, y: radius * 0.2)
        bodyNode.addChild(eyeL)
        
        let eyeR = SKShapeNode(circleOfRadius: isBoss ? 6 : 4)
        eyeR.fillColor = .yellow
        eyeR.strokeColor = .black
        eyeR.lineWidth = 1.5
        eyeR.position = CGPoint(x: radius * 0.15, y: radius * 0.2)
        bodyNode.addChild(eyeR)
        
        // 血条
        let barW: CGFloat = isBoss ? 76 : 50
        let bg = SKShapeNode(rectOf: CGSize(width: barW, height: 7), cornerRadius: 3.5)
        bg.fillColor = UIColor.black.withAlphaComponent(0.7)
        bg.strokeColor = .white
        bg.lineWidth = 1
        bg.position = CGPoint(x: 0, y: radius * 2 + 12)
        
        hpBarFill = SKShapeNode(rectOf: CGSize(width: barW - 2, height: 5), cornerRadius: 2.5)
        hpBarFill.fillColor = isBoss ? .systemOrange : .systemGreen
        hpBarFill.strokeColor = .clear
        hpBarFill.position = CGPoint(x: 0, y: radius * 2 + 12)
        
        super.init()
        
        // 脚底卡通阴影
        let shadow = SKShapeNode(ellipseOf: CGSize(width: radius * 1.8, height: 14))
        shadow.fillColor = UIColor.black.withAlphaComponent(0.35)
        shadow.strokeColor = .clear
        addChild(shadow)
        
        addChild(bodyNode)
        addChild(bg)
        addChild(hpBarFill)
        
        let label = SKLabelNode(text: name)
        label.fontName = "PingFangSC-Semibold"
        label.fontSize = isBoss ? 13 : 11
        label.fontColor = isBoss ? .systemYellow : .white
        label.position = CGPoint(x: 0, y: radius * 2 + 20)
        addChild(label)
        
        // Q弹呼吸动画
        let squish = SKAction.sequence([
            SKAction.scaleX(to: 1.06, y: 0.94, duration: 0.45),
            SKAction.scaleX(to: 0.96, y: 1.04, duration: 0.45)
        ])
        bodyNode.run(SKAction.repeatForever(squish))
    }
    
    required init?(coder aDecoder: NSCoder) { fatalError() }
    
    func takeDamage(_ dmg: Int) -> Bool {
        hp -= dmg
        let ratio = max(0, CGFloat(hp) / CGFloat(maxHp))
        hpBarFill.xScale = ratio
        
        // 受击闪白弹跳
        bodyNode.run(SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.06),
            SKAction.scale(to: 1.0, duration: 0.08)
        ]))
        return hp <= 0
    }
}

class LootDropNode: SKNode {
    let equipment: Equipment
    init(equipment: Equipment) {
        self.equipment = equipment
        super.init()
        
        let isEpic = (equipment.rarity == .epic)
        let beamColor = isEpic ? UIColor.systemOrange : UIColor.systemPink
        
        // 卡通光柱
        let beam = SKShapeNode(rectOf: CGSize(width: 26, height: 150), cornerRadius: 12)
        beam.fillColor = beamColor.withAlphaComponent(0.38)
        beam.strokeColor = beamColor
        beam.lineWidth = 2
        beam.position = CGPoint(x: 0, y: 75)
        addChild(beam)
        
        // 卡通宝箱/武器图标
        let box = SKShapeNode(rectOf: CGSize(width: 28, height: 22), cornerRadius: 6)
        box.fillColor = isEpic ? .systemYellow : .systemPink
        box.strokeColor = .white
        box.lineWidth = 2.5
        box.position = CGPoint(x: 0, y: 14)
        addChild(box)
        
        let title = SKLabelNode(text: equipment.name)
        title.fontName = "PingFangSC-Bold"
        title.fontSize = 13
        title.fontColor = isEpic ? .systemYellow : UIColor(red: 1.0, green: 0.45, blue: 0.80, alpha: 1)
        title.position = CGPoint(x: 0, y: 34)
        addChild(title)
        
        let floatAnim = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 8, duration: 0.5),
            SKAction.moveBy(x: 0, y: -8, duration: 0.5)
        ])
        box.run(SKAction.repeatForever(floatAnim))
    }
    required init?(coder aDecoder: NSCoder) { fatalError() }
}

class CartoonBattleScene: SKScene {
    var currentMap: DungeonMap = .valley
    var moveVector: CGVector = .zero
    
    private let worldLayer = SKNode()
    private let playerNode = SKNode()
    private var playerBody: SKShapeNode!
    private var weaponNode: SKShapeNode!
    private var facingRight: Bool = true
    
    private var enemies: [CartoonEnemyNode] = []
    private var drops: [LootDropNode] = []
    private var bgTopNode: SKShapeNode!
    private var groundNode: SKShapeNode!
    private var mapWatermark: SKLabelNode!
    
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.12, green: 0.14, blue: 0.22, alpha: 1)
        addChild(worldLayer)
        setupEnvironment()
        setupCartoonHero()
        loadMap(.valley, consumeFatigue: false)
    }
    
    private func setupEnvironment() {
        bgTopNode = SKShapeNode(rect: CGRect(x: 0, y: size.height * 0.45, width: size.width, height: size.height * 0.55))
        bgTopNode.strokeColor = .clear
        bgTopNode.zPosition = -20
        worldLayer.addChild(bgTopNode)
        
        // 卡通草地/石板地面（2.5D纵深活动区）
        groundNode = SKShapeNode(rect: CGRect(x: 0, y: 0, width: size.width, height: size.height * 0.48))
        groundNode.fillColor = UIColor(red: 0.22, green: 0.26, blue: 0.34, alpha: 1)
        groundNode.strokeColor = UIColor.white.withAlphaComponent(0.25)
        groundNode.lineWidth = 3
        groundNode.zPosition = -15
        worldLayer.addChild(groundNode)
        
        // 卡通云朵装饰
        for i in 0..<4 {
            let cloud = SKShapeNode(ellipseOf: CGSize(width: 110, height: 38))
            cloud.fillColor = UIColor.white.withAlphaComponent(0.18)
            cloud.strokeColor = .clear
            cloud.position = CGPoint(x: CGFloat(i) * 240 + 100, y: size.height * 0.72 + CGFloat(i % 2) * 35)
            cloud.zPosition = -18
            worldLayer.addChild(cloud)
        }
        
        mapWatermark = SKLabelNode(text: "")
        mapWatermark.fontName = "PingFangSC-Heavy"
        mapWatermark.fontSize = 26
        mapWatermark.fontColor = UIColor.white.withAlphaComponent(0.22)
        mapWatermark.position = CGPoint(x: size.width * 0.5, y: size.height * 0.52)
        mapWatermark.zPosition = -10
        worldLayer.addChild(mapWatermark)
    }
    
    private func setupCartoonHero() {
        // 脚底阴影
        let shadow = SKShapeNode(ellipseOf: CGSize(width: 48, height: 14))
        shadow.fillColor = UIColor.black.withAlphaComponent(0.4)
        shadow.strokeColor = .clear
        playerNode.addChild(shadow)
        
        // Q版卡通鬼剑士身体（圆润描边风）
        playerBody = SKShapeNode(rectOf: CGSize(width: 34, height: 42), cornerRadius: 12)
        playerBody.fillColor = UIColor(red: 0.95, green: 0.95, blue: 0.98, alpha: 1)
        playerBody.strokeColor = .black
        playerBody.lineWidth = 2.5
        playerBody.position = CGPoint(x: 0, y: 22)
        playerNode.addChild(playerBody)
        
        // Q版大头与刺猬发型
        let head = SKShapeNode(circleOfRadius: 18)
        head.fillColor = UIColor(red: 1.0, green: 0.86, blue: 0.74, alpha: 1)
        head.strokeColor = .black
        head.lineWidth = 2.5
        head.position = CGPoint(x: 0, y: 50)
        playerNode.addChild(head)
        
        let hair = SKShapeNode(ellipseOf: CGSize(width: 40, height: 22))
        hair.fillColor = .white
        hair.strokeColor = .black
        hair.lineWidth = 2.5
        hair.position = CGPoint(x: -2, y: 63)
        playerNode.addChild(hair)
        
        // 标志性猩红鬼手
        let ghostArm = SKShapeNode(rectOf: CGSize(width: 12, height: 22), cornerRadius: 5)
        ghostArm.fillColor = .systemRed
        ghostArm.strokeColor = .black
        ghostArm.lineWidth = 2
        ghostArm.position = CGPoint(x: 16, y: 24)
        playerNode.addChild(ghostArm)
        
        // 卡通巨剑
        weaponNode = SKShapeNode(rectOf: CGSize(width: 58, height: 11), cornerRadius: 4)
        weaponNode.fillColor = .systemOrange
        weaponNode.strokeColor = .white
        weaponNode.lineWidth = 2
        weaponNode.position = CGPoint(x: 34, y: 26)
        weaponNode.zRotation = 0.35
        playerNode.addChild(weaponNode)
        
        playerNode.position = CGPoint(x: 160, y: size.height * 0.25)
        worldLayer.addChild(playerNode)
    }
    
    func loadMap(_ map: DungeonMap, consumeFatigue: Bool = true) {
        let store = GameStore.shared
        if map != .town && consumeFatigue {
            if store.save.fatigue <= 0 {
                store.showToast("疲劳值不足！请在GM面板或商城恢复")
                return
            }
            store.save.fatigue = max(0, store.save.fatigue - 4)
        }
        
        currentMap = map
        let colors = map.skyColors
        bgTopNode.fillColor = colors.0
        groundNode.fillColor = colors.1.withAlphaComponent(0.35)
        mapWatermark.text = "【\(map.rawValue)】\(map.subtitle)"
        
        enemies.forEach { $0.removeFromParent() }
        enemies.removeAll()
        drops.forEach { $0.removeFromParent() }
        drops.removeAll()
        
        playerNode.position = CGPoint(x: 150, y: size.height * 0.24)
        
        if map != .town {
            spawnWave()
        }
        store.autoSave("进入 \(map.rawValue)")
    }
    
    private func spawnWave() {
        guard currentMap != .town else { return }
        let baseHp = currentMap.bossMaxHp
        for i in 0..<3 {
            let mob = CartoonEnemyNode(name: "深渊小恶魔", isBoss: false, maxHp: Int(Double(baseHp) * 0.32))
            mob.position = CGPoint(x: size.width * 0.56 + CGFloat(i) * 65, y: size.height * (0.14 + CGFloat(i) * 0.11))
            worldLayer.addChild(mob)
            enemies.append(mob)
        }
        let boss = CartoonEnemyNode(name: currentMap.bossName, isBoss: true, maxHp: baseHp)
        boss.position = CGPoint(x: size.width * 0.80, y: size.height * 0.25)
        worldLayer.addChild(boss)
        enemies.append(boss)
    }
    
    func performAttack(skillName: String?, rangeX: CGFloat, rangeY: CGFloat, multiplier: Double, color: UIColor) {
        // 武器挥砍动画
        weaponNode.run(SKAction.sequence([
            SKAction.rotate(toAngle: -0.9, duration: 0.08),
            SKAction.rotate(toAngle: 0.35, duration: 0.12)
        ]))
        
        // 卡通弧形刀光特效
        let slash = SKShapeNode(circleOfRadius: rangeX * 0.55)
        slash.fillColor = color.withAlphaComponent(0.28)
        slash.strokeColor = color
        slash.lineWidth = 4
        slash.position = CGPoint(x: playerNode.position.x + (facingRight ? 45 : -45), y: playerNode.position.y + 28)
        worldLayer.addChild(slash)
        slash.run(SKAction.sequence([
            SKAction.group([SKAction.scale(to: 1.35, duration: 0.18), SKAction.fadeOut(withDuration: 0.18)]),
            SKAction.removeFromParent()
        ]))
        
        if let sName = skillName {
            let lbl = SKLabelNode(text: sName + "!")
            lbl.fontName = "PingFangSC-Heavy"
            lbl.fontSize = 18
            lbl.fontColor = color
            lbl.position = CGPoint(x: playerNode.position.x, y: playerNode.position.y + 82)
            worldLayer.addChild(lbl)
            lbl.run(SKAction.sequence([
                SKAction.moveBy(x: 0, y: 24, duration: 0.45),
                SKAction.removeFromParent()
            ]))
        }
        
        let store = GameStore.shared
        let atk = store.totalAttack
        
        for i in stride(from: enemies.count - 1, through: 0, by: -1) {
            let e = enemies[i]
            let dx = abs(e.position.x - playerNode.position.x)
            let dy = abs(e.position.y - playerNode.position.y)
            let inFront = (facingRight && e.position.x >= playerNode.position.x - 30) || (!facingRight && e.position.x <= playerNode.position.x + 30)
            
            if inFront && dx <= rangeX && dy <= rangeY {
                let dmg = store.save.oneHitKill ? 9999999 : Int(Double(atk) * multiplier * Double.random(in: 0.9...1.25))
                showFloatingDamage(dmg, at: CGPoint(x: e.position.x, y: e.position.y + 65), color: color)
                e.position.x += (facingRight ? 14 : -14)
                
                if e.takeDamage(dmg) {
                    handleEnemyDefeated(e)
                    e.removeFromParent()
                    enemies.remove(at: i)
                }
            }
        }
    }
    
    func castBlackHoleSkill() {
        for e in enemies {
            e.run(SKAction.move(to: CGPoint(x: playerNode.position.x + (facingRight ? 75 : -75), y: playerNode.position.y), duration: 0.15))
        }
        performAttack(skillName: "噬魂封魔斩", rangeX: 250, rangeY: 120, multiplier: 4.5, color: .systemRed)
    }
    
    private func showFloatingDamage(_ dmg: Int, at pos: CGPoint, color: UIColor) {
        let lbl = SKLabelNode(text: "-\(dmg)")
        lbl.fontName = "PingFangSC-Heavy"
        lbl.fontSize = 18
        lbl.fontColor = color
        lbl.position = pos
        worldLayer.addChild(lbl)
        lbl.run(SKAction.sequence([
            SKAction.group([SKAction.moveBy(x: 0, y: 36, duration: 0.5), SKAction.fadeOut(withDuration: 0.5)]),
            SKAction.removeFromParent()
        ]))
    }
    
    private func handleEnemyDefeated(_ enemy: CartoonEnemyNode) {
        let store = GameStore.shared
        store.save.gold += enemy.isBoss ? 18000 : 1500
        store.save.exp += enemy.isBoss ? 650 : 140
        
        if store.save.exp >= store.save.level * 400 && store.save.level < 60 {
            store.save.exp = 0
            store.save.level += 1
            store.save.maxHp += 300
            store.save.hp = store.save.maxHp
            store.showToast("升级啦！当前等级 Lv.\(store.save.level)")
        }
        
        if enemy.isBoss {
            for idx in store.save.quests.indices {
                if store.save.quests[idx].id == "q1" { store.save.quests[idx].isCompleted = true }
                if store.save.quests[idx].id == "q4" && currentMap == .valley { store.save.quests[idx].isCompleted = true }
            }
            
            let roll = Double.random(in: 0...1)
            let isValley = (currentMap == .valley)
            if store.save.valley100Epic || (isValley && roll < 0.45) || (!isValley && roll < 0.12) {
                let epics = GameStore.dropPool.filter { $0.rarity == .epic }
                if let picked = epics.randomElement() {
                    var item = picked; item.id = UUID().uuidString
                    spawnLoot(item, at: enemy.position)
                    triggerEpicFlash()
                }
            } else if (isValley && roll < 0.85) || (!isValley && roll < 0.35) {
                let pinks = GameStore.dropPool.filter { $0.rarity == .pink }
                if let picked = pinks.randomElement() {
                    var item = picked; item.id = UUID().uuidString
                    spawnLoot(item, at: enemy.position)
                }
            }
            store.autoSave("击败 \(enemy.enemyName)！进度已自动存档")
        }
    }
    
    private func spawnLoot(_ eq: Equipment, at pos: CGPoint) {
        let drop = LootDropNode(equipment: eq)
        drop.position = pos
        worldLayer.addChild(drop)
        drops.append(drop)
    }
    
    private func triggerEpicFlash() {
        let flash = SKShapeNode(rect: CGRect(origin: .zero, size: size))
        flash.fillColor = UIColor.systemYellow.withAlphaComponent(0.65)
        flash.strokeColor = .clear
        flash.zPosition = 100
        addChild(flash)
        flash.run(SKAction.sequence([SKAction.fadeOut(withDuration: 0.45), SKAction.removeFromParent()]))
        GameStore.shared.showToast("★ 史诗闪光！祥瑞深渊柱降临！ ★")
    }
    
    override func update(_ currentTime: TimeInterval) {
        // 玩家移动与朝向
        if moveVector.dx != 0 || moveVector.dy != 0 {
            let nextX = max(40, min(size.width - 40, playerNode.position.x + moveVector.dx * 4.5))
            let nextY = max(35, min(size.height * 0.44, playerNode.position.y + moveVector.dy * 3.2))
            playerNode.position = CGPoint(x: nextX, y: nextY)
            
            if moveVector.dx > 0.1 && !facingRight {
                facingRight = true
                playerNode.xScale = 1
            } else if moveVector.dx < -0.1 && facingRight {
                facingRight = false
                playerNode.xScale = -1
            }
        }
        
        // 同步天空套金光外观与武器颜色
        let store = GameStore.shared
        playerBody.fillColor = store.save.hasSkyAvatar ? UIColor(red: 1.0, green: 0.88, blue: 0.35, alpha: 1) : UIColor(red: 0.95, green: 0.95, blue: 0.98, alpha: 1)
        weaponNode.fillColor = store.save.equippedWeapon.rarity == .epic ? .systemYellow : (store.save.equippedWeapon.rarity == .pink ? .systemPink : .lightGray)
        
        // 自动拾取掉落物
        for i in stride(from: drops.count - 1, through: 0, by: -1) {
            let d = drops[i]
            if hypot(d.position.x - playerNode.position.x, d.position.y - playerNode.position.y) < 55 {
                store.save.inventory.append(d.equipment)
                store.autoSave("拾取 [\(d.equipment.name)]")
                d.removeFromParent()
                drops.remove(at: i)
            }
        }
        
        // 怪物追击
        for e in enemies {
            let dx = playerNode.position.x - e.position.x
            let dy = playerNode.position.y - e.position.y
            let dist = hypot(dx, dy)
            if dist > 62 {
                e.position.x += (dx / dist) * 1.15
                e.position.y += (dy / dist) * 0.85
            } else if !store.save.godMode && Int.random(in: 0..<60) == 0 {
                store.save.hp = max(1, store.save.hp - 25)
            }
        }
        
        // 清空后自动刷新下一波
        if currentMap != .town && enemies.isEmpty && drops.isEmpty {
            spawnWave()
        }
    }
}
