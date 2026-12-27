* Analog Circuits SKY130, analogtobi_0059. See docs/source-audit.md.
.subckt gap_at_0059 vdd vin1 vout1 vss
R1 n4 vss 10k
${prefix}2 vout1 vin1 n4 vss ${nmos} ${width}
${prefix}3 vout1 n4 vdd vdd ${pmos} ${mir}
.ends gap_at_0059
