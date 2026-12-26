* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2000 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n10 n14 ${pmos} ${mir}
${prefix}2 n11 vin1 n10 n14 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n11 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n11 vss vss ${nmos} ${width}
${prefix}7 n15 n11 vss vss ${nmos} ${width}
${prefix}8 n8 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n17 n9 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n17 vdd vdd ${pmos} ${mir}
${prefix}13 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n7 vss vss ${nmos} ${width}
${prefix}15 n12 n7 vss vss ${nmos} ${width}
${prefix}16 vb2 n9 n12 vss ${nmos} ${width}
${prefix}17 n9 n9 vss vss ${nmos} ${width}
${prefix}18 n7 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n9 vb2 vdd vdd ${pmos} ${mir}
.ends sky_at_2000
