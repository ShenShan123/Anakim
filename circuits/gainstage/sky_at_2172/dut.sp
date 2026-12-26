* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2172 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n16 vss ${nmos} ${width}
${prefix}2 n17 vin2 n16 vss ${nmos} ${width}
${prefix}3 n16 vb1 vss vss ${nmos} ${width}
${prefix}4 n17 n14 n10 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n9 vdd ${pmos} ${mir}
${prefix}6 n9 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n15 vss vss ${nmos} ${width}
${prefix}9 n14 n14 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n12 n15 vss ${nmos} ${width}
${prefix}12 n13 n8 n11 vss ${nmos} ${width}
${prefix}13 n12 n12 n11 vss ${nmos} ${width}
${prefix}14 n8 n8 n13 vss ${nmos} ${width}
${prefix}15 n15 n15 vss vss ${nmos} ${width}
${prefix}16 vb3 n13 vss vss ${nmos} ${width}
${prefix}17 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}18 n8 vb3 vdd vdd ${pmos} ${mir}
${prefix}19 n15 vb3 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 vb3 vdd vdd ${pmos} ${mir}
.ends sky_at_2172
