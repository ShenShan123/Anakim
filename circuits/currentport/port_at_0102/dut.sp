* Analog Circuits SKY130, analogtobi_0102. See docs/source-audit.md.
.subckt port_at_0102 vdd vin1 vout1 vss
${prefix}1 n4 vin1 vss vss ${nmos} ${width}
${prefix}2 vin1 vin1 vss vss ${nmos} ${width}
${prefix}3 vout1 n4 vdd vdd ${pmos} ${mir}
${prefix}4 n4 n4 vdd vdd ${pmos} ${mir}
.ends port_at_0102
