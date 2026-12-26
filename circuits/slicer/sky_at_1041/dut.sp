* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1041 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n14 n8 n13 vdd ${pmos} ${mir}
${prefix}4 n11 n15 n13 vdd ${pmos} ${mir}
${prefix}5 n15 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}8 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n14 vss vss ${nmos} ${width}
${prefix}10 n14 n8 n12 vss ${nmos} ${width}
${prefix}11 n11 n15 n12 vss ${nmos} ${width}
${prefix}12 ib1 ib1 vss vss ${nmos} ${width}
${prefix}13 n7 ib1 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vss vss ${nmos} ${width}
${prefix}15 n15 n15 n10 vss ${nmos} ${width}
${prefix}16 n15 n8 n10 vss ${nmos} ${width}
${prefix}17 n8 n15 n10 vss ${nmos} ${width}
${prefix}18 n8 n8 n10 vss ${nmos} ${width}
${prefix}19 n12 n11 vss vss ${nmos} ${width}
${prefix}20 n9 vin2 n7 vss ${nmos} ${width}
${prefix}21 n6 vin1 n7 vss ${nmos} ${width}
.ends sky_at_1041
