* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2594 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vb8 vdd vout1 vref1 vss
${prefix}1 n22 n17 n14 n19 ${pmos} ${mir}
${prefix}2 n23 vref1 n14 n19 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb3 n21 vdd ${pmos} ${mir}
${prefix}5 n24 vb3 n20 vdd ${pmos} ${mir}
${prefix}6 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n23 vb2 vss vss ${nmos} ${width}
${prefix}9 n22 vb2 vss vss ${nmos} ${width}
${prefix}10 n16 n12 n23 vss ${nmos} ${width}
${prefix}11 n24 n12 n22 vss ${nmos} ${width}
${prefix}12 n25 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n25 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n15 vss vss ${nmos} ${width}
${prefix}18 n15 n15 vss vss ${nmos} ${width}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n13 vdd vdd ${pmos} ${mir}
${prefix}21 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}22 n18 n24 vout1 vdd ${pmos} ${mir}
${prefix}23 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n14 vb6 vdd vdd ${pmos} ${mir}
${prefix}25 n18 vb8 vss vss ${nmos} ${width}
${prefix}26 n14 vb7 n18 vss ${nmos} ${width}
R27 n17 vss 10k
R28 vout1 n17 10k
C29 n24 vss 1p
C30 n14 vout1 1p
.ends sky_at_2594
