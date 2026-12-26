* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2576 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vb8 vdd vout1 vref1 vss
${prefix}1 n20 n15 vss vss ${nmos} ${width}
${prefix}2 n18 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n20 vss ${nmos} ${width}
${prefix}4 n22 n13 n18 vss ${nmos} ${width}
${prefix}5 n21 vref1 n12 vss ${nmos} ${width}
${prefix}6 n19 n17 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n19 vdd ${pmos} ${mir}
${prefix}9 n22 vb3 n21 vdd ${pmos} ${mir}
${prefix}10 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n23 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n23 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n16 vss vss ${nmos} ${width}
${prefix}18 n16 n16 vss vss ${nmos} ${width}
${prefix}19 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}22 n18 n22 vout1 vdd ${pmos} ${mir}
${prefix}23 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}24 n15 vb6 vdd vdd ${pmos} ${mir}
${prefix}25 n18 vb8 vss vss ${nmos} ${width}
${prefix}26 n15 vb7 n18 vss ${nmos} ${width}
R27 n17 vss 10k
R28 vout1 n17 10k
C29 n22 vss 1p
C30 n15 vout1 1p
.ends sky_at_2576
