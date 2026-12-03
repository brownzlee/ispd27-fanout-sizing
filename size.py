"""Select same-footprint, lower-threshold data gates driving heavily loaded nets."""
import argparse
import json
import re
from collections import Counter
from pathlib import Path

CELL = re.compile(r"(?m)^[ \t]*(?P<master>\w+_ASAP7_75t_(?:SL|L|R))\s+(?P<name>\S+)\s+\((?P<pins>[^;]+)\);")
PIN = re.compile(r"\.(\w+)\s*\(\s*([^()\s]+)\s*\)")
COMPONENT = re.compile(r"(?m)^(?P<prefix>\s*-\s+(?P<name>\S+)\s+)(?P<master>\w+_ASAP7_75t_R)(?=\s)")
LOGIC = re.compile(r"^(?:AND|OR|XOR|XNOR|NAND|NOR|MAJ|AO|OA)")

def optimize(inputs, platform, out_def, out_v):
    design = (inputs / "input.def").read_text()
    netlist = (inputs / "input.v").read_text()
    available = set()
    for lef in (platform / "lef").glob("*.lef"):
        available.update(re.findall(r"(?m)^MACRO\s+(\S+)", lef.read_text()))
    fanout = Counter()
    drivers = []
    for cell in CELL.finditer(netlist):
        pins = PIN.findall(cell["pins"])
        for pin, net in pins:
            if pin not in {"Y", "Z", "QN", "Q", "SN", "CON"}:
                fanout[net] += 1
        master = cell["master"]
        if not (master.endswith("_R") and LOGIC.match(master)):
            continue
        target = master[:-1] + "L"
        if target not in available or "xp" in target or "x1p" in target:
            continue
        outputs = [net for pin, net in pins if pin in {"Y", "Z"}]
        if len(outputs) == 1:
            drivers.append((outputs[0], cell["name"], master, target))
    net_section = re.search(r"(?ms)^NETS \d+ ;(.*?)^END NETS", design)
    protected = set()
    if net_section:
        for record in net_section[1].split(";"):
            if "+ USE CLOCK" in record:
                protected.update(re.findall(r"\(\s+(\S+)\s+\S+\s+\)", record))
    # Facet receives the fanout of each eligible driver in lexical tie-break order.
    ordered = sorted(drivers, key=lambda d: (d[1], d[2], d[3]))
    from facet_policy import selected_rows
    indices = selected_rows((fanout[net], name in protected) for net, name, _, _ in ordered)
    candidates = {ordered[i][1]: ordered[i][2:] for i in indices}
    applied = {}
    def physical(match):
        name = match["name"]
        if name in candidates and candidates[name][0] == match["master"]:
            applied[name] = candidates[name][1]
            return match["prefix"] + applied[name]
        return match[0]
    result_def = COMPONENT.sub(physical, design)
    if not applied:
        raise RuntimeError("No eligible matched physical and logical data cells")
    def logical(match):
        name = match["name"]
        if name not in applied:
            return match[0]
        start = match.start("master") - match.start()
        return match[0][:start] + applied[name] + match[0][start + len(match["master"]):]
    out_def.write_text(result_def)
    out_v.write_text(CELL.sub(logical, netlist))
    print(json.dumps({"eligible_drivers":len(drivers),"changed_masters":len(applied)}))

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    for key in ("inputs", "platform", "out_def", "out_v"):
        parser.add_argument(key, type=Path)
    args = parser.parse_args()
    optimize(args.inputs, args.platform, args.out_def, args.out_v)