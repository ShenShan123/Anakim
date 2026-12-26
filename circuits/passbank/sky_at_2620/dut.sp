* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2620 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 n16 n17 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n13 vss ${nmos} ${width}
${prefix}4 n11 n14 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n18 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
R16 n10 vss 10k
${prefix}17 vb2 n12 n10 vss ${nmos} ${width}
${prefix}18 n12 n10 vss vss ${nmos} ${width}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n15 n16 vout1 vdd ${pmos} ${mir}
${prefix}22 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}23 n12 vb4 vdd vdd ${pmos} ${mir}
${prefix}24 n15 vb3 vss vss ${nmos} ${width}
${prefix}25 n12 vb5 n15 vss ${nmos} ${width}
R26 n14 vss 10k
R27 vout1 n14 10k
C28 n16 vss 1p
C29 n12 vout1 1p
.ends sky_at_2620
