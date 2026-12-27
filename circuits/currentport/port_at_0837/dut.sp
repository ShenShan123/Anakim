* Analog Circuits SKY130, analogtobi_0837. See docs/source-audit.md.
.subckt port_at_0837 vdd vin1 vout1 vss
${prefix}1 vout1 n4 n5 vss ${nmos} ${width}
${prefix}2 n5 n6 vss vss ${nmos} ${mir}
${prefix}3 n4 n6 vss vss ${nmos} ${mir}
${prefix}4 n6 n6 vss vss ${nmos} ${mir}
${prefix}5 vdd vin1 n4 vss ${nmos} ${mir}
${prefix}6 vin1 vin1 n6 vss ${nmos} ${mir}
.ends port_at_0837
