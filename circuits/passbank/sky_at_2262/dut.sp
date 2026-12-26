* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2262 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n11 n18 vss vss ${nmos} ${width}
${prefix}3 n16 vref1 n15 vss ${nmos} ${width}
${prefix}4 n14 n17 n15 vss ${nmos} ${width}
${prefix}5 n15 n12 vss vss ${nmos} ${width}
${prefix}6 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n12 vss vss ${nmos} ${width}
${prefix}11 n12 n12 vss vss ${nmos} ${width}
${prefix}12 n19 n13 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n12 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}16 n8 n9 n13 vss ${nmos} ${width}
${prefix}17 n10 n7 n8 vss ${nmos} ${width}
${prefix}18 n9 n9 n8 vss ${nmos} ${width}
${prefix}19 n7 n7 n10 vss ${nmos} ${width}
${prefix}20 n13 n13 vss vss ${nmos} ${width}
${prefix}21 vb2 n10 vss vss ${nmos} ${width}
${prefix}22 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}26 vin1 n11 vout1 vout1 ${nmos} ${width}
R27 n14 vss 10k
R28 n17 vss 10k
R29 vout1 n17 10k
C30 vout1 n14 1p
.ends sky_at_2262
