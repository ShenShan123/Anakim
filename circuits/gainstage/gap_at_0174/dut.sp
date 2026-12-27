* Analog Circuits SKY130, analogtobi_0174. See docs/source-audit.md.
.subckt gap_at_0174 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 ib1 vss ${nmos} ${width}
R2 vdd vout1 10k
R3 vin1 vb1 10k
${prefix}4 ib1 vout1 vdd vdd ${pmos} ${mir}
.ends gap_at_0174
