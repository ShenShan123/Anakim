* Analog Circuits SKY130, analogtobi_0312. See docs/source-audit.md.
.subckt port_at_0312 ib1 vb1 vb109 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 ib1 ib1 vss vss ${nmos} ${width}
${prefix}2 n15 vin1 n19 vss ${nmos} ${width}
${prefix}3 n13 vout1 vss vss ${nmos} ${width}
${prefix}4 n13 vout2 vss vss ${nmos} ${width}
${prefix}5 n14 vin2 n19 vss ${nmos} ${width}
${prefix}6 n19 ib1 n13 vss ${nmos} ${width}
${prefix}7 vout2 vb1 n16 vss ${nmos} ${width}
${prefix}8 vout1 vb1 n17 vss ${nmos} ${width}
${prefix}9 n16 vb3 vss vss ${nmos} ${width}
${prefix}10 n17 vb3 vss vss ${nmos} ${width}
${prefix}11 n11 ib1 n18 vss ${nmos} ${width}
${prefix}12 n18 vb109 vss vss ${nmos} ${width}
${prefix}13 n12 vin1 n11 vss ${nmos} ${width}
${prefix}14 n12 vin2 n11 vss ${nmos} ${width}
${prefix}15 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}16 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}17 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vout2 vb2 n14 vdd ${pmos} ${mir}
${prefix}19 vout1 vb2 n15 vdd ${pmos} ${mir}
.ends port_at_0312
