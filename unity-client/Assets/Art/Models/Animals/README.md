# Animal model assets

The first procedural animal pack contains:
- `cow.glb` — stylized-realistic dairy cow, forward axis +X.
- `chicken.glb` — stylized-realistic farm hen, forward axis +X.

Generate both files locally:
```bash
python -m pip install trimesh numpy
python tools/3d/generate_animals.py --output unity-client/Assets/Art/Models/Animals
```

The generated GLB files use separate named mesh parts and PBR base materials. These are first-pass, low-detail blockout assets: they still need a proper sculpt/retopology pass, UV texture painting, rigging, animation clips, and mobile LODs before production use. They are suitable for checking scale, silhouette, and the art direction in Unity, not yet final character-quality assets.
