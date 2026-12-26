* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1016 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 n11 n16 vdd ${pmos} ${mir}
${prefix}3 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n6 n17 vdd ${pmos} ${mir}
${prefix}5 n17 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n14 n13 vss vss ${nmos} ${width}
${prefix}12 n13 n13 vss vss ${nmos} ${width}
${prefix}13 n6 n13 vss vss ${nmos} ${width}
${prefix}14 n11 n9 vss vss ${nmos} ${width}
${prefix}15 n9 n9 vss vss ${nmos} ${width}
${prefix}16 n15 n9 vss vss ${nmos} ${width}
${prefix}17 vout2 n10 n14 vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 n7 n7 vss vss ${nmos} ${width}
${prefix}20 vout1 n7 n15 vss ${nmos} ${width}
${prefix}21 n12 vin2 n9 vss ${nmos} ${width}
${prefix}22 n8 vin1 n13 vss ${nmos} ${width}
.ends sky_at_1016
