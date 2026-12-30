using marisamod.Scripts.Powers;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.HoverTips;

namespace marisamod.Scripts.Cards;

public class HeatDeathOfUniverse : AbstractMarisaCard
{
    public HeatDeathOfUniverse() : base(1, CardType.Skill, CardRarity.Rare, TargetType.AllAllies)
    {
    }
    protected override IEnumerable<IHoverTip> ExtraHoverTips =>
    [
        HoverTipFactory.FromPower<ChargeUpPower>()
    ];
    public override CardMultiplayerConstraint MultiplayerConstraint => CardMultiplayerConstraint.MultiplayerOnly;

    public override IEnumerable<CardKeyword> CanonicalKeywords => [CardKeyword.Exhaust];

    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        var teammates = CombatState!.GetTeammatesOf(Owner.Creature)
            .Where(c => c is { IsAlive: true, IsPlayer: true })
            .ToArray();

        foreach (var creature in teammates)
        {
            var power = creature.GetPower<HeatDeathOfUniversePower>()
                ?? await PowerCmd.Apply<HeatDeathOfUniversePower>(
                    choiceContext, creature, 1, Owner.Creature, this);

            power?.SetRecipient(Owner.Creature);
        }
    }

    protected override void OnUpgrade()
    {
        RemoveKeyword(CardKeyword.Exhaust);
    }
}