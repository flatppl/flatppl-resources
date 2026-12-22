# FlatPPL postcards

Each postcard pairs a historical observation with a FlatPPL model. The QR code encodes the model and its data.

## Build and print

Run `make -C postcards` from the repository root with Typst 0.15.1 and Make.
The two-page files appear in `build/postcards/`. Each file includes its model as an attachment.

- Use the A6 files for individual cards.
- Use the `-bleed` files for a print shop that requires 3 mm bleed.
- Print the `-a4` sheets double-sided at 100%. Flip on the long edge and cut at the marks on the front.
  The scale below the cards should measure 50 mm.

Príncipe and Arecibo share a sheet. The Mount Wilson and Earth Orbit sheets each contain two copies of one card.

## Models and estimates

The [FlatPPL examples](https://github.com/flatppl/flatppl-examples) use the [MIT license](../cheatsheets/examples/LICENSE.txt).
The cards give small Bayesian fits to the published data. The papers describe the full analyses.

| Card | Saved model | Upstream revision |
| --- | --- | --- |
| Príncipe | [Light deflection](models/principe.flatppl) | [937d6df](https://github.com/flatppl/flatppl-examples/blob/937d6df90c166edb0b024b2115adbf364fc29027/physics/historical/Sobral-Principe-Eclipse/light-deflection.flatppl) |
| Mount Wilson | [Galaxy expansion](models/hubble.flatppl) | [aa406d3](https://github.com/flatppl/flatppl-examples/blob/aa406d3866ead0749aef0f416849fc1966d11145/physics/historical/Mount-Wilson/galaxy-expansion.flatppl) |
| Arecibo | [Orbital decay](models/arecibo.flatppl) | [937d6df](https://github.com/flatppl/flatppl-examples/blob/937d6df90c166edb0b024b2115adbf364fc29027/physics/historical/Arecibo-Hulse-Taylor/orbital-decay.flatppl) |
| Earth Orbit | [COBE/FIRAS spectrum](models/cobe.flatppl) | [e13de2b](https://github.com/flatppl/flatppl-examples/blob/e13de2bcb501c2bc3f8ebf2e443fa9121fb88486/physics/historical/COBE-FIRAS/blackbody-spectrum.flatppl) |

Príncipe and Sobral use probable error. The shaded interval extends equally on either side of the posterior median and contains half the probability.
Taylor and Weisberg quoted twice the formal standard error. The Arecibo card pairs it with twice the posterior standard deviation.
COBE uses one standard deviation including the 6 mK Galactic mask uncertainty.
Hubble did not define the quoted ±50. Only the FlatPPL fit on that card has a 1σ label.

## Edit the cards

Edit the copy and citations in [cards.json](cards.json), the illustrations in [art](art), and the charts in [plots.typ](plots.typ).
[figures/fit.py](figures/fit.py) uses NumPy and SciPy to regenerate the plotted data and report the values for [back.typ](back.typ). The normal build reads the saved CSV files.

The [QR files](qr) pair the Playground share URL with the rows of its compact QR code. Each dark module is a `1`.
When changing a model, update both from the same source with the Playground share encoder. Keep the notebook query `?embed=notebook&edit=1` before the fragment and select `Pi_post`.
