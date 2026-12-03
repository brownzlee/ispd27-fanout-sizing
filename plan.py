"""Pass measured interaction bounds to the Facet delay-depth policy."""
import math
import struct
import sys
from facet_policy import call, load_kernel

if __name__ == "__main__":
    kernel = load_kernel("depth")
    with open(sys.argv[1]) as observations, open(sys.argv[2], "w") as plan:
        for line in observations:
            pin, hold, setup = line.rstrip("\n").split("\t")
            debt = max(0, min(1000000, math.ceil(-float(hold))))
            room = max(0, min(1000000, math.floor(float(setup))))
            count = call(kernel, struct.pack("<II", debt, room))
            if count:
                print(pin, count, sep="\t", file=plan)
