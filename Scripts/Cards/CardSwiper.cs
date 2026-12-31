using Godot;
using marisamod.Scripts.PatchesNModels;
using marisamod.Scripts.Powers;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Context;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Extensions;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Helpers;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Logging;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Enchantments;
using MegaCrit.Sts2.Core.Models.Monsters;
using MegaCrit.Sts2.Core.Models.Powers;
using MegaCrit.Sts2.Core.Nodes.Cards;
using MegaCrit.Sts2.Core.Nodes.Combat;
using MegaCrit.Sts2.Core.Nodes.CommonUi;
using MegaCrit.Sts2.Core.Nodes.Rooms;

namespace marisamod.Scripts.Cards;

public class CardSwiper : AbstractMarisaCard
{
    public CardSwiper() : base(1, CardType.Power, CardRarity.Rare, TargetType.AllAllies)
    {
    }
    public override bool CanBeGeneratedInCombat => false;
    // Match ThievingHopper: only Imbued moves a card to the last priority group.
    private static readonly Func<CardModel, bool>[] StealPriorities =
    [
        c => c.Enchantment is not Imbued && c.Rarity == CardRarity.Uncommon,
        c => c.Enchantment is not Imbued && c.Rarity is (CardRarity.Common or CardRarity.Rare or CardRarity.Event),
        c => c.Enchantment is not Imbued && c.Rarity == CardRarity.Basic,
        c => c.Rarity == CardRarity.Ancient || c.Enchantment is Imbued
    ];

    public override CardMultiplayerConstraint MultiplayerConstraint => CardMultiplayerConstraint.MultiplayerOnly;
    public override IEnumerable<CardKeyword> CanonicalKeywords => base.CanonicalKeywords.Concat([
        //CardKeyword.Exhaust,
        MarisaCardKeyWords.Steal,
    ]);
    protected override void OnUpgrade()
    {
        EnergyCost.UpgradeBy(-1);
    }
    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay cardPlay)
    {
        var players = CombatState!.GetTeammatesOf(Owner.Creature)
            .Where(c => c is { IsAlive: true, IsPlayer: true } && c != Owner.Creature);
        List<CardModel> stolenCard = [];
        foreach (var player in players)
        {
            var cardToSteal = GetCard(player.Player!);
            if (cardToSteal == null) continue;
            await CardPileCmd.RemoveFromCombat(cardToSteal);
            CardModel copy = GetCardClone(cardToSteal);
            stolenCard.Add(copy);
            if (player.HasPower<SwipedCardPower>())
            {
                var pow = player.GetPower<SwipedCardPower>()!;
                await pow.Steal(cardToSteal);
            }
            else
            {
                var pow = (SwipedCardPower)ModelDb.Power<SwipedCardPower>().ToMutable();
                await pow.Steal(cardToSteal);
                await PowerCmd.Apply(new ThrowingPlayerChoiceContext(), pow, player, 1M, Owner.Creature, this);
            }
        }
        await Cmd.Wait(0.2f);
        await CardPileCmd.Add(stolenCard, PileType.Hand);
        CardCmd.Preview(stolenCard);
    }

    private CardModel? GetCard(Player target)
    {
        // Unlike ThievingHopper, only search the draw pile. Filter before the fallback too.
        var candidates = CardPile.GetCards(target, PileType.Draw)
            .Where(c => c.DeckVersion != null && c.Rarity != CardRarity.Quest)
            .ToList();
        if (candidates.Count == 0) return null;

        foreach (var predicate in StealPriorities)
        {
            var group = candidates.Where(predicate).ToList();
            if (group.Count > 0)
                return Owner.RunState.Rng.CombatCardSelection.NextItem(group);
        }
        return Owner.RunState.Rng.CombatCardSelection.NextItem(candidates);
    }

    private CardModel GetCardClone(CardModel card)
    {
        CardModel copy = CombatState!.CreateCard(ModelDb.GetById<CardModel>(card.Id),Owner);
        if (card.Enchantment != null && copy.Enchantment == null)
        {
            var zaEnchantment = ModelDb.GetById<EnchantmentModel>(card.Enchantment.Id).ToMutable();
            CardCmd.Enchant(zaEnchantment, copy, card.Enchantment.Amount);
        }
        copy.DynamicVars.Clone(card);
        return copy;
    }
}