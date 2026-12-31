using BaseLib.Utils;
using marisamod.Scripts.PatchesNModels;
using marisamod.Scripts.Powers;
using MegaCrit.Sts2.Core.Entities.Relics;
using MegaCrit.Sts2.Core.HoverTips;


namespace marisamod.Scripts.Relics;

[Pool(typeof(MarisaRelicPool))]
public class SimpleLauncher : AbstractMarisaRelic
{
    public override RelicRarity Rarity => RelicRarity.Shop;
    protected override IEnumerable<IHoverTip> ExtraHoverTips =>
    [
        HoverTipFactory.FromPower<ChargeUpPower>()
    ];
}