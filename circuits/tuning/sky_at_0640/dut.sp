* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0640 vcont1 vcont2 vcont3 vcont4 vcont5 vdd vout1 vss
${prefix}1 n18 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n18 vss vss ${nmos} ${width}
${prefix}3 vcont4 n18 vss vss ${nmos} ${width}
${prefix}4 n15 n10 vss vss ${nmos} ${width}
${prefix}5 n10 n15 vss vss ${nmos} ${width}
${prefix}6 n10 n11 vss vss ${nmos} ${width}
${prefix}7 n15 n17 vss vss ${nmos} ${width}
${prefix}8 n17 n14 vss vss ${nmos} ${width}
${prefix}9 n11 n12 vss vss ${nmos} ${width}
${prefix}10 n12 n12 vss vss ${nmos} ${width}
${prefix}11 n14 n14 vss vss ${nmos} ${width}
${prefix}12 n13 n14 vss vss ${nmos} ${width}
${prefix}13 n8 vcont5 n13 vss ${nmos} ${width}
${prefix}14 n19 vcont1 n13 vss ${nmos} ${width}
${prefix}15 vout1 n18 vdd vdd ${pmos} ${mir}
${prefix}16 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}17 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}18 n19 n8 vdd vdd ${pmos} ${mir}
${prefix}19 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}20 n16 n20 vdd vdd ${pmos} ${mir}
${prefix}21 n17 n19 vdd vdd ${pmos} ${mir}
${prefix}22 n11 vcont3 vdd vdd ${pmos} ${mir}
${prefix}23 n12 n9 n16 n16 ${pmos} ${mir}
${prefix}24 n11 vcont2 n16 n16 ${pmos} ${mir}
${prefix}25 n15 n20 vdd vdd ${pmos} ${mir}
${prefix}26 n10 n20 vdd vdd ${pmos} ${mir}
R27 n9 vss 10k
R28 vcont5 n9 10k
R29 vdd vcont5 10k
R30 n20 n14 10k
.ends sky_at_0640
