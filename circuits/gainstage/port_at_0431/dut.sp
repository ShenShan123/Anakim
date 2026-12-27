* Analog Circuits SKY130, analogtobi_0431. See docs/source-audit.md.
.subckt port_at_0431 ib1 iout2 vdd vin1 vin2 vout1 vss
${prefix}1 n7 vin2 ib1 vdd ${pmos} ${mir}
${prefix}2 n8 vin1 ib1 vdd ${pmos} ${mir}
${prefix}3 iout2 n7 vss vss ${nmos} ${width}
${prefix}4 n7 n7 vss vss ${nmos} ${width}
${prefix}5 vout1 n8 vss vss ${nmos} ${width}
${prefix}6 n8 n8 vss vss ${nmos} ${width}
.ends port_at_0431
