* Analog Circuits SKY130, analogtobi_1022. See docs/source-audit.md.
.subckt port_at_1022 vb1 vdd vin1 vout1 vss
${prefix}1 n5 vdd vss n6 ${nmos} ${width}
${prefix}2 n6 vdd vss n6 ${nmos} ${mir}
${prefix}3 vout1 vb1 n5 vin1 ${nmos} ${mir}
${prefix}4 vin1 vb1 n6 vin1 ${nmos} ${mir}
.ends port_at_1022
