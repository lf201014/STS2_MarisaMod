using marisamod.Scripts.Powers;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Models.Powers;

namespace marisamod.Scripts.Cards
{
    public class SuperNova : AbstractMarisaCard
    {
        public SuperNova() : base(2, CardType.Power, CardRarity.Rare, TargetType.Self)
        {
        }
        protected override IEnumerable<IHoverTip> ExtraHoverTips =>
        [
            HoverTipFactory.FromCard<Burn>(),
            HoverTipFactory.FromPower<StrengthPower>()
        ];
        protected override IEnumerable<DynamicVar> CanonicalVars =>
        [
            new DynamicVar("Power", 1)
        ];

        protected override void OnUpgrade()
        {
            DynamicVars["Power"].UpgradeValueBy(1);
        }

        protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
        {
            await PowerCmd.Apply<SuperNovaPower>(choiceContext, Owner.Creature, DynamicVars["Power"].IntValue, Owner.Creature, this);
        }
    }
}