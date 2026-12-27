* Analog Circuits SKY130, analogtobi_0975. See docs/source-audit.md.
.subckt port_at_0975 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 ib2 ib2 vss vdd ${pmos} ${mir}
${prefix}2 n7 ib2 vin1 vdd ${pmos} ${mir}
${prefix}3 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}4 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n7 vss vss ${nmos} ${width}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 ib1 ib1 vss vss ${nmos} ${width}
${prefix}8 n6 ib1 vin1 vss ${nmos} ${width}
.ends port_at_0975
