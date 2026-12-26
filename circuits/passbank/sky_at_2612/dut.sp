* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2612 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n18 n19 vss vss ${nmos} ${width}
${prefix}3 n16 vref1 n15 vss ${nmos} ${width}
${prefix}4 n12 n16 n15 vss ${nmos} ${width}
${prefix}5 n15 n10 vss vss ${nmos} ${width}
${prefix}6 n19 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 n11 vss vss ${nmos} ${width}
${prefix}12 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n9 vss vss ${nmos} ${width}
${prefix}15 n14 n9 vss vss ${nmos} ${width}
${prefix}16 vb2 n11 n14 vss ${nmos} ${width}
${prefix}17 n11 n11 vss vss ${nmos} ${width}
${prefix}18 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n17 n18 vout1 vdd ${pmos} ${mir}
${prefix}22 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n13 vb4 vdd vdd ${pmos} ${mir}
${prefix}24 n17 vb3 vss vss ${nmos} ${width}
${prefix}25 n13 vb5 n17 vss ${nmos} ${width}
R26 n16 vss 10k
R27 vout1 n16 10k
C28 n18 vss 1p
C29 n13 vout1 1p
.ends sky_at_2612
