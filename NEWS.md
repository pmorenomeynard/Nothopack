# Nothopack 2.0.0

## Compatibility

- Updated the package for compatibility with R 4.3, where scalar logical operators now fail when checks return vectors longer than one element.

## Bug fixes

- Fixed `height_param()` so missing-value validation works when `DBH` is a vector, as occurs during tree-level and plot-level simulations.
- Fixed `input_module()` so stand-level validation handles `N` and `BA` as species-level vectors.

## Validation

- Added `scripts/validate_nothopack_2.R` as a manual validation script covering stand-level simulation, tree/plot simulation, individual annual DBH increment models, and compatibility methods `PY` and `PG`.
- Validated `thin_module()` manually for stand-level thinning and tree-level thinning under R 4.3.1.