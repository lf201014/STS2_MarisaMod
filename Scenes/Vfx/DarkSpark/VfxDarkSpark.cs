using Godot;
using MegaCrit.Sts2.Core.Entities.Creatures;

namespace marisamod.Scenes.Vfx.DarkSpark;

public partial class VfxDarkSpark : SparkBeamVfx
{
    private const string ScenePath =
        "res://Scenes/Vfx/DarkSpark/VfxDarkSpark.tscn";

    protected override float StarFadeEnd => 0.5f;

    public static VfxDarkSpark? Create(
        Creature owner,
        Creature target) =>
        Spawn<VfxDarkSpark>(ScenePath, owner, target);

    public static VfxDarkSpark? Create(
        Vector2 start,
        Vector2 target) =>
        Spawn<VfxDarkSpark>(ScenePath, start, target);
}