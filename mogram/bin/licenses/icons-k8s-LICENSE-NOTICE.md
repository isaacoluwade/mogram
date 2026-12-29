# Kubernetes icons

These icons are the Kubernetes Icons Set by the Kubernetes community, from
https://github.com/kubernetes/community/tree/master/icons, at commit b0e9e677be6c9b178368d57b86e9f548fcbd575f.

## Licence

The project's README says:

> The Kubernetes Icons Set is licensed under a choice of either Apache-2.0 or CC-BY-4.0
> (Creative Commons Attribution 4.0 International). The Kubernetes logo is a registered trademark
> of The Linux Foundation, and use of it as a trademark is subject to The Linux Foundation's
> Trademark Usage Guidelines at https://www.linuxfoundation.org/trademark-usage/.

mogram uses the icons under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).

**Changes made**: Inkscape metadata, editor attributes and unused ids are removed, inline styles
become plain attributes, the ids that remain are prefixed with the icon's slug, and the files are
renamed after the Kubernetes kinds (`pod.svg`, `configmap.svg`). The artwork is unchanged.
Control plane and node components exist only in the labelled versions, which are used as they are.

The Kubernetes logo itself is in the tool logos (`tool/kubernetes`), not here.

## In mogram

- These icons appear only inside architecture diagrams, each with the part's name beside it.
- Icons are never rotated, flipped, stretched or otherwise distorted: their shapes are drawn as published.
- The 13 icons drawn in several colours keep them. On a part drawn in its category's colour (any
  part not marked `external`), the 26 single-colour icons take that colour, with their white
  details in the tile's colour; on an external part they are drawn as published.
- They never represent mogram itself.

## Trademarks

Kubernetes is a registered trademark of The Linux Foundation. It is used here only to identify
Kubernetes and its resources in diagrams.
