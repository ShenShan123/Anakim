* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2618 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n17 n18 vss vss ${nmos} ${width}
${prefix}3 n15 vref1 n14 vss ${nmos} ${width}
${prefix}4 n12 n15 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n19 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n11 vss vss ${nmos} ${width}
${prefix}17 n9 n11 vss vss ${nmos} ${width}
${prefix}18 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n11 vb2 vdd vdd ${pmos} ${mir}
R20 n11 n9 10k
${prefix}21 n16 n17 vout1 vdd ${pmos} ${mir}
${prefix}22 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n13 vb4 vdd vdd ${pmos} ${mir}
${prefix}24 n16 vb3 vss vss ${nmos} ${width}
${prefix}25 n13 vb5 n16 vss ${nmos} ${width}
R26 n15 vss 10k
R27 vout1 n15 10k
C28 n17 vss 1p
C29 n13 vout1 1p
.ends sky_at_2618
