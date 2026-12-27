* Analog Circuits SKY130, analogtobi_0175. See docs/source-audit.md.
.subckt gap_at_0175 ib1 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 ib1 vb1 vout1 vdd ${pmos} ${mir}
R2 vin1 ib1 10k
R3 vdd vout1 10k
${prefix}4 vout1 vb2 ib1 vss ${nmos} ${width}
.ends gap_at_0175
