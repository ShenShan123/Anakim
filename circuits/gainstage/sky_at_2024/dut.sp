* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2024 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n10 n14 ${pmos} ${mir}
${prefix}2 n11 vin1 n10 n14 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n11 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n11 vss vss ${nmos} ${width}
${prefix}7 n15 n11 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n8 n17 vss vss ${nmos} ${width}
${prefix}10 n17 n17 vss vss ${nmos} ${width}
${prefix}11 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}13 n17 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n9 vb3 vb2 vss ${nmos} ${width}
${prefix}15 vb3 vb2 vss vss ${nmos} ${width}
${prefix}16 vb2 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vss vss ${nmos} ${width}
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}19 vb3 n9 vdd vdd ${pmos} ${mir}
${prefix}20 n12 n9 vdd vdd ${pmos} ${mir}
.ends sky_at_2024
