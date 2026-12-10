# Gilani Farmhouse — first 3D asset

This is the first procedural 3D asset for the Dehkadeh Sabz vertical slice.

- Format: GLB (glTF 2.0 binary), importable into Unity.
- Style target: stylized realism, natural timber / lime plaster / weathered terracotta.
- Coordinate convention: Y up; front porch faces -Z.
- Geometry: separate named mesh parts for the facade, roof, porch, door, windows, railing and small details.
- Intended use: prototype and art-direction validation, not final production art.

## Generate locally

```bash
python -m pip install trimesh numpy
python tools/3d/generate_gilani_farmhouse.py gilani_farmhouse.glb
```

A GitHub Actions workflow also generates the GLB and publishes it as a downloadable workflow artifact.

## Important limitations

This is a hand-built procedural low/mid-poly blockout with material colors, not a sculpted photoreal asset. It has no baked texture maps, interior, collision setup, or LODs yet. Those are follow-up production steps after the visual direction is approved.
