* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2623 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n18 n19 vss vss ${nmos} ${width}
${prefix}3 n16 vref1 n15 vss ${nmos} ${width}
${prefix}4 n12 n16 n15 vss ${nmos} ${width}
${prefix}5 n15 n10 vss vss ${nmos} ${width}
${prefix}6 n19 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n20 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n20 vdd vdd ${pmos} ${mir}
${prefix}15 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}16 n9 n9 vss vss ${nmos} ${width}
${prefix}17 n14 n9 vss vss ${nmos} ${width}
${prefix}18 vb2 n11 n14 vss ${nmos} ${width}
${prefix}19 n11 n11 vss vss ${nmos} ${width}
${prefix}20 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n17 n18 vout1 vdd ${pmos} ${mir}
${prefix}24 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}25 n13 vb4 vdd vdd ${pmos} ${mir}
${prefix}26 n17 vb3 vss vss ${nmos} ${width}
${prefix}27 n13 vb5 n17 vss ${nmos} ${width}
R28 n16 vss 10k
R29 vout1 n16 10k
C30 n18 vss 1p
C31 n13 vout1 1p
.ends sky_at_2623
