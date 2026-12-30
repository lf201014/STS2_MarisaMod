using MegaCrit.Sts2.Core.Entities.Creatures;

namespace marisamod.Scripts.Compatible;

public interface IMarisaAfterDeathCompatible
{
    Task HandleDeath(
        Creature creature,
        bool wasRemovalPrevented);
}