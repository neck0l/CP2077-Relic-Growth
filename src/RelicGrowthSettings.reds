// Relic Growth - Mod Settings, persistent combat progress, and native Relic point granting.
//
// Relic points are earned by defeating hostile enemies and are granted through the same
// AddDevelopmentPoints request the vanilla game uses (AddDevelopmentPointEffector), so
// Espionage points, Relic tree level and the native RelicUp notification stay vanilla.
//
// All configuration lives in standard Mod Settings toggles/sliders. No custom UI, HUD,
// overlays, inventory edits, or stat modifiers are created.

public class RelicGrowthSettings extends ScriptableSystem {
  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Enable Relic Growth")
  @runtimeProperty("ModSettings.description", "Master switch. When off, kills do not build progress or grant Relic points.")
  public let enabled: Bool = true;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Require Relic Tree Unlocked")
  @runtimeProperty("ModSettings.description", "Only count kills and grant points after the vanilla Relic tree is unlocked (ep1_tree_unlocked). Turn off to earn points early.")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let requireRelicTreeUnlocked: Bool = true;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Stop When Relic Tree Is Maxed")
  @runtimeProperty("ModSettings.description", "Stop granting points once your unspent Espionage points already cover every remaining Relic perk, preventing useless leftovers.")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let stopWhenTreeMaxed: Bool = true;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Native Relic Point Notification")
  @runtimeProperty("ModSettings.description", "Show the vanilla Relic level-up notification and sound when a Relic Growth point is earned.")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let nativeNotification: Bool = true;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Count Non-Lethal Takedowns")
  @runtimeProperty("ModSettings.description", "Count knocked-out enemies from non-lethal takedowns and non-lethal defeats toward Relic progress.")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let countNonLethalTakedowns: Bool = true;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "Progression")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Base Threshold (Normal Kills)")
  @runtimeProperty("ModSettings.description", "Normal-enemy equivalents needed for the first Relic point.")
  @runtimeProperty("ModSettings.min", "1")
  @runtimeProperty("ModSettings.max", "100")
  @runtimeProperty("ModSettings.step", "1")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let baseThreshold: Int32 = 8;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "Progression")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "Scaling Per Point")
  @runtimeProperty("ModSettings.description", "Extra normal-enemy equivalents added to the threshold for each Relic point earned through Relic Growth.")
  @runtimeProperty("ModSettings.min", "0")
  @runtimeProperty("ModSettings.max", "20")
  @runtimeProperty("ModSettings.step", "1")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let scalingPerPoint: Int32 = 1;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "Enemy Multipliers")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Weak / Trash Enemy (%)")
  @runtimeProperty("ModSettings.description", "Progress percentage awarded for Weak or Trash enemies. Normal enemy is 100%.")
  @runtimeProperty("ModSettings.min", "10")
  @runtimeProperty("ModSettings.max", "300")
  @runtimeProperty("ModSettings.step", "10")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let weakMultiplier: Int32 = 50;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "Enemy Multipliers")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Normal Enemy (%)")
  @runtimeProperty("ModSettings.description", "Progress percentage awarded for Normal enemies. The threshold is measured in this amount.")
  @runtimeProperty("ModSettings.min", "25")
  @runtimeProperty("ModSettings.max", "500")
  @runtimeProperty("ModSettings.step", "25")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let normalMultiplier: Int32 = 100;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "Enemy Multipliers")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Rare / Elite / Officer (%)")
  @runtimeProperty("ModSettings.description", "Progress percentage awarded for Rare, Elite and Officer enemies.")
  @runtimeProperty("ModSettings.min", "50")
  @runtimeProperty("ModSettings.max", "1000")
  @runtimeProperty("ModSettings.step", "50")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let eliteMultiplier: Int32 = 200;

  @runtimeProperty("ModSettings.mod", "Relic Growth")
  @runtimeProperty("ModSettings.category", "Enemy Multipliers")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Boss / Cyberpsycho / MaxTac (%)")
  @runtimeProperty("ModSettings.description", "Progress percentage awarded for Bosses, Cyberpsychos and MaxTac enemies.")
  @runtimeProperty("ModSettings.min", "100")
  @runtimeProperty("ModSettings.max", "2500")
  @runtimeProperty("ModSettings.step", "100")
  @runtimeProperty("ModSettings.dependency", "enabled")
  public let bossMultiplier: Int32 = 500;

  // Persistent save-scoped progress. Removed automatically if the save is written without
  // this mod; already-earned Relic points live in vanilla PlayerDevelopmentData.
  private persistent let m_schemaVersion: Int32;
  private persistent let m_progressUnits: Int32;
  private persistent let m_pointsGrantedByMod: Int32;
  private persistent let m_countedVictims: [EntityID];

  // Runtime-only state. Never persisted.
  private let m_player: wref<GameObject>;
  private let m_playerAttachedCallbackID: Uint32;
  private let m_playerDetachedCallbackID: Uint32;
  private let m_suppressedNotifications: Int32;

  public final static func Get(gi: GameInstance) -> ref<RelicGrowthSettings> {
    return GameInstance.GetScriptableSystemsContainer(gi).Get(n"RelicGrowthSettings") as RelicGrowthSettings;
  }

  public func OnAttach() {
    this.EnsureSchema();
    this.m_suppressedNotifications = 0;
    ModSettings.RegisterListenerToClass(this);
    ModSettings.RegisterListenerToModifications(this);
    this.RegisterPlayerCallbacks();
  }

  public func OnDetach() {
    this.UnregisterPlayerCallbacks();
    ModSettings.UnregisterListenerToClass(this);
    ModSettings.UnregisterListenerToModifications(this);
    this.m_player = null;
    this.m_suppressedNotifications = 0;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) {
    this.m_suppressedNotifications = 0;
    this.EnsureSchema();
  }

  private func EnsureSchema() -> Void {
    if this.m_schemaVersion < 1 {
      this.m_schemaVersion = 1;
      this.m_progressUnits = 0;
      this.m_pointsGrantedByMod = 0;
      ArrayClear(this.m_countedVictims);
    }
    if this.m_progressUnits < 0 {
      this.m_progressUnits = 0;
    }
    if this.m_pointsGrantedByMod < 0 {
      this.m_pointsGrantedByMod = 0;
    }
    while ArraySize(this.m_countedVictims) > 64 {
      ArrayErase(this.m_countedVictims, 0);
    }
  }

  private func RegisterPlayerCallbacks() -> Void {
    let playerSystem: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(playerSystem) {
      this.m_playerAttachedCallbackID = playerSystem
        .RegisterPlayerPuppetAttachedCallback(this, n"OnPlayerAttached");
      this.m_playerDetachedCallbackID = playerSystem
        .RegisterPlayerPuppetDetachedCallback(this, n"OnPlayerDetached");
    }
  }

  private func UnregisterPlayerCallbacks() -> Void {
    let playerSystem: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(playerSystem) {
      if this.m_playerAttachedCallbackID > 0u {
        playerSystem.UnregisterPlayerPuppetAttachedCallback(this.m_playerAttachedCallbackID);
      }
      if this.m_playerDetachedCallbackID > 0u {
        playerSystem.UnregisterPlayerPuppetDetachedCallback(this.m_playerDetachedCallbackID);
      }
    }
    this.m_playerAttachedCallbackID = 0u;
    this.m_playerDetachedCallbackID = 0u;
  }

  private func OnPlayerAttached(playerPuppet: ref<GameObject>) {
    if !IsDefined(playerPuppet) || !playerPuppet.IsPlayer() {
      return;
    }
    this.m_player = playerPuppet;
    this.m_suppressedNotifications = 0;
  }

  private func OnPlayerDetached(playerPuppet: ref<GameObject>) {
    let current: wref<GameObject> = this.m_player;
    if IsDefined(current) && IsDefined(playerPuppet) && current.GetEntityID() != playerPuppet.GetEntityID() {
      return;
    }
    this.m_player = null;
    this.m_suppressedNotifications = 0;
  }

  public cb func OnModSettingsChange() -> Void {
    this.m_suppressedNotifications = 0;
  }

  // Called by the LevelUpNotificationQueue wrapper for Espionage UI_LevelUp events.
  public func ConsumeSuppressedNotification() -> Bool {
    if this.m_suppressedNotifications > 0 {
      this.m_suppressedNotifications -= 1;
      return true;
    }
    return false;
  }

  public func HandleTargetNeutralized(player: ref<PlayerPuppet>, evt: ref<TargetNeutraliziedEvent>) -> Void {
    if !this.enabled || !IsDefined(player) || !IsDefined(evt) {
      return;
    }
    if !player.IsPlayer() || player.IsReplacer() {
      return;
    }
    if Equals(evt.type, ENeutralizeType.None) {
      return;
    }

    let game: GameInstance = player.GetGame();
    if this.requireRelicTreeUnlocked && GetFact(game, n"ep1_tree_unlocked") <= 0 {
      return;
    }

    let victimEntity: ref<Entity> = GameInstance.FindEntityByID(game, evt.targetID);
    let victim: ref<ScriptedPuppet> = victimEntity as ScriptedPuppet;
    if !IsDefined(victim) || victim.IsPlayer() {
      return;
    }
    if victim.IsCrowd() || victim.IsCharacterCivilian() || victim.IsCharacterChildren() {
      return;
    }
    if ScriptedPuppet.IsPlayerCompanion(victim) {
      return;
    }
    if !victim.IsHostile() {
      return;
    }

    let isNonLethal: Bool = Equals(evt.type, ENeutralizeType.Unconscious)
      || ScriptedPuppet.IsUnconscious(victim);
    if isNonLethal && !this.countNonLethalTakedowns {
      return;
    }

    let victimID: EntityID = victim.GetEntityID();
    if this.HasCountedVictim(victimID) {
      return;
    }

    let data: ref<PlayerDevelopmentData> = PlayerDevelopmentSystem.GetData(player);
    if !IsDefined(data) {
      return;
    }
    if this.stopWhenTreeMaxed && this.GetUsefulPointBudget(data) <= 0 {
      return;
    }

    let tierPercent: Int32 = this.GetEnemyMultiplier(victim);
    if tierPercent <= 0 {
      return;
    }

    this.RememberVictim(victimID);
    this.m_progressUnits += tierPercent;
    this.ProcessProgress(player, data);
  }

  private func HasCountedVictim(victimID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_countedVictims) {
      if this.m_countedVictims[i] == victimID {
        return true;
      }
      i += 1;
    }
    return false;
  }

  private func RememberVictim(victimID: EntityID) -> Void {
    while ArraySize(this.m_countedVictims) >= 64 {
      ArrayErase(this.m_countedVictims, 0);
    }
    ArrayPush(this.m_countedVictims, victimID);
  }

  private func GetEnemyMultiplier(victim: ref<ScriptedPuppet>) -> Int32 {
    if victim.IsBoss() || victim.IsMaxTac() || victim.IsCharacterCyberpsycho() {
      return Max(0, this.bossMultiplier);
    }
    let rarity: gamedataNPCRarity = victim.GetNPCRarity();
    if Equals(rarity, gamedataNPCRarity.Boss) || Equals(rarity, gamedataNPCRarity.MaxTac) {
      return Max(0, this.bossMultiplier);
    }
    if Equals(rarity, gamedataNPCRarity.Elite)
      || Equals(rarity, gamedataNPCRarity.Rare)
      || Equals(rarity, gamedataNPCRarity.Officer) {
      return Max(0, this.eliteMultiplier);
    }
    if Equals(rarity, gamedataNPCRarity.Weak) || Equals(rarity, gamedataNPCRarity.Trash) {
      return Max(0, this.weakMultiplier);
    }
    return Max(0, this.normalMultiplier);
  }

  private func GetCurrentThresholdUnits() -> Int32 {
    let base: Int32 = Max(1, this.baseThreshold);
    let scale: Int32 = Max(0, this.scalingPerPoint);
    let points: Int32 = Max(0, this.m_pointsGrantedByMod);
    let extra: Int32 = Min(scale * points, 1000000);
    return (base + extra) * 100;
  }

  private func GetUsefulPointBudget(data: ref<PlayerDevelopmentData>) -> Int32 {
    let remainingCost: Int32 = this.GetRemainingRelicPointCost(data);
    let available: Int32 = data.GetDevPoints(gamedataDevelopmentPointType.Espionage);
    return Max(0, remainingCost - available);
  }

  // Total Espionage points still needed to buy every Relic perk.
  private func GetRemainingRelicPointCost(data: ref<PlayerDevelopmentData>) -> Int32 {
    let remaining: Int32 = 0;
    remaining += this.GetPerkRemainingCost(data, gamedataNewPerkType.Espionage_Central_Milestone_1, 3);
    remaining += this.GetPerkRemainingCost(data, gamedataNewPerkType.Espionage_Left_Milestone_Perk, 3);
    remaining += this.GetPerkRemainingCost(data, gamedataNewPerkType.Espionage_Right_Milestone_1, 3);
    remaining += this.GetPerkRemainingCost(data, gamedataNewPerkType.Espionage_Central_Perk_1_1, 1);
    remaining += this.GetPerkRemainingCost(data, gamedataNewPerkType.Espionage_Central_Perk_1_2, 1);
    remaining += this.GetPerkRemainingCost(data, gamedataNewPerkType.Espionage_Central_Perk_1_3, 1);
    remaining += this.GetPerkRemainingCost(data, gamedataNewPerkType.Espionage_Central_Perk_1_4, 1);
    remaining += this.GetPerkRemainingCost(data, gamedataNewPerkType.Espionage_Left_Perk_1_2, 1);
    remaining += this.GetPerkRemainingCost(data, gamedataNewPerkType.Espionage_Right_Perk_1_1, 1);
    return remaining;
  }

  private func GetPerkRemainingCost(
    data: ref<PlayerDevelopmentData>,
    perkType: gamedataNewPerkType,
    costPerLevel: Int32
  ) -> Int32 {
    let record: wref<NewPerk_Record> = RPGManager.GetNewPerkRecord(perkType);
    if !IsDefined(record) {
      return 0;
    }
    let maxLevel: Int32 = record.GetLevelsCount();
    let owned: Int32 = data.IsNewPerkBought(perkType);
    return Max(0, maxLevel - owned) * costPerLevel;
  }

  private func ProcessProgress(player: ref<PlayerPuppet>, data: ref<PlayerDevelopmentData>) -> Void {
    let granted: Int32 = 0;
    while this.m_progressUnits >= this.GetCurrentThresholdUnits() && granted < 50 {
      if this.stopWhenTreeMaxed {
        let budget: Int32 = this.GetUsefulPointBudget(data) - granted;
        if budget <= 0 {
          break;
        }
      }
      this.m_progressUnits -= this.GetCurrentThresholdUnits();
      this.m_pointsGrantedByMod += 1;
      granted += 1;
    }
    if granted <= 0 {
      return;
    }

    let currentLevel: Int32 = data.GetProficiencyLevel(gamedataProficiencyType.Espionage);
    let maxLevel: Int32 = data.GetProficiencyAbsoluteMaxLevel(gamedataProficiencyType.Espionage);
    let headroom: Int32 = Max(0, maxLevel - currentLevel);
    let requestAmount: Int32 = Min(granted, headroom);
    let directAmount: Int32 = granted - requestAmount;

    if requestAmount > 0 {
      let devSystem: ref<PlayerDevelopmentSystem> = PlayerDevelopmentSystem.GetInstance(player);
      if IsDefined(devSystem) {
        if !this.nativeNotification {
          this.m_suppressedNotifications += 1;
        }
        let request: ref<AddDevelopmentPoints> = new AddDevelopmentPoints();
        let playerObj: ref<GameObject> = player;
        request.Set(playerObj, requestAmount, gamedataDevelopmentPointType.Espionage);
        devSystem.QueueRequest(request);
      } else {
        data.AddDevelopmentPoints(requestAmount, gamedataDevelopmentPointType.Espionage);
      }
    }
    if directAmount > 0 {
      // Level cap already reached; add any surplus as unspent points only when
      // Stop When Relic Tree Is Maxed is disabled, so Espionage level never overflows.
      data.AddDevelopmentPoints(directAmount, gamedataDevelopmentPointType.Espionage);
    }
  }
}
