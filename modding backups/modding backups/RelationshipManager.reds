public class RelationshipManager extends ScriptableSystem {
    private persistent let m_npcIds: array<CName>;
    private persistent let m_affinities: array<Int32>;
    private persistent let m_flatlineUsed: array<Bool>;

    public static func GetInstance(game: GameInstance) -> ref<RelationshipManager> {
        return GameInstance.GetScriptableSystemsContainer(game).Get(n"RelationshipManager") as RelationshipManager;

    }

private func FindIndex(npcId: CName) -> Int32 {
        let i: Int32 = 0;
        let size: Int32 = ArraySize(this.m_npcIds);

        while i < size {
            if Equals(this.m_npcIds[i], npcId) {
                return i;
            }
            i += 1;
        }

        return -1;
    }

private func EnsureSlot(npcId: CName) -> Int32 {
    let idx: Int32 = this.FindIndex(npcId);
    if idx >= 0 {
        return idx;
    }
    // Add new slot for the NPC
    ArrayPush(this.m_npcIds, npcId);
    ArrayPush(this.m_affinities, 0);
    ArrayPush(this.m_flatlineUsed, false);
    return ArraySize(this.m_npcIds) - 1;
}
public func GetAffinity(npcId: CName) -> Int32 {
    let idx: Int32 = this.FindIndex(npcId);
    if idx < 0 {
        return 0;
    }
    return this.m_affinities[idx];
}
public func AddAffinity(npcId: CName, delta: Int32) -> Int32 {
    let idx: Int32 = this.EnsureSlot(npcId);
    let newValue: Int32 = this.m_affinities[idx] + delta;

    if newValue > 100 {
        newValue = 100;
    } else if newValue < -100 {
        newValue = -100;
    }

    this.m_affinities[idx] = newValue;
    return newValue;
}
public func GetBondBuffId(score: Int32) -> TweakDBID {
    if score>= 75 {
        return t"BaseStatusEffect.NCRE_BondTier3Buff";
    }
    if score >= 50 {
        return t"BaseStatusEffect.NCRE_BondTier2Buff";
    }
    if score >= 25 {
        return t"BaseStatusEffect.NCRE_BondTier1Buff";
    }
    if score <= -75 {
        return t"BaseStatusEffect.NCRE_BondTier3Debuff";
    }   
    if score <= -50 {
        return t"BaseStatusEffect.NCRE_BondTier2Debuff";
    }   
    if score <= -25 {
        return t"BaseStatusEffect.NCRE_BondTier1Debuff";
    }   

    return TDBID.None();
}
public func ApplyBondBuff(player: ref<PlayerPuppet>, Score : Int32) -> Void {
    let targetBuff: TweakDBID = this.GetBondBuffId(Score);
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(player.GetGame());
    let playerId: EntityID = player.GetEntityID();

    let t1: TweakDBID = t"BaseStatusEffect.NCRE_BondTier1Buff";
    let t2: TweakDBID = t"BaseStatusEffect.NCRE_BondTier2Buff";
    let t3: TweakDBID = t"BaseStatusEffect.NCRE_BondTier3Buff";
    let d1: TweakDBID = t"BaseStatusEffect.NCRE_BondTier1Debuff";
    let d2: TweakDBID = t"BaseStatusEffect.NCRE_BondTier2Debuff";
    let d3: TweakDBID = t"BaseStatusEffect.NCRE_BondTier3Debuff";

    if t1 != targetBuff && ses.HasStatusEffect(playerId, t1) { ses.RemoveStatusEffect(playerId, t1); }
    if t2 != targetBuff && ses.HasStatusEffect(playerId, t2) { ses.RemoveStatusEffect(playerId, t2); }
    if t3 != targetBuff && ses.HasStatusEffect(playerId, t3) { ses.RemoveStatusEffect(playerId, t3); }
    if d1 != targetBuff && ses.HasStatusEffect(playerId, d1) { ses.RemoveStatusEffect(playerId, d1); }
    if d2 != targetBuff && ses.HasStatusEffect(playerId, d2) { ses.RemoveStatusEffect(playerId, d2); }
    if d3 != targetBuff && ses.HasStatusEffect(playerId, d3) { ses.RemoveStatusEffect(playerId, d3); }

    if TDBID.IsValid(targetBuff) && !ses.HasStatusEffect(playerId, targetBuff){
        ses.ApplyStatusEffect(playerId, targetBuff);
    }
}
public func ShowAffinityNotice(game: GameInstance, npcId: CName, delta: Int32, newScore: Int32) -> Void {
    let msg: SimpleScreenMessage;
    msg.isShown = true;
    msg.duration = 4.0;

    let npcName: String = NameToString(npcId);
    if delta >= 0 {
        msg.message = s"\(npcName) Affinity +\(delta) (New Score: \(newScore))";
    } else {
        msg.message = s"\(npcName) Affinity \(delta) (New Score: \(newScore))"; 
    }

    GameInstance.GetBlackboardSystem(game)
        .Get(GetAllBlackboardDefs().UI_Notifications)
        .SetVariant(GetAllBlackboardDefs().UI_Notifications.WarningMessage, ToVariant(msg));
    }
}

@addMethod(PlayerPuppet)
public func NCRE_AddAffinity(npcId: CName, delta: Int32) -> Void {
    let relSys: ref<RelationshipManager> = RelationshipManager.GetInstance(this.GetGame());
    let newScore: Int32 = relSys.AddAffinity(npcId, delta);
    relSys.ApplyBondBuff(this, newScore);
    relSys.ShowAffinityNotice(this.GetGame(), npcId, delta, newScore);
}

@wrapMethod(PlayerPuppet)
protected cb func OnStatusEffectApplied(evt: ref<ApplyStatusEffectEvent>) -> Bool {
    let result: Bool = wrappedMethod(evt);

    if evt.staticData.GetID() == t"HousingStatusEffect.Rested" {
        this.NCRE_AddAffinity(n"Judy", 5);
    }

    return result;
}