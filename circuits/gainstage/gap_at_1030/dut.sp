* Analog Circuits SKY130, analogtobi_1030. See docs/source-audit.md.
.subckt gap_at_1030 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n9 vss vss ${nmos} ${width}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
${prefix}7 n6 vb1 vss vss ${nmos} ${width}
${prefix}8 n8 vin1 n6 vss ${nmos} ${width}
${prefix}9 n7 vin2 n6 vss ${nmos} ${width}
C10 vout1 vss 1p
.ends gap_at_1030
