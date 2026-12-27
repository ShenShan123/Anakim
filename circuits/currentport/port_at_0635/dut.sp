* Analog Circuits SKY130, analogtobi_0635. See docs/source-audit.md.
.subckt port_at_0635 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n6 vss vss ${nmos} ${width}
${prefix}2 n6 vin2 vss vss ${nmos} ${width}
${prefix}3 vin2 vin1 vss vss ${nmos} ${width}
${prefix}4 vin1 vin1 vss vss ${nmos} ${width}
${prefix}5 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n6 ib1 vdd vdd ${pmos} ${mir}
${prefix}7 ib1 ib1 vdd vdd ${pmos} ${mir}
.ends port_at_0635
