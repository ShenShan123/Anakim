* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1977 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n11 vss ${nmos} ${width}
${prefix}2 n10 vin2 n11 vss ${nmos} ${width}
${prefix}3 n11 n8 vss vss ${nmos} ${width}
${prefix}4 n10 n13 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n15 vdd ${pmos} ${mir}
${prefix}6 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n8 vss vss ${nmos} ${width}
${prefix}9 vb1 n16 vss vss ${nmos} ${width}
${prefix}10 n16 n16 vss vss ${nmos} ${width}
${prefix}11 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n7 vss vss ${nmos} ${width}
${prefix}15 n12 n7 vss vss ${nmos} ${width}
${prefix}16 n9 vb2 n12 vss ${nmos} ${width}
${prefix}17 vb2 vb2 vss vss ${nmos} ${width}
${prefix}18 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}20 vb2 n9 vdd vdd ${pmos} ${mir}
.ends sky_at_1977
