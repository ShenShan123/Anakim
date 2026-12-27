* Analog Circuits SKY130, analogtobi_0311. See docs/source-audit.md.
.subckt port_at_0311 ib1 vb1 vb109 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n14 vb109 vss vss ${nmos} ${width}
${prefix}2 n17 ib1 n14 vss ${nmos} ${width}
${prefix}3 n15 vb3 vss vss ${nmos} ${width}
${prefix}4 n16 vb109 vss vss ${nmos} ${width}
${prefix}5 vout1 vb1 n15 vss ${nmos} ${width}
${prefix}6 vout2 vb1 n16 vss ${nmos} ${width}
${prefix}7 n18 ib1 n11 vss ${nmos} ${width}
${prefix}8 n12 vin2 n18 vss ${nmos} ${width}
${prefix}9 n11 vout2 vss vss ${nmos} ${width}
${prefix}10 n11 vout1 vss vss ${nmos} ${width}
${prefix}11 n13 vin1 n18 vss ${nmos} ${width}
${prefix}12 ib1 ib1 vss vss ${nmos} ${width}
${prefix}13 vout1 vb2 n13 vdd ${pmos} ${mir}
${prefix}14 vout2 vb2 n12 vdd ${pmos} ${mir}
${prefix}15 n13 n17 vdd vdd ${pmos} ${mir}
${prefix}16 n12 n17 vdd vdd ${pmos} ${mir}
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
.ends port_at_0311
