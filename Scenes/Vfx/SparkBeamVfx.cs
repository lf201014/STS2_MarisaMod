using System;
using Godot;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Helpers;
using MegaCrit.Sts2.Core.Nodes;
using MegaCrit.Sts2.Core.Nodes.Rooms;
using MegaCrit.Sts2.Core.Nodes.Vfx.Utilities;
using MegaCrit.Sts2.Core.TestSupport;

namespace marisamod.Scenes.Vfx;

public abstract partial class SparkBeamVfx : Node2D
{
    private const double FlareTime = 0.35;
    private const double BeamTime = 0.5;
    private const double FadeTime = 0.2;

    private const double FadeStart = FlareTime + BeamTime;
    private const double Duration = FadeStart + FadeTime;

    public static float VfxTime => (float)Duration;

    private double _elapsed;

    #region Child Nodes and Materials

    private ShaderMaterial? _beam;
    private ShaderMaterial? _star;

    private ShaderMaterial Beam => _beam ??=
        (ShaderMaterial)GetNode<MeshInstance2D>("beam").Material;

    private ShaderMaterial Star => _star ??=
        (ShaderMaterial)GetNode<Sprite2D>("star").Material;
    private GpuParticles2D? _particles;
    protected GpuParticles2D Particles =>
        _particles ??= GetNode<GpuParticles2D>("GPUParticles2D");
    #endregion

    protected abstract float StarFadeEnd { get; }

    #region Animation

    public override void _Ready()
    {
        _elapsed = 0;

        Star.SetShaderParameter("released", false);
        Particles.Restart();
        SetProgress(0f, 0f);
    }

    public override void _Process(double delta)
    {
        double previous = _elapsed;
        _elapsed = Math.Min(_elapsed + delta, Duration);

        // 进入发射阶段时震屏一次
        if (previous < FlareTime && _elapsed >= FlareTime)
        {
            Star.SetShaderParameter("released", true);

            NGame.Instance?.ScreenShake(
                ShakeStrength.Medium,
                ShakeDuration.Normal);
        }
        if (_elapsed < FlareTime)
        {
            // 蓄力阶段
            Star.SetShaderParameter(
                "progress",
                (float)(_elapsed / FlareTime));
        }
        else if (_elapsed < FadeStart)
        {
            // 发射阶段
            float t = (float)(
                (_elapsed - FlareTime) / BeamTime);

            SetProgress(
                1f,
                Mathf.Min(1f, 4f * t));
        }
        else
        {
            float t = (float)(
                (_elapsed - FadeStart) / FadeTime);

            SetProgress(
                Mathf.Lerp(1f, StarFadeEnd, t),
                1f - t);

            if (_elapsed >= Duration)
                this.QueueFreeSafely();
        }
    }

    private void SetProgress(float star, float beam)
    {
        Star.SetShaderParameter("progress", star);
        Beam.SetShaderParameter("progress", beam);
    }

    #endregion

    #region Visual Parameters

    public void SetRainbowRatio(float ratio) =>
        Beam.SetShaderParameter("rainbow_ratio", ratio);

    public void ApplySize(float size)
    {
        Star.SetShaderParameter("size", size);
        Beam.SetShaderParameter("size", size);
    }

    public void ApplySizeFromDamage(
        int damage,
        int baseDamage = 40)
    {
        if (baseDamage <= 1)
            baseDamage = 30;

        float scale =
            Mathf.Log(Math.Max(1, damage)) /
            Mathf.Log(baseDamage);

        ApplySize(Mathf.Clamp(scale, 0.5f, 2f));
    }

    #endregion

    #region Creation

    protected static T? Spawn<T>(
        string path,
        Creature owner,
        Creature target)
        where T : SparkBeamVfx
    {
        if (TestMode.IsOn)
            return null;

        var room = NCombatRoom.Instance;
        var from = room?.GetCreatureNode(owner);
        var to = room?.GetCreatureNode(target);

        if (from == null || to == null)
            return null;

        return Spawn<T>(
            path,
            from.VfxSpawnPosition,
            to.VfxSpawnPosition);
    }

    protected static T? Spawn<T>(
        string path,
        Vector2 start,
        Vector2 target)
        where T : SparkBeamVfx
    {
        if (TestMode.IsOn)
            return null;

        var vfx = GD.Load<PackedScene>(path)
            .Instantiate<T>();

        vfx.Position = start;
        vfx.Rotation = (target - start).Angle();

        return vfx;
    }

    #endregion
}