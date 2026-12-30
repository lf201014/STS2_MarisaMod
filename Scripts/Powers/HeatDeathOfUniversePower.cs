using MegaCrit.Sts2.Core.CardSelection;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Entities.Powers;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;

namespace marisamod.Scripts.Powers;

public class HeatDeathOfUniversePower : AbstractMarisaPower
{
    public override PowerType Type => PowerType.Buff;
    public override PowerStackType StackType => PowerStackType.Single;

    private Creature? _chargeRecipient;

    public void SetRecipient(Creature recipient)
    {
        _chargeRecipient = recipient;
    }

    public override async Task AfterAutoPostPlayPhaseEntered(
        PlayerChoiceContext choiceContext,
        Player player)
    {
        if (player != Owner.Player || Owner.GetPower<HeatDeathOfUniversePower>() != this)
            return;

        // Consume only this player's pending effect. A later play can create a new one.
        var recipient = _chargeRecipient;
        await PowerCmd.Remove(this);

        if (!Owner.IsAlive || recipient == null || !recipient.IsAlive)
            return;

        var selected = await CardSelectCmd.FromHand(
            choiceContext,
            player,
            new CardSelectorPrefs(SelectionScreenPrompt, 0, 99),
            null,
            this);

        var count = 0;

        foreach (var card in selected.ToArray())
        {
            if (card.Owner != player || card.Pile?.Type != PileType.Hand)
                continue;

            var result = await CardCmd.Exhaust(
                choiceContext, card);

            if (result is { success: true })
                count++;
        }

        if (count > 0 && recipient.IsAlive)
        {
            await PowerCmd.Apply<ChargeUpPower>(
                choiceContext,
                recipient,
                count,
                recipient,
                null);
        }
    }
}