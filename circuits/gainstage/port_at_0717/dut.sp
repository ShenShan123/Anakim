* Analog Circuits SKY130, analogtobi_0717. See docs/source-audit.md.
.subckt port_at_0717 ib1 ib2 vb106 vdd vin1 vin2 vout1 vss
${prefix}1 n8 n8 vss vss ${nmos} ${width}
${prefix}2 vout1 vout1 vss vss ${nmos} ${width}
${prefix}3 vout1 vb106 ib2 vdd ${pmos} ${mir}
${prefix}4 n8 vin2 ib2 vdd ${pmos} ${mir}
${prefix}5 n8 vin1 ib1 vdd ${pmos} ${mir}
${prefix}6 vout1 vb106 ib1 vdd ${pmos} ${mir}
.ends port_at_0717
