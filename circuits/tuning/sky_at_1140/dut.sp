* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1140 vcont1 vdd vout1 vout2 vss
${prefix}1 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n7 n12 vdd ${pmos} ${mir}
${prefix}5 n12 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}7 n6 n5 vdd vdd ${pmos} ${mir}
${prefix}8 n5 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n17 vcont1 vdd vdd ${pmos} ${mir}
${prefix}10 vout1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n9 vss vss ${nmos} ${width}
${prefix}12 n9 n8 vss vss ${nmos} ${width}
${prefix}13 n11 n7 vss vss ${nmos} ${width}
${prefix}14 n8 n7 n11 vss ${nmos} ${width}
${prefix}15 n7 vout2 n13 vss ${nmos} ${width}
${prefix}16 n13 n6 vss vss ${nmos} ${width}
${prefix}17 n6 vout2 n14 vss ${nmos} ${width}
${prefix}18 n14 n5 vss vss ${nmos} ${width}
${prefix}19 n15 n17 vss vss ${nmos} ${width}
${prefix}20 n5 vout2 n15 vss ${nmos} ${width}
${prefix}21 n16 vcont1 vss vss ${nmos} ${width}
${prefix}22 n17 vout2 n16 vss ${nmos} ${width}
.ends sky_at_1140
