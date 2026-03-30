#!/usr/bin/env python3
from bcc import BPF
from time import sleep

program = r"""
BPF_HASH(counter_table);

RAW_TRACEPOINT_PROBE(sys_enter) {
    u64 syscall_id = ctx->args[1];
    u64 counter = 0;
    u64 *p;

    p = counter_table.lookup(&syscall_id);
    if (p != 0) {
        counter = *p;
    }
    counter++;
    counter_table.update(&syscall_id, &counter);
    return 0;
}
"""

b = BPF(text=program)

while True:
    sleep(2)
    s = ""
    for k,v in b["counter_table"].items():
        s += f"ID {k.value}: {v.value}\t"
    print(s)
