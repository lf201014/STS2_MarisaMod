using marisamod.Scenes.Vfx.HitVfx;
using marisamod.Scenes.Vfx.SparkProjectile;
using marisamod.Scripts.PatchesNModels;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.ValueProps;
using marisamod.Scripts.Powers;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Helpers;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Nodes.Rooms;

namespace marisamod.Scripts.Cards
{
    public class ChargeUpSpray : AbstractMarisaCard
    {
        public ChargeUpSpray() : base(1, CardType.Attack, CardRarity.Uncommon, TargetType.AnyEnemy)
        {
        }

        //public override string PortraitPath => $"res://img/cards/ChargeUpSpray_p.png";
        protected override HashSet<CardTag> CanonicalTags => [MarisaCardTags.Spark];

        protected override IEnumerable<DynamicVar> CanonicalVars => [
            new DamageVar(9m, ValueProp.Move),
            new EnergyVar(1)
            ];
        
        protected override IEnumerable<IHoverTip> ExtraHoverTips => [
            HoverTipFactory.FromPower<ChargeUpPower>()
        ];

        protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
        {
            ArgumentNullException.ThrowIfNull(cardPlay.Target);
            await DamageCmd.Attack(DynamicVars.Damage.BaseValue).FromCard(this,cardPlay).Targeting(cardPlay.Target)
                //.WithHitFx("vfx/vfx_attack_lightning")
                .WithHitVfxNode((Creature t) => SparkHitVfx.Create(NCombatRoom.Instance?.GetCreatureNode(t)!,"BurstSpark"))
                .BeforeDamage(async delegate
                {
                    var vfx = VfxSparkProjectile.Create(this, new(0.4f, 0.8f, 0.8f, 1.0f),
                        NCombatRoom.Instance?.GetCreatureNode(cardPlay.Target)!);
                    NCombatRoom.Instance?.CombatVfxContainer.AddChildSafely(vfx);
                    await Cmd.Wait(vfx.VfxTime);
                })
                .Execute(choiceContext);
            if (Owner.Creature.HasPower<ChargeUpPower>() && Owner.Creature.GetPower<ChargeUpPower>()!.CalculateMult() > 1)
            {
                await CardPileCmd.Draw(choiceContext, 2, Owner);
                await PlayerCmd.GainEnergy(DynamicVars.Energy.IntValue, Owner);
            }
        }

        protected override void OnUpgrade()
        {
            DynamicVars.Damage.UpgradeValueBy(4m);
        }
    }
}