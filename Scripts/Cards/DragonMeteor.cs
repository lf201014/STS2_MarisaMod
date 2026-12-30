using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.ValueProps;

namespace marisamod.Scripts.Cards
{
    public class DragonMeteor : AbstractMarisaCard
    {
        public DragonMeteor() : base(2, CardType.Attack, CardRarity.Uncommon, TargetType.AnyEnemy)
        {
        }

        //public override string PortraitPath => $"res://img/cards/DragonMeteor_p.png";

        protected override IEnumerable<DynamicVar> CanonicalVars => [
            new DamageVar(14m, ValueProp.Move),
            //new EnergyVar(2)
        ];
        protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
        {
            ArgumentNullException.ThrowIfNull(cardPlay.Target);
            await DamageCmd.Attack(DynamicVars.Damage.BaseValue).FromCard(this,cardPlay).Targeting(cardPlay.Target)
                .WithHitFx("vfx/vfx_attack_slash", null, "blunt_attack.mp3")
                .Execute(choiceContext);
            var count = Owner.PlayerCombatState!.Hand.Cards.Count(HandEnchanted);
            if ( count> 0)
            {
                //await PlayerCmd.GainEnergy(DynamicVars.Energy.IntValue, Owner);
                await PlayerCmd.GainEnergy(count, Owner);
            }
        }

        protected override void OnUpgrade()
        {
            DynamicVars.Damage.UpgradeValueBy(4m);
        }

        private static bool HandEnchanted(CardModel card)
        {
            return card.Enchantment != null;
        }
    }
}