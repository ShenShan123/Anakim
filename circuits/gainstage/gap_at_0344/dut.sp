* Analog Circuits SKY130, analogtobi_0344. See docs/source-audit.md.
.subckt gap_at_0344 vdd vin1 vout1 vss
${prefix}1 n7 n6 vss vss ${nmos} ${width}
${prefix}2 vout1 n6 vss vss ${nmos} ${width}
${prefix}3 n6 n6 vss vss ${nmos} ${width}
R4 n4 vin1 10k
R5 vdd n5 10k
C6 vdd vin1 1p
C7 vout1 vss 1p
C8 vout1 n4 1p
${prefix}9 vout1 vin1 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n7 n5 vdd ${pmos} ${mir}
.ends gap_at_0344
