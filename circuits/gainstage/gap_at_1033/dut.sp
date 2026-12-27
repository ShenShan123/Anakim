* Analog Circuits SKY130, analogtobi_1033. See docs/source-audit.md.
.subckt gap_at_1033 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n6 vdd ${pmos} ${mir}
${prefix}2 n7 vin1 n6 vdd ${pmos} ${mir}
${prefix}3 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vin2 n5 vss ${nmos} ${width}
${prefix}5 n7 vin1 n5 vss ${nmos} ${width}
${prefix}6 n5 n7 vss vss ${nmos} ${width}
C7 vout1 vss 1p
.ends gap_at_1033
