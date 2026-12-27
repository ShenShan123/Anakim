* Analog Circuits SKY130, analogtobi_0310. See docs/source-audit.md.
.subckt port_at_0310 ib1 vb1 vb110 vb2 vb3 vb4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n14 vin1 n18 vss ${nmos} ${width}
${prefix}2 n12 vout1 vss vss ${nmos} ${width}
${prefix}3 n12 vout2 vss vss ${nmos} ${width}
${prefix}4 n13 vin2 n18 vss ${nmos} ${width}
${prefix}5 n18 ib1 n12 vss ${nmos} ${width}
${prefix}6 vout2 vb1 n16 vss ${nmos} ${width}
${prefix}7 vout1 vb1 n17 vss ${nmos} ${width}
${prefix}8 n16 vb4 vss vss ${nmos} ${width}
${prefix}9 n17 vb4 vss vss ${nmos} ${width}
${prefix}10 ib1 ib1 n15 vss ${nmos} ${width}
${prefix}11 n15 vb110 vss vss ${nmos} ${width}
${prefix}12 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}13 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}14 vout2 vb2 n13 vdd ${pmos} ${mir}
${prefix}15 vout1 vb2 n14 vdd ${pmos} ${mir}
.ends port_at_0310
