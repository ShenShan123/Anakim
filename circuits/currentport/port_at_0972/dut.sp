* Analog Circuits SKY130, analogtobi_0972. See docs/source-audit.md.
.subckt port_at_0972 vb1 vb2 vb3 vb4 vdd vin1 vout1 vss
${prefix}1 vout1 vb3 n8 vdd ${pmos} ${mir}
${prefix}2 n8 vb4 vdd vdd ${pmos} ${mir}
${prefix}3 vin1 n8 vss vss ${nmos} ${width}
${prefix}4 n9 vb1 vss vss ${nmos} ${width}
${prefix}5 n8 vb2 vin1 vss ${nmos} ${width}
${prefix}6 vout1 vb2 n9 vss ${nmos} ${width}
.ends port_at_0972
