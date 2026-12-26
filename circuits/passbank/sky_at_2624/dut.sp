* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2624 vb1 vb2 vb3 vb4 vdd vout1 vref1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 n16 n17 vss vss ${nmos} ${width}
${prefix}3 n13 vref1 n12 vss ${nmos} ${width}
${prefix}4 n10 n13 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 n18 n9 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
R16 n9 n15 10k
R17 vdd n15 10k
R18 vdd n9 10k
${prefix}19 n15 n9 vss vss ${nmos} ${width}
${prefix}20 n9 n9 vss vss ${nmos} ${width}
${prefix}21 n14 n16 vout1 vdd ${pmos} ${mir}
${prefix}22 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}23 n11 vb4 vdd vdd ${pmos} ${mir}
${prefix}24 n14 vb3 vss vss ${nmos} ${width}
${prefix}25 n11 vb2 n14 vss ${nmos} ${width}
R26 n13 vss 10k
R27 vout1 n13 10k
C28 n16 vss 1p
C29 n11 vout1 1p
.ends sky_at_2624
