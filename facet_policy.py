"""Marshalling for the competition-specific libraries built by Facet 1.3."""
import ctypes
import struct
from pathlib import Path

def load_kernel(name):
    lib = ctypes.CDLL(str(Path(__file__).resolve().with_name(name + ".so")))
    evaluate = lib.facet_eval_v1
    evaluate.argtypes = [ctypes.c_char_p, ctypes.c_size_t, ctypes.POINTER(ctypes.c_int64)]
    evaluate.restype = ctypes.c_int
    return evaluate

def call(kernel, data):
    result = ctypes.c_int64()
    status = kernel(data, len(data), ctypes.byref(result))
    if status:
        raise ValueError(f"Facet competition kernel returned status {status}")
    return result.value

def selected_rows(observations):
    row = struct.Struct("<IB")
    query = struct.Struct("<IBIIQ")
    records = list(observations)
    n = len(records)
    cutoff_fn = load_kernel("cutoff")
    pick = load_kernel("pick")
    cutoff = call(cutoff_fn, b"".join(row.pack(*r) for r in records))
    return [i for i, (loads, protected) in enumerate(records)
            if call(pick, query.pack(loads, protected, i, n, cutoff))]
