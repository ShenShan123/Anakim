* Analog Circuits SKY130, analogtobi_0343. See docs/source-audit.md.
.subckt gap_at_0343 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 vss vss ${nmos} ${width}
C2 vout1 vss 1p
C3 vout1 n6 1p
C4 vdd vin1 1p
${prefix}5 vout1 vin1 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}7 ib1 ib1 n7 vdd ${pmos} ${mir}
${prefix}8 n6 ib1 vin1 vdd ${pmos} ${mir}
.ends gap_at_0343
