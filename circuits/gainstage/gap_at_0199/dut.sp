* Analog Circuits SKY130, analogtobi_0199. See docs/source-audit.md.
.subckt gap_at_0199 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n4 vss ${nmos} ${width}
R2 n4 vss 10k
${prefix}3 vout1 vout1 vdd vdd ${pmos} ${mir}
.ends gap_at_0199
