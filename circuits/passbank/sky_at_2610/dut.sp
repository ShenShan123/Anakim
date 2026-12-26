* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2610 vb1 vb2 vb3 vb4 vb5 vdd vout1 vref1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n17 n18 vss vss ${nmos} ${width}
${prefix}3 n15 vref1 n14 vss ${nmos} ${width}
${prefix}4 n11 n15 n14 vss ${nmos} ${width}
${prefix}5 n14 n9 vss vss ${nmos} ${width}
${prefix}6 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb2 vdd vdd ${pmos} ${mir}
R16 n13 vss 10k
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 vb2 n10 n13 vss ${nmos} ${width}
${prefix}19 n16 n17 vout1 vdd ${pmos} ${mir}
${prefix}20 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}21 n12 vb4 vdd vdd ${pmos} ${mir}
${prefix}22 n16 vb3 vss vss ${nmos} ${width}
${prefix}23 n12 vb5 n16 vss ${nmos} ${width}
R24 n15 vss 10k
R25 vout1 n15 10k
C26 n17 vss 1p
C27 n12 vout1 1p
.ends sky_at_2610
