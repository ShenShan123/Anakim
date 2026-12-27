* Analog Circuits SKY130, analogtobi_0276. See docs/source-audit.md.
.subckt gap_at_0276 vb1 vdd vin1 vout1 vss
R1 vout1 n5 10k
R2 n5 vss 10k
${prefix}3 vout1 n6 vss vss ${nmos} ${width}
${prefix}4 n6 vin1 n5 vss ${nmos} ${width}
${prefix}5 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n6 vb1 vdd vdd ${pmos} ${mir}
.ends gap_at_0276
