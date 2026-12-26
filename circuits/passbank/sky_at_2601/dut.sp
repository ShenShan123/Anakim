* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2601 vb1 vb2 vb3 vb4 vdd vout1 vref1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 n19 n20 vss vss ${nmos} ${width}
${prefix}3 n17 vref1 n16 vss ${nmos} ${width}
${prefix}4 n14 n17 n16 vss ${nmos} ${width}
${prefix}5 n16 n12 vss vss ${nmos} ${width}
${prefix}6 n20 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}10 n12 n12 vss vss ${nmos} ${width}
${prefix}11 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n10 vb1 vss ${nmos} ${width}
${prefix}13 n11 n8 n9 vss ${nmos} ${width}
${prefix}14 n10 n10 n9 vss ${nmos} ${width}
${prefix}15 n8 n8 n11 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n13 n11 vss vss ${nmos} ${width}
${prefix}18 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}22 n18 n19 vout1 vdd ${pmos} ${mir}
${prefix}23 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}24 n15 vb4 vdd vdd ${pmos} ${mir}
${prefix}25 n18 vb3 vss vss ${nmos} ${width}
${prefix}26 n15 vb2 n18 vss ${nmos} ${width}
R27 n17 vss 10k
R28 vout1 n17 10k
C29 n19 vss 1p
C30 n15 vout1 1p
.ends sky_at_2601
