* Analog Circuits SKY130, analogtobi_0219. See docs/source-audit.md.
.subckt gap_at_0219 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
R2 n5 vdd 10k
${prefix}3 vout1 vb1 n5 vdd ${pmos} ${mir}
.ends gap_at_0219
