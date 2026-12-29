# galerkin

Use this package to turn a mesh into the sparse matrices of a finite-element model.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/galerkin", branch: "main")`
- `.product(name: "Galerkin", package: "galerkin")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Galerkin` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Galerkin

- `Galerkin` (enum)
- `Galerkin.Assembly` (struct)
- `Galerkin.Error` (enum)
- `Galerkin.Jacobian` (struct)
- `Galerkin.Jacobian.Solid` (struct)
- `Galerkin.Jacobian.Surface` (struct)
- `Galerkin.Quadrature` (struct)
- `Galerkin.Quadrature.Sample` (struct)
- `Galerkin.Reference` (enum)
- `Galerkin.Reference.Hexahedron` (enum)
- `Galerkin.Reference.Quadrilateral` (enum)
- `Galerkin.Reference.Tetrahedron` (enum)
- `Galerkin.Reference.Triangle` (enum)
- `Galerkin.Rotation` (struct)
- `Galerkin.Shape` (struct)
- `Galerkin.Unknowns` (struct)
