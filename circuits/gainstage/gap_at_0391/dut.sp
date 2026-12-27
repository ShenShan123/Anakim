* Analog Circuits SKY130, analogtobi_0391. See docs/source-audit.md.
.subckt gap_at_0391 vb1 vdd vin1 vin2 vss
${prefix}1 n8 vin2 n5 vss ${nmos} ${width}
${prefix}2 n7 vin1 n5 vss ${nmos} ${width}
${prefix}3 n5 n6 vss vss ${nmos} ${width}
${prefix}4 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 n7 vb1 vdd vdd ${pmos} ${mir}
C6 n7 n6 1p
C7 n6 n8 1p
.ends gap_at_0391
