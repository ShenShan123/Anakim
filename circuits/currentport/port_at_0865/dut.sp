* Analog Circuits SKY130, analogtobi_0865. See docs/source-audit.md.
.subckt port_at_0865 iout2 vdd vin1 vout1 vss
${prefix}1 iout2 n8 vss vss ${nmos} ${width}
${prefix}2 n8 n8 vss vss ${nmos} ${width}
${prefix}3 n7 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vss vss ${nmos} ${width}
${prefix}5 vin1 vin1 vss vss ${nmos} ${width}
${prefix}6 n6 vin1 vss vss ${nmos} ${width}
${prefix}7 n5 vin1 vss vss ${nmos} ${width}
${prefix}8 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n5 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n6 vdd vdd ${pmos} ${mir}
.ends port_at_0865
