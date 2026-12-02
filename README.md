# Fanout-based threshold selection for ISPD 2027

This entrant ranks combinational data gates by the number of inputs on the net they drive. It replaces a bounded number of high-load regular-threshold gates with their matching low-threshold library variants. The tool updates the DEF and Verilog together and preserves cell locations. It uses the Python standard library.

The evaluation workflow runs the organizer's six public cases in its pinned Docker image and saves the score, runtime and legality reports for each case. Scores use provisional contest weights. Organizer judging uses hidden designs.

Run `bash setup.sh` and invoke `run.sh` with the input directory, ASAP7 platform directory, output directory and top-module name. The competition launcher supplies those arguments and validates the resulting design. [Organizer evaluation guide](https://github.com/ABKGroup/ISPD27-Contest/tree/main/evaluator)
