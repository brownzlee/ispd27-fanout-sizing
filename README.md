# Fanout-based threshold selection for ISPD 2027

This entrant ranks combinational data gates by the number of inputs on the net they drive. It replaces a bounded number of high-load regular-threshold gates with their matching low-threshold library variants. The tool updates the DEF and Verilog together and preserves cell locations. It uses the Python standard library.

The evaluation workflow runs the organizer's six public cases in its pinned Docker image and saves the score, runtime and legality reports for each case. Scores use provisional contest weights. Organizer judging uses hidden designs.

## Public benchmark results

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
