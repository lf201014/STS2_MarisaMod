using MegaCrit.Sts2.Core.CardSelection;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.ValueProps;

namespace marisamod.Scripts.Cards;

public class OpticalCamouflage:AbstractMarisaCard
{
    public OpticalCamouflage(): base(1, CardType.Skill, CardRarity.Uncommon, TargetType.Self)
    {
    }
    public override bool GainsBlock => true;
    protected override IEnumerable<DynamicVar> CanonicalVars => [
        new BlockVar(5,ValueProp.Move)
    ];
    protected override void OnUpgrade()
    {
        DynamicVars.Block.UpgradeValueBy(3);
    }
    
    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        await base.OnPlay(choiceContext, cardPlay);
        await CreatureCmd.GainBlock(Owner.Creature, DynamicVars.Block, cardPlay);
        var cards = PileType.Discard.GetPile(Owner).Cards
            .Where(card => !card.EnergyCost.CostsX &&
                           card.EnergyCost.GetWithModifiers(CostModifiers.All) == 0)
            .ToList();
        if ( cards.Count > 0)
        {
            var prefs = new CardSelectorPrefs(SelectionScreenPrompt, 1);
            var cardModel =
                (await CardSelectCmd.FromSimpleGrid(choiceContext, cards, Owner, prefs)).FirstOrDefault();
            if (cardModel != null)
                await CardPileCmd.Add(cardModel, PileType.Hand);
        }
    }
}