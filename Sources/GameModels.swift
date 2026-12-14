import Foundation
import Combine

enum ItemRarity: String, Codable {
    case common = "普通"
    case rare = "稀有"
    case pink = "神器(粉)"
    case epic = "史诗(金)"
}

struct Equipment: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var rarity: ItemRarity
    var baseAtk: Int
    var reinforceLevel: Int = 0
    
    var totalAtk: Int {
        return baseAtk + reinforceLevel * 42
    }
}

struct GameQuest: Identifiable, Codable {
    var id: String
    var title: String
    var desc: String
    var isPvp: Bool
    var isCompleted: Bool
    var isClaimed: Bool
    var rewardGold: Int
    var rewardExp: Int
}

struct PlayerSaveData: Codable {
    var level: Int = 1
    var exp: Int = 0
    var hp: Int = 1200
    var maxHp: Int = 1200
    var mp: Int = 600
    var maxMp: Int = 600
    var fatigue: Int = 156
    var gold: Int = 50000
    var cera: Int = 99999
    var potions: Int = 30
    var protectScrolls: Int = 3
    var hasSkyAvatar: Bool = false
    
    // GM 作弊开关
    var godMode: Bool = false
    var oneHitKill: Bool = false
    var valley100Epic: Bool = false
    
    var equippedWeapon: Equipment
    var inventory: [Equipment]
    var quests: [GameQuest]
}

class GameStore: ObservableObject {
    static let shared = GameStore()
    @Published var save: PlayerSaveData
    @Published var toastMessage: String? = nil
    
    private let saveKey = "DNF60_NATIVE_CARTOON_SAVE_V1"
    
    static let dropPool: [Equipment] = [
        Equipment(name: "流光星陨刀", rarity: .pink, baseAtk: 480),
        Equipment(name: "魔剑-阿波菲斯", rarity: .pink, baseAtk: 630),
        Equipment(name: "裁决者-国殇", rarity: .pink, baseAtk: 510),
        Equipment(name: "双龙魔影剑", rarity: .pink, baseAtk: 495),
        Equipment(name: "无影剑-艾雷诺", rarity: .epic, baseAtk: 570),
        Equipment(name: "逸龙剑-抉择", rarity: .epic, baseAtk: 690),
        Equipment(name: "天脊乾坤剑", rarity: .epic, baseAtk: 545),
        Equipment(name: "十字斩刀-者", rarity: .epic, baseAtk: 585),
        Equipment(name: "子午七星剑", rarity: .epic, baseAtk: 655)
    ]
    
    init() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode(PlayerSaveData.self, from: data) {
            self.save = decoded
        } else {
            let starter = Equipment(name: "卡通木制太刀", rarity: .common, baseAtk: 55)
            self.save = PlayerSaveData(
                equippedWeapon: starter,
                inventory: [starter],
                quests: [
                    GameQuest(id: "q1", title: "[主线] 格兰之森的异变", desc: "在任意副本击败领主", isPvp: false, isCompleted: false, isClaimed: false, rewardGold: 20000, rewardExp: 500),
                    GameQuest(id: "q2", title: "[决斗] 证明你的实力(胜1场)", desc: "单机版已自动跳过决斗场并完成", isPvp: true, isCompleted: true, isClaimed: false, rewardGold: 50000, rewardExp: 1200),
                    GameQuest(id: "q3", title: "[觉醒] 狱血魔神的试炼(段位任务)", desc: "单机版已自动跳过决斗场并完成", isPvp: true, isCompleted: true, isClaimed: false, rewardGold: 100000, rewardExp: 3000),
                    GameQuest(id: "q4", title: "[深渊] 征服祥瑞溪谷", desc: "前往祥瑞溪谷击败深渊领主", isPvp: false, isCompleted: false, isClaimed: false, rewardGold: 88000, rewardExp: 2500)
                ]
            )
            autoSave()
        }
    }
    
    var totalAttack: Int {
        let base = 85 + save.level * 15
        let avatarBonus = save.hasSkyAvatar ? 180 : 0
        return base + save.equippedWeapon.totalAtk + avatarBonus
    }
    
    func autoSave(_ msg: String? = nil) {
        if let encoded = try? JSONEncoder().encode(save) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
        if let m = msg {
            showToast(m)
        }
    }
    
    func showToast(_ msg: String) {
        DispatchQueue.main.async {
            self.toastMessage = msg
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                if self.toastMessage == msg {
                    self.toastMessage = nil
                }
            }
        }
    }
    
    func reinforceWeapon() {
        guard save.gold >= 5000 else {
            showToast("金币不足 5,000！")
            return
        }
        save.gold -= 5000
        let cur = save.equippedWeapon.reinforceLevel
        let rate = cur < 10 ? 0.85 : max(0.25, 0.72 - Double(cur - 10) * 0.12)
        if Double.random(in: 0...1) < rate {
            save.equippedWeapon.reinforceLevel += 1
            syncEquippedToInventory()
            autoSave("凯丽强化成功！武器变为 +\(save.equippedWeapon.reinforceLevel)")
        } else {
            if cur >= 10 && save.protectScrolls > 0 {
                save.protectScrolls -= 1
                autoSave("强化失败！保护券生效，保留 +\(cur)")
            } else if cur >= 10 {
                save.equippedWeapon.reinforceLevel = 0
                syncEquippedToInventory()
                autoSave("强化失败！装备归零（可用保护券或GM强化）")
            } else {
                autoSave("强化失败，等级未变")
            }
        }
    }
    
    func syncEquippedToInventory() {
        if let idx = save.inventory.firstIndex(where: { $0.id == save.equippedWeapon.id }) {
            save.inventory[idx] = save.equippedWeapon
        }
    }
    
    func resetAll() {
        UserDefaults.standard.removeObject(forKey: saveKey)
        let starter = Equipment(name: "卡通木制太刀", rarity: .common, baseAtk: 55)
        save = PlayerSaveData(
            equippedWeapon: starter,
            inventory: [starter],
            quests: [
                GameQuest(id: "q1", title: "[主线] 格兰之森的异变", desc: "在任意副本击败领主", isPvp: false, isCompleted: false, isClaimed: false, rewardGold: 20000, rewardExp: 500),
                GameQuest(id: "q2", title: "[决斗] 证明你的实力(胜1场)", desc: "单机版已自动跳过决斗场并完成", isPvp: true, isCompleted: true, isClaimed: false, rewardGold: 50000, rewardExp: 1200),
                GameQuest(id: "q3", title: "[觉醒] 狱血魔神的试炼(段位任务)", desc: "单机版已自动跳过决斗场并完成", isPvp: true, isCompleted: true, isClaimed: false, rewardGold: 100000, rewardExp: 3000),
                GameQuest(id: "q4", title: "[深渊] 征服祥瑞溪谷", desc: "前往祥瑞溪谷击败深渊领主", isPvp: false, isCompleted: false, isClaimed: false, rewardGold: 88000, rewardExp: 2500)
            ]
        )
        autoSave("存档已重置")
    }
}
