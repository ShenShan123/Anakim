* Analog Circuits SKY130, analogtobi_1102. See docs/source-audit.md.
.subckt port_at_1102 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n5 vb1 ${pmos} ${mir}
${prefix}2 vout1 vdd n7 vb1 ${pmos} ${mir}
${prefix}3 n7 vb1 vb1 vb1 ${pmos} ${mir}
${prefix}4 vdd vb1 n5 vss ${nmos} ${width}
${prefix}5 n6 vin1 vss vss ${nmos} ${width}
${prefix}6 vout1 vdd n6 vss ${nmos} ${width}
.ends port_at_1102
