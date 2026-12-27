* Analog Circuits SKY130, analogtobi_0958. See docs/source-audit.md.
.subckt port_at_0958 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}3 vin2 vb1 vss vss ${nmos} ${width}
${prefix}4 vin1 vb1 vss vss ${nmos} ${width}
${prefix}5 vout1 vb2 vin2 vss ${nmos} ${width}
${prefix}6 n7 vb2 vin1 vss ${nmos} ${width}
.ends port_at_0958
