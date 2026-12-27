* Analog Circuits SKY130, analogtobi_0120. See docs/source-audit.md.
.subckt gap_at_0120 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vout1 n6 vss ${nmos} ${width}
${prefix}2 n5 vin1 n6 vss ${nmos} ${width}
${prefix}3 n6 vb1 vss vss ${nmos} ${width}
${prefix}4 vout1 n5 vdd vdd ${pmos} ${mir}
${prefix}5 n5 n5 vdd vdd ${pmos} ${mir}
.ends gap_at_0120
