* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2550 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n26 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n15 n19 n17 n22 ${pmos} ${mir}
${prefix}6 n18 vref1 n17 n22 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n15 vss vss ${nmos} ${width}
${prefix}9 n24 n18 vss vss ${nmos} ${width}
${prefix}10 n25 n15 vss vss ${nmos} ${width}
${prefix}11 n21 n18 vss vss ${nmos} ${width}
${prefix}12 n26 n13 n23 vss ${nmos} ${width}
${prefix}13 n10 n13 n24 vss ${nmos} ${width}
${prefix}14 n15 n13 n25 vss ${nmos} ${width}
${prefix}15 n18 n13 n21 vss ${nmos} ${width}
${prefix}16 n27 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n27 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n14 vdd vdd ${pmos} ${mir}
${prefix}23 n20 n26 vout1 vdd ${pmos} ${mir}
${prefix}24 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}25 n16 vb4 vdd vdd ${pmos} ${mir}
${prefix}26 n20 vb6 vss vss ${nmos} ${width}
${prefix}27 n16 vb5 n20 vss ${nmos} ${width}
R28 n19 vss 10k
R29 vout1 n19 10k
C30 n26 vss 1p
C31 n16 vout1 1p
.ends sky_at_2550
