# ISPD 2027 timing-aware sizing and placement

Five designs have completed the public evaluator on commit `91300f7649450af7b1421ab98bf2f013236aa59a`. CoralNPU is running on that same revision. The previous six-design release remains available on main.

| Design | Previous Facet | Organizer resizer | New entrant | Legality |
| --- | ---: | ---: | ---: | --- |
| aes | -0.1904 | 0.5913 | [0.4787](results/timing-dec3/aes/score.json) | [Passed](results/timing-dec3/aes/legality.json) |
| aes-scan | -5.0817 | -0.2581 | [0.5568](results/timing-dec3/aes-scan/score.json) | [Passed](results/timing-dec3/aes-scan/legality.json) |
| jpeg | -1.2080 | 0.7735 | [0.5200](results/timing-dec3/jpeg/score.json) | [Passed](results/timing-dec3/jpeg/legality.json) |
| jpeg-scan | -12.8163 | 0.6952 | [0.5354](results/timing-dec3/jpeg-scan/score.json) | [Passed](results/timing-dec3/jpeg-scan/legality.json) |
| nyuzi | -247.3694 | -6.0508 | [1.0303](results/timing-dec3/nyuzi/score.json) | [Passed](results/timing-dec3/nyuzi/legality.json) |

The entrant reads multi-corner timing paths, maps logical pins to physical objects and reserves legal row sites for delay cells. Three native libraries rebuilt byte for byte from the current Facet 1.3.0 source. The organizer decides rankings and prizes. [Compiler verification](results/timing-dec3/kernels.json) ? [Four-design job](https://huggingface.co/jobs/brownzachlee/6b11d005eac0109646aca440) ? [Nyuzi job](https://huggingface.co/jobs/brownzachlee/6b11d3e49a452457e1862975) ? [CoralNPU job](https://huggingface.co/jobs/brownzachlee/6b11d322eac0109646aca69d)

Platform initialization follows the [organizer contest resources](https://github.com/ABKGroup/ISPD27-Contest). The repository includes their [BSD license](ORGANIZER-LICENSE.txt).
