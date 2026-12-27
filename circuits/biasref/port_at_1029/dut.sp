* Analog Circuits SKY130, analogtobi_1029. See docs/source-audit.md.
.subckt port_at_1029 vcm1 vdd vout1 vout2 vss
${prefix}1 n5 vcm1 vdd vdd ${pmos} ${mir}
${prefix}2 n5 vcm1 vdd vdd ${pmos} ${mir}
${prefix}3 n6 vout2 vdd vdd ${pmos} ${mir}
${prefix}4 n6 vout1 vdd vdd ${pmos} ${mir}
${prefix}5 n5 n6 vss vss ${nmos} ${width}
${prefix}6 n6 n6 vss vss ${nmos} ${width}
.ends port_at_1029
