using MegaCrit.Sts2.Core.Combat;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Entities.Relics;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Localization.DynamicVars;

namespace marisamod.Scripts.Relics
{
    public class HandmadeGrimoire : AbstractMarisaRelic
    {
        public override RelicRarity Rarity => RelicRarity.Uncommon;

        protected override IEnumerable<DynamicVar> CanonicalVars => [
            new CardsVar(1),
            new EnergyVar(1),
            new DynamicVar("Div",15)
        ];

        private int Bonus => Owner.Deck.Cards.Count / DynamicVars["Div"].IntValue;

        public override decimal ModifyHandDraw(Player player, decimal count)
        {
            if (player != Owner || Owner.PlayerCombatState!.TurnNumber > 1)
                return count;

            return count + Bonus * DynamicVars.Cards.BaseValue;
        }

        public override async Task AfterSideTurnStart(CombatSide side, IReadOnlyList<Creature> participants, ICombatState combatState)
        {
            if (!participants.Contains(Owner.Creature) || Owner.PlayerCombatState!.TurnNumber > 1)
                return;

            var bonus = Bonus;
            if (bonus > 0)
            {
                Flash();
                await PlayerCmd.GainEnergy(bonus * DynamicVars.Energy.BaseValue, Owner);
            }
        }
    }
}
