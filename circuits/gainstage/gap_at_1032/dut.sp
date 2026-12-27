* Analog Circuits SKY130, analogtobi_1032. See docs/source-audit.md.
.subckt gap_at_1032 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}4 n6 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 vb1 vss vss ${nmos} ${width}
${prefix}7 n6 vin1 n11 vss ${nmos} ${width}
${prefix}8 n9 vin2 n11 vss ${nmos} ${width}
${prefix}9 n7 vb1 vss vss ${nmos} ${width}
${prefix}10 vout1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n7 vss vss ${nmos} ${width}
C12 vout1 vss 1p
.ends gap_at_1032
