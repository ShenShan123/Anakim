* Analog Circuits SKY130, analogtobi_0179. See docs/source-audit.md.
.subckt gap_at_0179 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 n6 vdd vdd ${pmos} ${mir}
R2 vb1 n7 10k
R3 n6 vout1 10k
${prefix}4 n5 vin1 vss vss ${nmos} ${width}
${prefix}5 vout1 n7 n5 vss ${nmos} ${width}
C6 vss n6 1p
C7 n7 vout1 1p
.ends gap_at_0179
