using Godot;
using MegaCrit.Sts2.Core.Entities.Creatures;

namespace marisamod.Scenes.Vfx.FinalSpark;

public partial class VfxFinalSpark : SparkBeamVfx
{
    private const string ScenePath =
        "res://Scenes/Vfx/FinalSpark/VfxFinalSpark.tscn";

    protected override float StarFadeEnd => 2f;

    public static VfxFinalSpark? Create(
        Creature owner,
        Creature target) =>
        Spawn<VfxFinalSpark>(ScenePath, owner, target);

    public static VfxFinalSpark? Create(
        Vector2 start,
        Vector2 target) =>
        Spawn<VfxFinalSpark>(ScenePath, start, target);
    public void EnableRainbowParticles()
    {
        var process =
            (ShaderMaterial)Particles.ProcessMaterial;

        process.SetShaderParameter("rainbow_particles", true);
    }
}