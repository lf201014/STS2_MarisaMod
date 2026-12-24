using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Entities.Powers;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Helpers;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Powers;
using MegaCrit.Sts2.Core.Nodes.GodotExtensions;
using MegaCrit.Sts2.Core.Nodes.Vfx.Forms;

namespace marisamod.Scripts.Powers;

public class WalpurgisnachtPower : AbstractMarisaPower
{
    public override PowerType Type => PowerType.Buff;
    public override PowerStackType StackType => PowerStackType.Counter;

    // public override async Task AfterPlayerTurnStart(PlayerChoiceContext choiceContext, Player player)
    // {
    //     if (player != Owner.Player)
    //         return;
    //
    //     var enchant = ModelDb.Enchantment<StarlitEnchantment>().ToMutable();
    //     var cards = player.PlayerCombatState!.Hand.Cards.Where(x => enchant.CanEnchant(x)).ToList();
    //     if (cards.Count > Amount)
    //     {
    //         cards = cards.TakeRandom(Amount, Owner.Player.RunState.Rng.CombatCardSelection).ToList();
    //     }
    //
    //     foreach (var card in cards)
    //     {
    //         Flash();
    //         MarisaCharacter.Enchant(enchant, card);
    //         await Cmd.Wait(0.2f);
    //         enchant = ModelDb.Enchantment<StarlitEnchantment>().ToMutable();
    //     }
    // }

    public override async Task AfterCardPlayed(PlayerChoiceContext context, CardPlay cardPlay)
    {
        if (cardPlay.Card.Owner == Owner.Player && cardPlay.Card.Enchantment != null)
        {
            await PowerCmd.Apply<EnergyNextTurnPower>(context, Owner, Amount, Owner, null);
        }
    }
    
    private WalpurgisFormVfx? _vfx;
    private WalpurgisFormVfx? Vfx
    {
        get
        {
            if (_vfx == null)
            {
                return _vfx;
            }
            if (!_vfx.IsValid())
            {
                return null;
            }
            return _vfx;
        }
        set
        {
            AssertMutable();
            _vfx = value;
        }
    }

    public override Task AfterApplied(Creature? applier, CardModel? cardSource)
    {
        Vfx = WalpurgisFormVfx.Create(base.Owner);
        return Task.CompletedTask;
    }

    public override Task AfterRemoved(Creature oldOwner)
    {
        Vfx?.QueueFreeSafely();
        Vfx = null;
        return Task.CompletedTask;
    }
}