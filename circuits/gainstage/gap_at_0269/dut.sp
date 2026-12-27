* Analog Circuits SKY130, analogtobi_0269. See docs/source-audit.md.
.subckt gap_at_0269 ib1 vb1 vdd vin1 vout1 vss
R1 vdd vout1 10k
R2 vin1 ib1 10k
${prefix}3 ib1 vout1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 ib1 vss ${nmos} ${width}
.ends gap_at_0269
