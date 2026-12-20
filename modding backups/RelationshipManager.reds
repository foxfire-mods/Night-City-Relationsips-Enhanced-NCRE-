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
}