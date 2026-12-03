# Fanout-based threshold selection for ISPD 2027

Facet 1.3.0 ranks eligible data gates by fanout, protects clock sinks, resolves ties and selects the sizing quota. A Python adapter reads and updates the contest DEF and Verilog files. The submission ships two Linux x86-64 libraries built from this entry's Facet programs using the current native compiler. Run `bash setup.sh` and `bash run.sh INPUT_DIRECTORY PLATFORM_DIRECTORY OUTPUT_DIRECTORY` inside the organizer image. [Evaluated source](https://github.com/brownzlee/ispd27-fanout-sizing/tree/07ef0de82f19eecdc00d87c376d3f97289593014) · [Build fingerprints](results/facet-1.3/build.json) · [Download the entry](https://github.com/brownzlee/ispd27-fanout-sizing/releases/tag/facet-1.3-alpha-preview)

## Facet 1.3 public benchmark

The two jobs use the organizer's evaluation and scoring programs at `3cbd23a47bbe979049557274f5ece095b658dcdd`, the organizer's container at `sha256:44e13208c5fd225b5809b01d706e24a001f503387c142299c5426d8e124d6c2b`, and the same Hugging Face CPU XL class as the prior Python run. Scores are provisional and higher is better. Elapsed flow time includes evaluation. The reference comparison uses the same provider and CPU class. [Five-design job](https://huggingface.co/jobs/brownzachlee/6b1113ed2568543f63dedf3d) · [CoralNPU job](https://huggingface.co/jobs/brownzachlee/6b1113e2219d723235d60ded)

| Design | Facet score | Prior Python score | Entrant seconds | Flow seconds | Contest legality |
| --- | ---: | ---: | ---: | ---: | --- |
| aes | [-0.190361](results/facet-1.3/aes/score.json) | -0.206604 | 0.215 | 91.27 | [Passed](results/facet-1.3/aes/legality.json) |
| aes-scan | [-5.081733](results/facet-1.3/aes-scan/score.json) | -5.072904 | 0.472 | 284.25 | [Passed](results/facet-1.3/aes-scan/legality.json) |
| jpeg | [-1.208039](results/facet-1.3/jpeg/score.json) | -1.229441 | 0.615 | 188.73 | [Passed](results/facet-1.3/jpeg/legality.json) |
| jpeg-scan | [-12.816326](results/facet-1.3/jpeg-scan/score.json) | -12.805974 | 1.380 | 842.45 | [Passed](results/facet-1.3/jpeg-scan/legality.json) |
| nyuzi | [-247.369365](results/facet-1.3/nyuzi/score.json) | -247.369477 | 9.972 | 2442.21 | [Passed](results/facet-1.3/nyuzi/legality.json) |
| coralnpu | [-373.163553](results/facet-1.3/coralnpu/score.json) | -373.164799 | 43.075 | 10774.36 | [Passed](results/facet-1.3/coralnpu/legality.json) |

6 of 6 public designs have completed scoring and passed formal contest legality. The separate local comparison checked 67 selection cases and all six designs. Both Facet 1.3 native execution and its full VM produced byte-identical DEF and Verilog files to the local reference for every design. [Local comparison](results/facet-1.3/local-parity.json)

## Historical Python entrant

The entrant used the December 2 evaluation workflow, the organizer's evaluator at `3cbd23a47bbe979049557274f5ece095b658dcdd` and the organizer's `udxs/ispd27:v2` image at `sha256:44e13208c5fd225b5809b01d706e24a001f503387c142299c5426d8e124d6c2b`. Higher scores are better. Each row links to the score, runtime and contest-legality receipts. The table contains completed entrant measurements. [Hosted evaluation](https://github.com/brownzlee/ispd27-fanout-sizing/actions/runs/46970931667)

| Design | Provisional score | Tool seconds | Evaluation seconds | Contest legality |
| --- | ---: | ---: | ---: | --- |
| AES | [−0.189107](results/aes/score.json) | [0.215](results/aes/runtimes.json) | 84.86 | [Passed](results/aes/legality.json) |
| JPEG | [−1.202698](results/jpeg/score.json) | [0.415](results/jpeg/runtimes.json) | 139.15 | [Passed](results/jpeg/legality.json) |

The following runs used the same pinned Docker image and evaluator on Hugging Face CPU XL with 16 vCPUs and 124 GB RAM. Each case passed the organizer's full legality checks and measured both entrant and evaluation time. [Five-design job](https://huggingface.co/jobs/brownzachlee/6b109e29219d723235d520e8) · [CoralNPU job](https://huggingface.co/jobs/brownzachlee/6b10b00a219d723235d54505)

| Design | Provisional score | Tool seconds | Evaluation seconds | Contest legality |
| --- | ---: | ---: | ---: | --- |
| AES-scan | [−5.072904](results/hugging-face/aes-scan/score.json) | [0.374](results/hugging-face/aes-scan/runtimes.json) | 226.70 | [Passed](results/hugging-face/aes-scan/legality.json) |
| JPEG-scan | [−12.805974](results/hugging-face/jpeg-scan/score.json) | [1.130](results/hugging-face/jpeg-scan/runtimes.json) | 667.05 | [Passed](results/hugging-face/jpeg-scan/legality.json) |
| NyuziProcessor | [−247.369477](results/hugging-face/nyuzi/score.json) | [7.258](results/hugging-face/nyuzi/runtimes.json) | 2464.78 | [Passed](results/hugging-face/nyuzi/legality.json) |
| AES | [−0.206604](results/hugging-face/aes/score.json) | [0.317](results/hugging-face/aes/runtimes.json) | 173.97 | [Passed](results/hugging-face/aes/legality.json) |
| JPEG | [−1.229441](results/hugging-face/jpeg/score.json) | [0.971](results/hugging-face/jpeg/runtimes.json) | 388.94 | [Passed](results/hugging-face/jpeg/legality.json) |
| CoralNPU | [−373.164799](results/hugging-face/coralnpu/score.json) | [19.319](results/hugging-face/coralnpu/runtimes.json) | 11848.33 | [Passed](results/hugging-face/coralnpu/legality.json) |

Run `bash setup.sh` and invoke `run.sh` with the input directory, ASAP7 platform directory, output directory and top-module name. The competition launcher supplies those arguments and validates the resulting design. [Organizer evaluation guide](https://github.com/ABKGroup/ISPD27-Contest/tree/main/evaluator)
