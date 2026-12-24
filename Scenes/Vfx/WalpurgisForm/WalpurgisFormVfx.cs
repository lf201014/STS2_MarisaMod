using Godot;
using System;
using MegaCrit.Sts2.Core.Bindings.MegaSpine;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Models.Powers;
using MegaCrit.Sts2.Core.Nodes.Combat;
using MegaCrit.Sts2.Core.Nodes.Rooms;
using MegaCrit.Sts2.Core.Nodes.Vfx.Forms;
using MegaCrit.Sts2.Core.TestSupport;

public partial class WalpurgisFormVfx : NFormVfx
{
    public const string ScenePath = "res://Scenes/Vfx/WalpurgisForm/WalpurgisFormVfx.tscn";

    private Node2D? _effectCenter;
    public Node2D EffectCenter => _effectCenter ??= GetNode<Node2D>("EffectCenter");
    private string _boneName = "spine0";

    private MegaSprite? _spineSprite;

    protected override void SetSpineSprite(
        MegaSprite spineSprite,
        Node2D sourceNode)
    {
        if (spineSprite.GetSkeleton()?.FindBone(_boneName) != null)
        {
            _spineSprite = spineSprite;
        }
    }
    public static WalpurgisFormVfx? Create(Creature target)
    {
        if (TestMode.IsOn)
        {
            return null;
        }
        var creatureNode = NCombatRoom.Instance?.GetCreatureNode(target);
        if (creatureNode?.Visuals.FormVfxHolder == null)
        {
            return null;
        }
        //WalpurgisFormVfx nEchoFormVfx = PreloadManager.Cache.GetScene(_scenePath).Instantiate<WalpurgisFormVfx>(PackedScene.GenEditState.Disabled);
        var instance = GD.Load<PackedScene>(ScenePath)
            .Instantiate<WalpurgisFormVfx>();
        if (target.Player != null) instance.Initialize(target.Player);
        creatureNode.Visuals.AddFormVfx(instance);
        instance.Glow1Shader.SetShaderParameter("progress", 0f);
        instance.Glow2Shader.SetShaderParameter("progress", 0f);
        instance.UpdateShader();
        return instance;
    }
    private double _shaderUpdateTimer;
    private double _shaderUnfoldTimer;

    private const double ShaderUnfoldTime = 1.5;
    private const double ShaderUpdateInterval = 0.2;

    public override void _Process(double delta)
    {
        if (_spineSprite != null)
        {
            var transform =
                _spineSprite.GetGlobalBoneTransform(_boneName);

            if (transform.HasValue)
            {
                EffectCenter.GlobalPosition =
                    transform.Value.Origin;
            }
        }

        if (_shaderUnfoldTimer < ShaderUnfoldTime)
        {
            _shaderUnfoldTimer += delta;

            float progress = (float)Math.Min(
                1.0, _shaderUnfoldTimer / ShaderUnfoldTime);

            Glow1Shader.SetShaderParameter("progress", progress);
            Glow2Shader.SetShaderParameter("progress", progress);
        }

        _shaderUpdateTimer += delta;

        if (_shaderUpdateTimer >= ShaderUpdateInterval)
        {
            _shaderUpdateTimer %= ShaderUpdateInterval;
            UpdateShader();
        }
    }
    private void UpdateShader()
    {
        var count = _owner?.Creature
            .GetPowerAmount<EnergyNextTurnPower>() ?? 0;
        float powerRatio = Mathf.Min(1.0f, count / 20.0f);
        Glow2Shader.SetShaderParameter("powerRatio", powerRatio);
    }
    
    private ShaderMaterial? _glow1Shader;
    private ShaderMaterial Glow1Shader => _glow1Shader  ??= (ShaderMaterial)(GetNode<Sprite2D>("EffectCenter/Glow").Material);
    
    private ShaderMaterial? _glow2Shader;
    private ShaderMaterial Glow2Shader => _glow2Shader  ??= (ShaderMaterial)(GetNode<Sprite2D>("EffectCenter/Glow2").Material);
}
