* Resistor noise. Spot density is sqrt(4kTR) and the total output power is kT/C.
.temp 27
.param rid=1
Vin in 0 0 AC 1
R1 in out 10k
C1 out 0 1p
.ac dec 8 1 1e12
.noise v(out) Vin listfreq=none
.measure ac row_id param='rid'
.measure ac spot find inoise at=1k
.measure ac power integ par('onoise*onoise') from=1 to=1e12
.end
