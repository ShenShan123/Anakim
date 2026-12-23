* Confirm HSPICE VDB result for zero AC magnitude
Vtest in 0 0 AC 1
Vquiet out 0 0
Rload out 0 10meg
.ac dec 1 1k 1meg
.measure ac dbfloor find vdb(out) at=1k
.measure ac magnitude find vm(out) at=1k
.end
